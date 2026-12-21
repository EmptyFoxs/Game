extends RefCounted

# Each dispatch lives on the council clock. The saved turn and city are
# authoritative, so loading a hero or changing screens never rolls new loot.
const SECTION:="events17"
const TURNS:=2
enum Cargo { WAIT, AMBUSH, ESCORT, HOME, LOST }
enum Result { OPEN, BATTLE, VICTORY, DEFEAT }
# Original side stories inspired by the caravan guards, the siege train,
# covert gold convoys and food under stasis in the books.
const LOADS:=[
	["Браслеты гнолов","Мастер охраны выкупает браслеты гнолов. Налётчики увели повозку с серебром у самых ворот.",["scout","worker","stalker"]],
	["Казна без герба","Ночной обоз везёт золото в замок. На сундуках стёрты гербы, но старшина узнал сургуч своего клана.",["stalker","archer","scout"]],
	["Осадный парк","У сапёров на прицеле телега с осадным железом. Кузнецы готовы пустить его на обшивку ворот.",["worker","guard","archer"]],
	["Хлеб в стазисе","На зерне из верхних земель трещит печать стазиса. Купцы зовут на помощь. До ворот остался один перегон.",["worker","scout","shaman"]]
]
const ORDERS:=["Усилить ворота","Нанять бойца"]
const Page=preload("res://heirs/events_panel.gd")
var page=Page.new()
var cart=preload("res://life/convoy.gd").new()
var g
var w
var c
var r
var origin:=0
var city:=0
var story:=0
var cargo:=Cargo.WAIT
var result:=Result.OPEN
var tender:=Vector2.ZERO
var damaged:=false
var order:=0
var wins:=0
var last:=""
var message:=""
var _launch:=false
var _muster:=false
var _notify:=false
var announced:=false

func setup(world):
	g=world
	w=g.wild
	r=g.realm
	c=g.politics
	fresh()

func fresh():
	wins=0
	last=""
	_dispatch(0,0)

func _dispatch(i:int,kind:int):
	cart.clear()
	origin=c.turn
	city=i
	story=kind
	cargo=Cargo.WAIT
	result=Result.OPEN
	tender=Vector2.ZERO
	damaged=false
	order=0
	message=""
	_launch=false
	_muster=false
	_notify=false
	announced=false

func _select(previous:int)->int:
	var choice:=0
	var top:=-100000
	for i in w.count():
		if not w.visited(i) or w.level(i)>g.town.level()+4:continue
		# Alternate threatened towns, favoring damaged walls and scarcity.
		var score:int=6*c.danger[i]+int(c.damage[i]/10)-3*r.supply(i)
		score+=mini(10,int(w.level(i)/6))+(i*13+c.turn)%7
		if previous==i:score-=48
		if score>top:
			choice=i
			top=score
	return choice

func write(cfg):
	for key in ["origin","city","story","cargo","result","tender","damaged","order","wins","last","announced"]:
		cfg.set_value(SECTION,key,get(key))

func read_save(cfg):
	fresh()
	var n=cfg.get_value(SECTION,"wins",0)
	if n is int:wins=clampi(n,0,10000000)
	var history=cfg.get_value(SECTION,"last","")
	if history is String:last=history.left(122)
	var start=cfg.get_value(SECTION,"origin",-1)
	var area=cfg.get_value(SECTION,"city",-1)
	if not start is int or start<0 or start>c.turn or start<=c.turn-TURNS or not area is int or area<0 or area>=w.count():
		city=_select(-1)
		return
	city=area
	origin=start
	var limits:={"story":LOADS.size(),"cargo":Cargo.size(),"result":Result.size(),"order":2}
	for key in limits:
		var value=cfg.get_value(SECTION,key,0)
		if value is int and value>=0 and value<limits[key]:set(key,value)
	damaged=cfg.get_value(SECTION,"damaged",false)==true
	announced=cfg.get_value(SECTION,"announced",false)==true
	if result==Result.BATTLE:
		# The district loader already treats a suspended siege as a retreat.
		# Never apply a second political loss or pay the defense reward here.
		result=Result.DEFEAT
		last=w.hub_name(city)+" · отступление"
	if cargo==Cargo.AMBUSH and not _bound():cargo=Cargo.LOST
	if cargo==Cargo.ESCORT:
		var at=cfg.get_value(SECTION,"tender",null)
		if at is Vector2 and at.is_finite() and w.inside(at) and w.data.land(at):
			tender=at
		else:cargo=Cargo.LOST

