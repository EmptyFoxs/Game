extends "res://realm/routes.gd"

const WINGS:=["Крепостная стена","Стрелковые башни","Кузница","Алхимическая палата","Казармы","Подземный ход"]
const WORK:=[
	"Каменщики кладут второй пояс стены. В обороне каждая ступень добавит воротам 25 прочности.",
	"С дозорных башен бьют по сапёрам каждые 12, 10 или 8 секунд. Урон залпа растёт со ступенью.",
	"Усиль клинки отряда. Каждый удар союзника в осаде станет сильнее на три единицы за ступень.",
	"Лекари лечат тебя и отряд на 7, 14 или 21 единицу каждые 12 секунд обороны замка.",
	"Первая ступень даёт бойца на оборону, третья даёт ещё одного. За каждую ступень стража получает 10 здоровья.",
	"Открой из города ход к реликвии области. В тайниках и сундуках под замком найдёшь ещё 3 серебра за ступень."
]
const NAMES:=["Яромир, щитоносец","Илва, стрелок","Элли, лекарь"]
const TACTICS:=[
	"Щитовой строй. Каждому союзнику полагается ещё 26 здоровья. Яромир держит ряд даже при проломе ворот.",
	"Быстрая перезарядка. Союзники атакуют на 0,32 с чаще. Башни добавляют по 12 урона к залпу.",
	"Полевая помощь. Раз в 12 секунд Элли восстанавливает 12 здоровья бойцам и герою в любом бою за крепость."
]
const KEEP_FEE:=[10,15,13,13,16,11]
var ranks:=[]
var officer:=-1
var agent:=-1
var siege_intel:=-1
var tab:=0
var wing:=0
var captain:=0
var pack:=0
var previous:=""
var page_ui=preload("res://realm/panel.gd").new()
var volley:=0.
var heal:=0.

func setup(game):
	g=game
	w=g.wild
	c=g.politics
	fresh()

func fresh():
	stores=[]
	stores.resize(w.count())
	stores.fill(0)
	jobs=[]
	jobs.resize(w.count())
	jobs.fill(-1)
	marks=[-1,-1,-1,-1]
	convoy={}
	cart.clear()
	ranks=[0,0,0,0,0,0]
	officer=-1
	agent=-1
	siege_intel=-1
	risk=0.
	patrol=-1
	epoch=-1
	msg=""
	confirm=""
	previous=""
	tab=0
	wing=0
	pack=0
	captain=0
	area=0

func read_save(cfg):
	fresh()
	_routes_read(cfg)
	if g.domain.home>=0:
		ranks=_ints(cfg,"ranks",WINGS.size(),0,0,3)
		var id=cfg.get_value(SECTION,"officer",-1)
		if id is int and id>=0 and id<NAMES.size() and ranks[4]>0:officer=id
		for key in ["agent","siege_intel"]:
			var n=cfg.get_value(SECTION,key,-1)
			if n is int and _area(n):set(key,n)

func write(cfg):
	_routes_write(cfg)
	cfg.set_value(SECTION,"ranks",ranks.duplicate())
	for k in ["officer","agent","siege_intel"]:cfg.set_value(SECTION,k,get(k))

func event(kind:String,region:int,detail:String):
	super.event(kind,region,detail)
	if kind=="chest" and g.locals.active and g.locals.hostile() and region==g.domain.home and ranks[5]>0:
		g.town.data.silver+=ranks[5]*3
		g.floating.append({"p":g.xz(g.hero.position),"text":"Подземный ход · +%d"%[3*ranks[5]],"life":1.15,"color":Color("ffdf8f")})

func open():
	if not g.has_save or g.hp<=0. or g.siege.active:return
	previous=g.page
	area=g.locals.area()
	tab=0
	if not convoy.is_empty():area=convoy.region
	if officer>=0:captain=officer
	_notice("")
	w.stop_walk()
	if g.locals.active:g.locals.stop()
	g.panel("realm15")

func back()->bool:
	if g.page!="realm15":return false
	if not confirm.is_empty():
		_notice("")
		return true
	g.panel(previous)
	return true

