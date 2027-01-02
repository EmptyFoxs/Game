extends RefCounted

const ID:=256
const REGION:=34
const KEY:=1024
const TRACE:=1025
const SITES:=["map256_chart","map256_press"]
const SCRAPE:=[Vector2(-.5,-.42),Vector2(.5,-.42),Vector2(.5,.42),Vector2(-.5,.42)]
const STROKE:=[Vector2.LEFT*.55,Vector2.ZERO,Vector2.RIGHT*.55]
const BORDER:=[Vector2(-.54,.31),Vector2(-.16,-.39),Vector2(.53,.08)]
const AFTER:=[
	"На карте лежит настил из двух полос коры. Проводники успели вывести по нему троих, прежде чем Небытие съело край поляны. Остался обломок для Лаита.",
	"В окошке видна тёмная роща за порогом Жнеца. Эрлост удерживает просвет для отставших. По ту сторону Лаит поднял осколок перехода."
]
const SIGNS:=[
	"Оттиски с жёлтым краем развесили на воротах. Караван обошёл рощу, и жители последнего посёлка уже грузят телеги.",
	"На плане проступила ломаная граница Небытия. Караульные перенесли посты на три холма, которых оно ещё не коснулось."
]

static func valid(k:int,n:int)->bool:return k in [KEY,TRACE] and n in range(6)
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0
static func gated(s)->bool:return live(s) and (not s.tracing or stage(s,TRACE)>0)

static func room(l)->int:
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return -1
	if l.kind=="city":return KEY
	if l.kind=="market":return TRACE
	return -1