func _bound()->bool:
	return not r.convoy.is_empty() and r.convoy.region==city and r.convoy.task==r.RELIEF

func remaining()->int:
	return maxi(0,ceili((origin+TURNS-c.turn)*c.PERIOD-c.elapsed))

func time_label()->String:
	var left:=remaining()
	return "%d:%02d"%[left/60,left%60]

func summary()->String:
	return [("Штурм" if c.turn>origin else "Обоз")+" · "+w.hub_name(city),"Защита ворот","Победа · "+w.hub_name(city),"Город пал"][result]

# Called once by the council after regional stock and borders are updated.
func advance():
	if c.turn<origin+TURNS:
		if result==Result.OPEN:
			c._news(w.hub_name(city)+" · Войско у стен. На оборону остался один ход Совета.")
			_notify=true
		return
	if result==Result.OPEN:
		# Resolve without taking land away from an absent player. The council
		# remains the only source of unattended occupation or clan changes.
		var cost:int=mini(5,maxi(0,35-c.damage[city]))
		var before:int=r.supply(city)
		r._shift(city,-1)
		c.damage[city]+=cost
		c._mark(city)
		last=w.hub_name(city)+" · налёт, запасы %+d, повреждения +%d%%"%[r.supply(city)-before,cost]
		c._news(last)
	_dispatch(_select(city),(story+1)%LOADS.size())
	c._news(w.hub_name(city)+" · "+LOADS[story][0]+". К городу выдвинулся чужой отряд.")
	_notify=true

func _near()->bool:
	return g.domain.near_city() and g.locals.area()==city

func _gate()->Vector2:
	return w.center(city)+g.locals.DOOR

func _return_for_cart()->bool:
	return not w.active or w.sail() or w.pos().distance_squared_to(tender)>4.*4.

func objective()->Dictionary:
	var title:String=LOADS[story][0]
	var aim:String=w.hub_name(city)
	var hint:="У ворот открой «Гонцы дозора». Спаси караван или сразу веди гарнизон в бой."
	var point=_gate()
	if result!=Result.OPEN:
		point=null
		aim=summary()
		hint="Новый гонец прибудет через "+time_label()+" игрового времени."
	elif cargo==Cargo.AMBUSH and _bound():
		point=r.convoy.site
		aim=["Найти повозку","Отбить налёт","Забрать обоз"][r.convoy.stage]
		hint="В бою держись рядом с телегой. Когда враги падут, подойди и коснись «Спасти обоз»."
	elif cargo==Cargo.ESCORT:
		if _return_for_cart():
			point=tender
			aim="Вернись к обозу"
		else:aim="Проведи обоз к воротам"
		hint="Иди по суше. Если уедешь на карете или отплывёшь, обоз останется на дороге."
	elif cargo in [Cargo.HOME,Cargo.LOST]:
		aim="Защити город"
		hint="Вернись к воротам и открой «Гонцы дозора». Убей предводителя и удержи знамя."
	return {"title":title,"goal":aim,"detail":hint,"point":point,"done":result in [Result.VICTORY,Result.DEFEAT]}

func _walk(at:Vector2,label:String):
	g.heirs.pin("events17",false)
	r._walk(at,label)
	w.guarded_route=true

func open():
	message=""
	_notify=false
	announced=true

func act(action:String):
	if g.page!="events17" or not g.has_save or g.hp<=0.:return
	message=""
	if result!=Result.OPEN:return
	match action:
		"events17:gate","events17:guard":
			if cargo==Cargo.HOME:
				order=int(action.ends_with("guard"))
				g.save_game()
			return
	if not r._peace() or not (g.in_city or w.active or g.locals.active):
		message="Сначала заверши бой или сопровождение и вернись на поверхность."
		return
	if action=="events17:map":
		g.heirs.pin("events17",false)
		g.tracker._map()
		return
	if action=="events17:go":
		_walk(objective().point,"К гонцу дозора")
		return
	if cargo==Cargo.ESCORT:
		if action=="events17:road":_walk(objective().point,"Верни обоз к стенам")
		return
	if cargo==Cargo.AMBUSH and _bound():
		if action=="events17:road":
			if r._collected() and r._near_wagon():r.collect()
			else:_walk(r.convoy.site,"К обозу")
		return
	if not _near():
		message="Доберись до ворот города. Путь можно закрепить в журнале."
		return
	if action=="events17:battle":
		if not r.convoy.is_empty():
			message="Сначала закончи дело обоза в разделе «Кланы и дороги»."
			return
		g.heirs.pin("events17",false)
		_muster=true
		g.start_siege(city,true)
		_muster=false
	elif action=="events17:road" and cargo==Cargo.WAIT:
		if not r.convoy.is_empty():
			message="Сначала закончи дело обоза в разделе «Кланы и дороги»."
			return
		r.area=city
		_launch=true
		r.route(r.RELIEF)
		_launch=false
		if cargo!=Cargo.AMBUSH:
			message=r.msg
			g.panel("events17")
		else:
			g.heirs.pin("events17",false)
			w.navigate(r.convoy.site,true)