func draw(h):
	page_ui.paint(h,self)

func cost()->Array:
	var next:int=ranks[wing]+1
	return [KEEP_FEE[wing]*next,next+int(wing==1),next+int(wing in [0,2])]

func _site()->bool:
	return g.domain.home>=0 and g.domain.home==g.locals.area() and g.domain.near_city() and g.domain.surcharge(g.domain.home)==0

func _pay(silver:int,wood:=0,ore:=0)->bool:
	if g.town.data.silver<silver or g.gear.stock(1)<wood or g.gear.stock(0)<ore:
		_notice("Не хватает ресурсов. Серебро, древесину и руду можно получить в открытом мире.",true)
		return false
	g.town.data.silver-=silver
	g.gear.materials[1]-=wood
	g.gear.materials[0]-=ore
	return true

func build_wing():
	if not _site():return _notice("Нужен личный замок. Для стройки вернись домой и погаси розыск.",true)
	if ranks[wing]>=3:return _notice("Работы закончены. Выбери другую постройку.")
	var price:=cost()
	if not _pay(price[0],price[1],price[2]):return
	ranks[wing]+=1
	if g.locals.active and g.locals.kind=="estate":g.locals.streets.refresh(g.domain)
	_save(WINGS[wing]+" · ступень %d из 3"%ranks[wing])

func _appoint():
	if not _site() or ranks[4]==0:return _notice("Построй казармы и вернись в родной город без розыска.",true)
	if captain==officer:return _notice("Этот командир уже служит тебе.")
	if not _pay(10):return
	officer=captain
	_save(NAMES[officer]+" · новый командир отряда")

func _mission(spy:bool):
	if g.domain.home<0:return _notice("Сначала построй замок. Оттуда отправляются разведчики.",true)
	if not g.domain.near_city():return _notice("Приказы гонцам передают с городской площади.",true)
	if spy:
		if c.allied(area):return _notice("Против союзников шпион не работает.",true)
		if siege_intel==area:return _notice("Лазутчик уже ждёт сигнала к штурму.")
		if not _pay(12):return
		siege_intel=area
		_save("Шпион ослабит ворота на 25% при следующем штурме · "+w.hub_name(area))
	else:
		if agent==area:return _notice("Дозор уже на месте.")
		if not _pay(7):return
		agent=area
		_save("Дозор заметил знамя клана «"+c.clan(c.attacker(area))+"». При обороне обстрел задержится на 8 с.")

func _rebuild():
	if area!=g.locals.area() or not g.domain.near_city():return _notice("Нужны местные строители. Вернись в выбранный город.",true)
	if c.damage[area]==0:return _notice("Стены целы, работы не требуются.")
	if not _pay(5,2,1):return
	c.damage[area]=maxi(0,c.damage[area]-35)
	g.life.reputation[area]+=1
	_shift(area,1)
	c._relation(c.owner(area),1)
	c._mark(area)
	c._news(w.hub_name(area)+" · Жители восстановили стены и расчистили дорогу к рынку.")
	_save("Ремонт завершён · +1 к славе и запасам · разрушения %d%%"%c.damage[area])

func _hall():
	if not _site() or ranks[5]==0 or wing!=5:return _notice("Проложи ход и вернись в свой город без розыска.",true)
	g.locals.enter_vault(g.domain.home)

func _council():
	c.open()
	c.area=area
	c.envoy=mini(7,c.owner(area))
	c.previous="realm15"

func _here():
	area=g.locals.area()
	_notice("")

func _service():
	if not g.life.is_escort():return
	if (w.active and w.danger()) or g.locals.hostile():return _notice("Заверши бой и выйди на поверхность.",true)
	var order:Dictionary=g.life.order
	if order.stage==1 and g.life.cart.safe(w):
		g.panel("")
		g.life.open("road",g.locals.area())
		return
	if order.stage==3 and g.locals.area()==order.to and g.domain.near_city():
		g.panel("")
		g.life.open("board",order.to)
		return
	_walk(order.site if order.stage==2 else w.center(order.to),g.life.brief())

