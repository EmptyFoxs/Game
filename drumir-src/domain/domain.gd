extends RefCounted

# Persistence is per hero. The estate is a private holding and never
# silently transfers the political ownership of the town.
const TINTS:=[Color("c03535"),Color("2e88bf"),Color("20a178")]
const WINGS:=["Надвратная башня","Торговый двор","Оружейная"]
const HELP:=[
	"Каждая ступень даёт воротам 30 прочности при обороне. На второй ступени к тебе присоединяется ещё один стражник.",
	"За каждые две минуты в игре казна получает на 4 серебра больше за ступень. В осаждённой области доход вдвое меньше.",
	"Кузнец откладывает по одной руде за ступень каждые две минуты. Забери её в казне вместе с серебром."
]
const LIMIT:=360.
const TURN:=120.
const TAX:=8
const Shops=preload("res://market/shops.gd")
var g
var ui=preload("res://domain/panel.gd").new()
var home:=-1
var ranks:=[0,0,0]
var cash:=0
var ore:=0
var age:=0.
var heat:=[]
var waits:=[]
var loot:=-1
var pick:=-1
var needle:=0.
var centre:=0.
var serial:=0
var choice:=0
var msg:=""
var confirm:=""
var direct:=false
var caution:=false
var last_warned:=-1
var safe_check:=1.

func setup(game):g=game

func fresh():
	home=-1
	ranks=[0,0,0]
	cash=0
	ore=0
	age=0.
	heat.resize(g.wild.count())
	heat.fill(0.)
	waits.resize(g.wild.count())
	waits.fill(0.)
	loot=-1
	pick=-1
	serial=0
	choice=0
	confirm=""
	msg=""
	direct=false
	caution=false
	last_warned=-1
	safe_check=1.

func tint()->Color:return TINTS[clampi(g.build.dye,0,2)]
func surcharge(i:int)->int:return ceili(heat[i]/TURN)*10 if i>=0 and i<heat.size() else 0
func here()->int:return g.locals.area()
func label(i:int)->String:return g.wild.hub_name(i)
func fine()->int:return surcharge(here())*2
func yield_silver()->int:
	return (TAX+4*ranks[1])/(2 if home>=0 and g.politics.danger[home]>=2 else 1)
func value()->int:return 22+g.wild.tier(loot) if loot>=0 else 0
func near_city()->bool:
	if g.in_city:return true
	if g.locals.active:return not g.locals.hostile()
	return g.wild.active and not g.wild.sail() and g.wild.pos().distance_squared_to(g.wild.center(here()))<=225. and not g.wild.danger()

func write(cfg):
	for k in ["home","ranks","cash","ore","age","heat","waits","loot","serial"]:
		var v=get(k)
		cfg.set_value("domain",k,v.duplicate() if v is Array else v)

func read_save(cfg):
	fresh()
	if not cfg.has_section("domain"):return
	for k in ["home","loot","serial","cash","ore"]:
		var n=cfg.get_value("domain",k,get(k))
		if n is int:set(k,n)
	if home<0 or home>=g.wild.count() or not g.wild.visited(home):home=-1
	if loot<0 or loot>=g.wild.count():loot=-1
	serial=clampi(serial,0,1000000)
	cash=clampi(cash,0,160) if home>=0 else 0
	ore=clampi(ore,0,24) if home>=0 else 0
	var t=cfg.get_value("domain","age",0.)
	if t is float and is_finite(t):age=clampf(t,0.,TURN)
	for key in ["ranks","heat","waits"]:
		var arr=cfg.get_value("domain",key,[])
		if not arr is Array:continue
		var dst:Array=get(key)
		for i in mini(dst.size(),arr.size()):
			if key=="ranks":
				if home>=0 and arr[i] is int:dst[i]=clampi(arr[i],0,3)
			elif (arr[i] is float or arr[i] is int) and is_finite(float(arr[i])):dst[i]=clampf(float(arr[i]),0.,LIMIT)

func notify(kind:String,i:int,_detail:String):
	if i<0 or i>=heat.size():return
	if kind in ["contract","siege"] and heat[i]>0.:
		heat[i]=maxf(0.,heat[i]-TURN)
		last_warned=-1
	if kind=="siege" and home==i:
		cash=mini(160,cash+12)
		ore=mini(24,ore+1)