func bind():
	if _launch and result==Result.OPEN and cargo==Cargo.WAIT and _bound():
		cargo=Cargo.AMBUSH
		message=""

func raiders(standard:Array)->Array:
	if cargo!=Cargo.AMBUSH or result!=Result.OPEN or not _bound():return standard
	return LOADS[story][2].slice(0,standard.size())

func picked_up(abandoned:bool)->bool:
	if cargo!=Cargo.AMBUSH or result!=Result.OPEN or not _bound():return false
	if abandoned:
		cargo=Cargo.LOST
		return false
	damaged=r.risk>=20.
	tender=w.pos()
	cargo=Cargo.ESCORT
	return true

# Follow the actual ground path; a jump by ship, cart or gate cannot deliver
# this cargo. The last point reached on foot remains a recoverable map target.
func step(dt:float):
	if dt<=0. or not g.has_save or g.page!="" or g.hp<=0. or g.siege.active:return
	if not announced and result==Result.OPEN and g.notice_time<=0. and remaining()<TURNS*c.PERIOD-15 and _near():
		_notify=true
	if _notify and g.notice_time<=0. and (g.in_city or w.active or (g.locals.active and not g.locals.hostile())):
		g.note("Гонцы дозора · "+summary()+" · "+time_label(),3.2)
		_notify=false
		announced=true
	if cargo!=Cargo.ESCORT or result!=Result.OPEN:return
	if not w.active or g.life.is_escort() or not r.convoy.is_empty():
		cart.clear()
		return
	if _return_for_cart():
		cart.hide()
		if w.pos().distance_squared_to(tender)<24.*24.:
			if not is_instance_valid(cart.wagon) or cart.wagon.get_parent()!=w.root:
				cart.clear()
				cart._build(w.root)
			cart.wagon.position=g.floor_pos(tender)
			cart.porter.walking(false)
			cart.wagon.show()
		return
	tender=w.pos()
	cart.follow(g,w,dt)
	if _near():
		cargo=Cargo.HOME
		tender=Vector2.ZERO
		cart.clear()
		if w.travel_target==_gate():w.stop_walk()
		if w.waypoint==_gate():w.waypoint=null
		g.sound.play("loot")
		g.note("Обоз у стен. Открой «Гонцы дозора» и выбери подмогу.",4.)
		g.save_game()

func gate_bonus()->int:return 23 if damaged else 46

func deploy(s):
	if not _muster or result!=Result.OPEN or not s.defending or s.region!=city:return
	result=Result.BATTLE
	if cargo==Cargo.HOME:
		if order==0:
			s.gate_max+=gate_bonus()
			s.gate_hp=s.gate_max
			s.welcome="Караван привёз обшивку · прочность ворот +%d"%gate_bonus()
		else:
			s._ally(s.hero_pos()+Vector2(1.87,-1.65))
			if not damaged:s.barrage_wait+=6.
			s.welcome="Караван привёл бойца"+("" if damaged else " · обстрел отложен на 6 с")
	if c.turn>origin and w.level(city)>=5:
		s._spawn("archer" if story%2==0 else "shaman",Vector2(3.67,5.2))

func settle(i:int,victory:bool,defending:bool):
	if result!=Result.BATTLE or i!=city or not defending:return
	result=Result.VICTORY if victory else Result.DEFEAT
	if victory:
		wins+=1
		g.life.reputation[i]+=2
		var before:int=r.supply(i)
		r.deliver(i,2 if cargo==Cargo.HOME else 1)
		last=w.hub_name(i)+" · оборона, слава +2, запасы %+d"%(r.supply(i)-before)
	else:
		last=w.hub_name(i)+" · враги заняли крепость"
		g.emit_event("watch17",i,"defeat")
	c._news(last)

func draw(h):
	page.paint(h,self)