static func hint(s)->String:
	if s.tracing:return [
		"За воротами Цитадели добудь сырьё. Вместе с ним на руки попадут жёлтые споры.",
		"На рынке у пресса слева возьми бумагу для предупреждения. Справа измерь, как далеко зашло Небытие.",
		"Размочи пыль в чаше внизу. Дождись густой краски и опусти печать.",
		"Встань у правой шкалы. Как только налёт дойдёт до метки, зафиксируй край пятна.",
		"Прокати валик слева через центр вправо и сними первый лист.",
		"Перенеси границу на план. Веди перо слева снизу к верхней точке и дальше к правому краю."
	][stage(s,TRACE)]
	return [
		"Под аркой Цитадели у памятника найди обрывок карты Эрлоста.",
		"У карты слева возьми скребок, чтобы проложить настил. Справа нагрей воду, чтобы открыть окно в рощу.",
		"Сними налёт полосами. Верхнюю пройди слева направо, спустись и очисти нижнюю в обратную сторону.",
		"Встань снизу у котла. Прогрей свёрток до появления пара и отдели верхний слой.",
		"Подхвати настил сверху и протяни через разрыв к нижнему берегу.",
		"Из центра совмести окошко с поляной. Закрепи, когда зелёная точка окажется внутри рамки."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if not gated(s):return "exit"
	if l.kind=="city":
		if s.tracing:return "market"
		return SITES[0] if stage(s) else "landmark"
	return SITES[1] if l.kind=="market" and s.tracing else "exit"

static func listen(l)->bool:
	if room(l)!=KEY or not l.near("landmark"):return false
	var s=l.g.saga
	if not live(s) or s.tracing:return false
	if not stage(s) and not l.danger() and l.g.hp>0.:
		s.witness.progress[KEY]=1
		install(l)
		l.g.save_game()
	l.g.note(hint(s),6.)
	return true

# A failed harvest can also have a depleted node. Only the last successful hit
# in this district supplies the dust. The normal harvest still pays its loot.
static func harvest(s,extra:String):
	if not live(s) or not s.tracing or stage(s,TRACE) or s.g.locals.active:return
	var w=s.g.wild
	if not w.active:return
	var h=w.harvest
	if not h.active() or not h.final or h.rounds<=0 or h.stage!=h.rounds or extra!=str(h.item):return
	if not w.objs.has(h.key) or w.region(w.objs[h.key].pos)!=REGION:return
	s.witness.progress[TRACE]=1

static func press_site(l)->Vector2:
	for i in 240:
		var pos:Vector2=l.data.start+Vector2.from_angle(TAU*i/24.)*(2.25+floori(i/24.)*.6)
		if not l.valid(pos,1.1):continue
		var clear:=true
		for tag in l.sites:
			if pos.distance_to(l.sites[tag].pos)<2.05:
				clear=false
				break
		if clear and not l.nav.plan(l.data.start,pos).is_empty():return pos
	return Vector2.INF

static func install(l):
	var k:=room(l)
	if k<0:return
	var s=l.g.saga
	var key:String=SITES[int(k==TRACE)]
	var side:=result(s,k)
	var n:=stage(s,k)
	if side<0 and (not gated(s) or k!=job(s) or not n):
		if l.sites.has(key):
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	if not l.sites.has(key):
		var p:Vector2=s.witness.Pendulum253.place(l,1013) if k==KEY else press_site(l)
		if not p.is_finite():return
		var node:=MeshInstance3D.new()
		node.name=key
		node.position=Vector3(p.x,0.,p.y)
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
		if k==KEY:l.sites[key].spirit=l.g.castbook.spawn(node,"Дух Эрлоста",Vector2(-.91,-.88))
	var a:Dictionary=l.sites[key]
	var stamp:=n+10*(side+1)
	if a.state==stamp:return
	a.state=stamp
	a.ready=false
	a.age=.0
	a.step=0
	a.node.mesh=Art.new().build(k==TRACE,n,side)
	if a.has("tool"):
		a.tool.queue_free()
		a.erase("tool")
	if side>=0:
		a.title=(["Листовки","Граница"] if k==TRACE else ["Настил","Окно"])[side]
		return
	a.title="Пресс спор" if k==TRACE else "Карта"
	if n>1:a.tool=s.witness.Evac238.part(a.node,Art.new().tool(k==TRACE,n))
	tick_local(l,.0)

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not gated(s):return
	var key:String=SITES[int(s.tracing)]
	if not l.sites.has(key):return
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	var n:=stage(s,job(s))
	if d.length()>1.23:
		a.step=0
		a.age=.0
	if n==1:
		var edge:=int(signf(d.x)) if absf(d.x)>.31 and d.length()<1. else 0
		a.title=(["Бумага","К краю","Шкала"] if s.tracing else ["Скребок","К краю","Котёл"])[1+edge]
		return
	if (n==2 and s.tracing) or (n==3 and not s.tracing):
		var near_bowl:=d.distance_to(Vector2.DOWN*.56)<.29
		a.age=clampf(a.age+dt*(1. if near_bowl else -.6),.0,1.25)
		a.tool.position=Vector3(.0,.99+.34*a.age,.39)
		a.ready=a.age>=1.2 and near_bowl
		a.title=("Прижать" if s.tracing else "Отделить") if a.ready else ("Замочи" if s.tracing else "Жди пар") if near_bowl else "Вниз"
	elif (n==3 and s.tracing) or (n==5 and not s.tracing):
		a.age+=dt
		var x:=.57*cos(PI*a.age/1.65)
		a.tool.position=Vector3(x,.94,.0)
		var aligned:=d.distance_to(Vector2.RIGHT*.56 if s.tracing else Vector2.ZERO)<.29
		a.ready=aligned and (x>.48 if s.tracing else absf(x)<.19)
		a.title=("Отметить" if s.tracing else "Закрепить") if a.ready else "Жди" if aligned else "Вправо" if s.tracing else "В центр"
	elif not s.tracing and n==4:
		if d.distance_to(Vector2.UP*.56)<.29:a.step=1
		a.tool.position=Vector3(.0,.89,clampf(d.y,-.56,.56)*.65-.36 if a.step else -.72)
		a.ready=a.step==1 and d.distance_to(Vector2.DOWN*.56)<.29
		a.title="Прибить" if a.ready else "Вниз" if a.step else "Вверх"
	else:
		var points:Array=SCRAPE if not s.tracing else STROKE if n==4 else BORDER
		if a.step<points.size() and d.distance_to(points[a.step])<.26:a.step+=1
		a.ready=a.step==points.size() and d.distance_to(points.back())<.29
		a.tool.position=Vector3(clampf(d.x,-.55,.55),.92,clampf(d.y,-.45,.45))
		if not s.tracing:a.title=["Влево вверх","Вправо","Вниз","Влево","Очистить"][a.step]
		elif n==4:a.title=["Влево","В центр","Вправо","Снять лист"][a.step]
		else:a.title=["Влево вниз","Вверх","Вправо","Обвести"][a.step]

static func use(l,key:String):
	var k:=room(l)
	if k<0 or key!=SITES[int(k==TRACE)] or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not gated(s) or k!=job(s):return
	var n:=stage(s,k)
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	tick_local(l,.0)
	if not n or (n==1 and (absf(d.x)<=.31 or d.length()>=1.)) or (n>1 and not a.ready):
		l.g.note(hint(s),6.)
		return
	if n<4:
		s.witness.progress[k]=2+int(d.x>0.) if n==1 else n+2
		install(l)
		l.g.note(hint(s),6.)
		l.g.save_game()
		return
	side=n%2
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	s.signal_event("landmark" if k==KEY else "gather",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Дух Эрлоста")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func tool(trace:bool,n:int)->Mesh:
		if n==2 and not trace:
			box(.0,.0,.0,.13,.05,.48,IRON,METAL)
			rod(Vector3.ZERO,U*.24+X*.08,.052,OAK,WOOD)
		elif (n==2 and trace) or (n==3 and not trace):
			for d:float in S:
				jewel(d*.12,.0,.0,.09,BRASS if trace else SNOW,CLOTH)
				jewel(-d*.07,.14,.0,.06,BRASS if trace else SNOW,CLOTH)
		elif not trace and n==4:
			for i in 6:box(.0,.0,-.44+i*.18,.43,.063,.145,BEAM,WOOD)
		elif n==4:rod(-Z*.34,Z*.34,.093,BRONZE,METAL)
		elif trace and n==5:rod(Vector3.ZERO,U*.4+X*.19,.036,SOOT,WOOD)
		else:jewel(.0,.0,.0,.104,ROSE if trace else PINE,LIGHT)
		return finish()

	func build(trace:bool,n:int,side:int)->Mesh:
		for d:float in S:
			for e:float in S:box(d*.56,.39,e*.36,.093,.78,.093,BEAM,WOOD)
			rod(Vector3(d*.73,.82,-.55),Vector3(d*.73,.82,.55),.068,BRASS,METAL)
		box(.0,.75,.0,1.62,.12,1.18,OAK,WOOD)
		box(.0,.82,.0,1.37,.04,1.04,IVORY,CLOTH)
		if trace:
			if n<4 and side<0:
				ring(.0,.39,.83,.15,.98,.25,BRONZE,METAL)
				band(.0,.39,.94,.19,.02,WATER_BLUE,GLASS)
			if n==5 or side==1:
				for i in 3:
					var p:Vector2=BORDER[i]
					jewel(p.x,.86,p.y,.065,ROSE,LIGHT)
					if i and side==1:
						var q:Vector2=BORDER[i-1]
						rod(Vector3(p.x,.86,p.y),Vector3(q.x,.86,q.y),.035,SOOT,STONE)
			elif side==0:
				for i in 3:
					box(i*.36-.36,.86,.0,.31,.041,.65,BRASS,CLOTH)
					jewel(i*.36-.36,.91,.0,.09,ROSE,CLOTH)
			else:box(.54,.866,.0,.043,.045,.55,ROSE,METAL)
		else:
			box(.0,.86,.0,1.28,.027,.53,SOOT,STONE)
			if side==0:
				for i in 6:box(.0,.9,-.45+i*.18,.41,.058,.146,OAK,WOOD)
			elif n==5 or side==1:
				for d:float in S:
					box(d*.21,.895,.0,.038,.045,.47,BRASS,METAL)
					box(.0,.895,d*.21,.45,.045,.038,BRASS,METAL)
				if side==1:
					for i in 3:jewel(i*.11-.11,.943,.0,.094,PINE,LIGHT)
			elif n<4:
				for j in 9:jewel(.47*cos(j*2.6),.91,.27*sin(j*1.9),.113,BRASS,CLOTH)
				if n==3:band(.0,.39,.83,.23,.24,BRONZE,METAL)
		return finish()