func tick(dt:float):
	if not g.has_save or g.hp<=0. or dt<=0.:return
	if home>=0:
		age+=dt
		if age>=TURN:
			age=fmod(age,TURN)
			cash=mini(160,cash+yield_silver())
			ore=mini(24,ore+ranks[2])
	safe_check-=dt
	if safe_check>0.:return
	var elapsed:=1.-safe_check
	safe_check=1.
	var battle:bool=g.siege.active or (g.wild.active and g.wild.danger()) or (g.locals.hostile() and g.locals.danger())
	for i in heat.size():
		if waits[i]>0.:waits[i]=maxf(0.,waits[i]-elapsed)
		if not battle and heat[i]>0.:heat[i]=maxf(0.,heat[i]-elapsed)
	if not battle and near_city():
		var i:=here()
		if heat[i]>0. and last_warned!=i and g.notice_time<=0.:
			last_warned=i
			g.note("Розыск  ·  Наценка %d%%  ·  Штраф %d серебра"%[surcharge(i),fine()],3.2)
	else:last_warned=-1

func _say(message:String,warning:=false):
	msg=message
	caution=warning
	confirm=""
	g.hud.queue_redraw()

func _commit(s:String,warning:=false):
	_say(s,warning)
	g.save_game()
	g.sound.play("hit" if warning else "loot")

func shortcut(h):
	if not (g.in_city or g.wild.active or (g.locals.active and not g.siege.active)):return
	var p:=Vector2(h.size.x-153,401) if g.in_city else Vector2(h.size.x-131 if g.locals.active else h.size.x-96,269)
	var w:=250 if g.in_city else (212 if g.locals.active else 154)
	h.button("adventure_open","Приключения",p,w,false,54)
	if surcharge(here())>0:h.gem(p+Vector2(-w*.5+3,0),8,Color("ff7457"))

func draw(h):ui.draw(self,h)
func back():
	if pick>=0:
		pick=-1
		_say("Стража заметила попытку. Розыск остался.",true)
		return
	if confirm!="":
		_say("")
		return
	_say("")
	if g.page=="adventure" or direct:
		direct=false
		g.panel("")
	else:g.panel("adventure")

func use(key:String):
	if not g.locals.active or g.locals.kind!="estate" or here()!=home:return
	if key in ["house17_0","house17_1","house17_2","house17_3"] and g.estate17.linked():
		g.heirs.command("estate17")
		g.estate17.select(key.right(1).to_int())
		return
	if key=="keep_cellar" and g.realm.ranks[5]>0:
		if surcharge(home)>0:g.note("Погаси розыск, чтобы открыть подземный ход.",3.)
		else:g.locals.enter_vault(home)
		return
	direct=true
	choice={"keep_gate":0,"keep_market":1,"keep_forge":2}.get(key,0)
	_say("")
	g.panel("keep")

func command(cmd:String)->bool:
	if cmd=="adventure_open" and g.has_save and g.hp>0. and g.page=="" and not g.siege.active:
		if not (g.wild.active or g.locals.active or g.in_city):return false
		if g.wild.active:g.wild.stop_walk()
		if g.locals.active:g.locals.stop()
		direct=false
		_say("")
		g.panel("adventure")
		return true
	if g.page not in ["adventure","keep","justice"]:return false
	if cmd=="adv_back":back()
	elif g.page=="adventure":
		_say("")
		match cmd:
			"adv_boss":g.dangers.open()
			"adv_pet":g.frontier.open()
			"adv_market":g.life.open_shop()
			"adv_keep":g.panel("keep")
			"adv_law":g.panel("justice")
			"adv_ride":
				g.stable.pace_mode=(g.stable.pace_mode+1)%3
				_commit("Темп передвижения сохранён. В бою скорость не меняется.")
	elif g.page=="keep":_keep(cmd)
	elif g.page=="justice":_law(cmd)
	g.hud.queue_redraw()
	return true

func _funds(price:int,wood:int,iron:int)->bool:
	return g.town.data.silver>=price and g.gear.stock(1)>=wood and g.gear.stock(0)>=iron
func cost()->Array:
	if home<0:return [45,4,3]
	var next:int=ranks[choice]+1
	return [22*next,2*next+(2 if choice==1 else 0),2*next+(2 if choice!=1 else 0)]
func _build():
	if not near_city() or (home>=0 and home!=here()):return _say("Для строительства вернись в своё поселение.",true)
	if surcharge(here())>0:return _say("Стража задержала грамоту. Сначала погаси розыск.",true)
	if home>=0 and ranks[choice]>=3:return _say("Постройка полностью улучшена.")
	var c:=cost()
	if not _funds(c[0],c[1],c[2]):return _say("Не хватает серебра или материалов.",true)
	if home<0 and confirm!="build":
		confirm="build"
		msg="Закрепить замок здесь навсегда? Выбрать другую область потом нельзя."
		caution=false
		return
	g.town.data.silver-=c[0]
	g.gear.materials[1]-=c[1]
	g.gear.materials[0]-=c[2]
	if home<0:
		home=here()
		g.wild.known[home]=true
		_commit("Грамота подписана. Войди во двор замка и осмотри владения.")
	else:
		ranks[choice]+=1
		if g.locals.active and g.locals.kind=="estate":g.locals.streets.refresh(self)
		_commit("%s   ·   Ступень %d"%[WINGS[choice],ranks[choice]])