func command(cmd:String)->bool:
	if cmd=="realm15" and g.page in ["atlas15","adventure","","keep"]:
		open()
		return true
	if cmd=="realm15_collect" and g.page=="" and g.hp>0.:
		collect()
		return true
	if g.page!="realm15":return false
	if not cmd.begins_with("realm15_"):return false
	if not g.has_save or g.hp<=0.:return true
	var a:=cmd.trim_prefix("realm15_")
	if a=="back":return back()
	if a!=confirm:_notice("")
	var bits:=a.split("_")
	if bits.size()==2 and bits[1].is_valid_int():
		var i:=int(bits[1])
		match bits[0]:
			"tab":
				if i>=0 and i<5:tab=i
			"wing":
				if i>=0 and i<WINGS.size():wing=i
			"officer":
				if i>=0 and i<NAMES.size():captain=i
			"pack":
				if i>=0 and i<HERDS.size():pack=i
		return true
	match a:
		"prev","next":area=posmod(area+(-1 if a=="prev" else 1),w.count())
		"here":_here()
		"track":track(pack)
		"titans":g.dangers.open()
		"repair":_rebuild()
		"keep":
			g.domain.direct=false
			g.domain._say("")
			g.panel("keep")
		"council":_council()
		"law":
			g.domain.direct=false
			g.domain._say("")
			g.panel("justice")
		"escort":route(0)
		"service":_service()
		"rescue":route(RELIEF)
		"raid":route(RAID)
		"leave":abandon()
		"follow":follow_road()
		"build":build_wing()
		"vault":_hall()
		"appoint":_appoint()
		"spy","scout":_mission(a=="spy")
		"front":
			area=g.locals.area()
			for i in w.count():
				if c.danger[i]*100+c.damage[i]>c.danger[area]*100+c.damage[area]:area=i
		"mark":
			w.waypoint=w.center(area)
			_save("В атласе отмечен город · "+w.hub_name(area))
	return true

# Siege hooks apply only to current actors. No transient buffs enter a save.
func deploy(s):
	var home:bool=s.defending and s.region==g.domain.home
	if home:
		s.gate_max+=25.*ranks[0]
		s.gate_hp=s.gate_max
		if ranks[4]>0:s._ally(s.hero_pos()+Vector2(-1.85,-1.45))
		if ranks[4]==3:s._ally(s.hero_pos()+Vector2(1.85,-1.45))
	if s.defending and agent==s.region:
		agent=-1
		s.barrage_wait+=8.
		s.welcome="Сигнал дозора · первый вражеский залп задержан на 8 с"
	if not s.defending and siege_intel==s.region:
		siege_intel=-1
		s._gate_hit(s.gate_max*.25)
		s.welcome="Шпион надрубил засов · ворота потеряли 25% прочности"
	g.events17.deploy(s)
	volley=4.5
	heal=12.

func siege_tick(s,dt:float):
	var home:bool=s.defending and s.region==g.domain.home
	if home and ranks[1]>0:
		volley-=dt
		if volley<=0.:
			volley=.75
			var enemy:Dictionary={}
			var dist:=INF
			for f in g.foes:
				if f.dead:continue
				var priority:float=s._pos(f).length_squared()-(600. if f.get("sapper",false) else 0.)
				if priority<dist:
					dist=priority
					enemy=f
			if not enemy.is_empty():
				volley=14.-2.*ranks[1]
				var point:Vector2=s._pos(enemy)
				var from:=Vector3(6.12*signf(point.x+.001),4.45,.16)
				s._shot(from,point,false)
				s.shots.back().watchtower=(14.+10.*ranks[1]+(12. if officer==1 else 0.))*s._scale
				g.sound.play("rune")
	var amount:float=(7.*ranks[3] if home else 0.)+(12. if officer==2 else 0.)
	if amount<=0.:return
	heal-=dt
	if heal<=0.:
		heal=12.
		g.hp=minf(g.max_hp,g.hp+amount)
		g.ring(s.hero_pos(),1.8,s.GREEN,.74)
		for a in s.squad:
			if not a.dead:
				a.hp=minf(a.maximum,a.hp+amount)
				g.ring(s._pos(a),1.19,s.GREEN,.6)