func _keep(cmd:String):
	if cmd in ["adv_w0","adv_w1","adv_w2"]:
		choice=cmd.right(1).to_int()
		_say("")
		return
	if cmd=="adv_build":
		_build()
		return
	if home<0:return
	match cmd:
		"adv_visit":
			if not near_city():return _say("Отправиться в замок можно из любого поселения вне боя.",true)
			if surcharge(here())>=20:return _say("Стража закрыла выезд. Сними розыск до первой ступени.",true)
			if g.locals.active and g.locals.kind=="estate":g.panel("")
			else:g.locals.enter(home,"estate")
		"adv_take":
			if not near_city() or here()!=home:return _say("Казначей ждёт в родном городе.",true)
			if cash+ore==0:return _say("Казна пока пуста.")
			var note:="Казначей выдал %d серебра и %d руды."%[cash,ore]
			g.town.data.silver+=cash
			g.gear.materials[0]+=ore
			ore=0
			cash=0
			_commit(note)
		"adv_defend":
			if not near_city() or here()!=home:return _say("Прибыть на защиту можно из своего поселения.",true)
			if confirm!="defend":
				confirm="defend"
				caution=true
				msg="Позвать гарнизон? При поражении область перейдёт к другому клану."
				return
			confirm=""
			g.start_siege(home,true)

func _offend(i:int,seconds:float,delay:float):
	heat[i]=minf(LIMIT,heat[i]+seconds)
	waits[i]=delay
	last_warned=-1

func hit_zone()->float:return .52-.08*maxi(0,pick)
func animate(dt:float):
	if pick>=0:needle=fposmod(needle+dt*(2.45+.48*pick),TAU)
func _law(cmd:String):
	var i:=here()
	if not near_city():return _say("Дойди до площади или войди в городской квартал.",true)
	if pick>=0:
		if cmd!="law_pick":return
		if absf(angle_difference(needle,centre))>hit_zone():
			pick=-1
			_commit("Засов лязгнул. Дозор заметил тебя. Теперь можно заплатить штраф.",true)
		elif pick==2:
			pick=-1
			heat[i]=maxf(0.,heat[i]-TURN)
			loot=i
			_commit("Реликвия у тебя. Скупщик примет её в другом поселении.")
		else:
			centre=fposmod(centre+2.1+pick*.64,TAU)
			pick+=1
			g.sound.play("rune")
		return
	if cmd=="law_pay":
		if not fine():return
		if g.town.data.silver<fine():return _say("Серебра не хватает. Выполни поручение с доски или пережди.",true)
		g.town.data.silver-=fine()
		heat[i]=0.
		_commit("Штраф уплачен. Стража сняла розыск.")
	elif cmd=="law_fence":
		if loot<0:return
		if loot==i:return _say("Здесь знают клеймо. Найди скупщика в другом городе.",true)
		var coins:=value()
		g.town.data.silver+=coins
		loot=-1
		_commit("Скупщик заплатил %d серебра."%coins)
	elif cmd in ["law_lift","law_chest"]:
		if waits[i]>0.:return _say("Стража ещё обходит рынок.",true)
		if surcharge(i)>=30:return _say("Под усиленной охраной. Сначала снизь розыск.",true)
		if cmd=="law_chest" and loot>=0:return _say("Сначала продай украденную реликвию.",true)
		if confirm!=cmd:
			confirm=cmd
			caution=true
			msg="Повторное нажатие начнёт кражу. Если стража заметит, вырастут цены."
			return
		confirm=""
		if cmd=="law_lift":
			var mat:int=g.wild.resources(i)[0]
			g.gear.materials[mat]+=2
			g.town.data.silver+=8
			_offend(i,TURN,32.)
			_commit("Добыча   ·   8 серебра и %s ×2. Свидетель позвал стражу."%g.gear.label(mat).to_lower(),true)
		else:
			serial+=1
			pick=0
			needle=0.
			centre=1.3+fmod(serial*.89+i*.51,3.6)
			_offend(i,TURN,55.)
			_say("")
			# A forced quit is an interrupted attempt. A clean opening
			# cancels only the extra warrant created for this attempt.
			g.save_game()
