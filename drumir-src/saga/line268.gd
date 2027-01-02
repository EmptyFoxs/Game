extends RefCounted

const ID:=268
const REGION:=0
const KEY:=1072
const TRACE:=1073
const SITES:=["line268_door","line268_pulses"]
const AFTER:=[
	"Мира держит синюю нить двумя пальцами. Из стекла доносится голос Лаита. «Брат, я здесь».",
	"Соседи подхватили дверь. В раструбе слышен голос Лаита. «Брат, ты слышишь меня?»"
]
const SIGNS:=[
	"Слабая точка снова пульсирует сама. Мира отпускает нить, но стук не обрывается.",
	"Два сердца бьются в лад. На площади дети повторяют ритм, хлопая в ладоши."
]

static func valid(k:int,n:int)->bool:return k in [KEY,TRACE] and n in range(6)
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0
static func room(l)->int:
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return -1
	if l.kind=="city":return TRACE
	if l.kind=="house":return KEY
	return -1

# The shell from the place of power tells Mira which end is still warm.
static func weak(s)->int:return 1 if result(s,1069)==1 else -1

static func hint(s)->String:
	if s.tracing:return [
		"На площади Ясного города спроси Миру о двух точках.",
		"Слева поддержи слабый пульс. Справа сведи ритмы братьев.",
		"Справа коснись точки, когда она погаснет." if weak(s)>0 else "Слева коснись точки, когда она погаснет.",
		"У верхней перемычки дождись, пока бусины сравняются.",
		"Отойди вниз. Дай сердцу дважды ударить самому.",
		"Слева замедли, справа ускорь. Сведи бусины и иди в центр."
	][stage(s,TRACE)]
	return [
		"В доме Миры найди у двери синюю нить и раструб.",
		"Слева возьми нить. Справа помоги соседям пронести раструб.",
		"Подхвати нить справа и веди через центр влево." if weak(s)>0 else "Подхвати нить слева и веди через центр вправо.",
		"Толкни дверь сверху вниз через центр.",
		"Из центра шагни вниз к метке и держи нить.",
		"Пропусти раструб сбоку. Потом говори из центра."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if room(l)!=job(s):return "house" if l.kind=="city" else "exit"
	if s.tracing and not stage(s,TRACE):return "companion"
	return SITES[int(s.tracing)]

static func begin(l)->bool:
	if room(l)!=TRACE or not l.near("companion") or l.visitor!="Мира":return false
	var s=l.g.saga
	if not live(s) or not s.tracing or l.danger() or l.g.hp<=0.:return false
	if not stage(s,TRACE):advance(l,TRACE,1)
	else:l.g.note(hint(s),6.)
	return true

static func install(l):
	var k:=room(l)
	if k<0:return
	var s=l.g.saga
	var key:String=SITES[int(k==TRACE)]
	var side:=result(s,k)
	var n:=stage(s,k)
	if side<0 and (not live(s) or k!=job(s) or (k==TRACE and not n)):
		if l.sites.has(key):
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	if not l.sites.has(key):
		var p:Vector2=s.witness.Pendulum253.place(l,1013) if k==TRACE else s.witness.Map256.press_site(l)
		if not p.is_finite():return
		var node:=MeshInstance3D.new()
		node.name=key
		node.position=Vector3(p.x,0.,p.y)
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
	var a:Dictionary=l.sites[key]
	var stamp:=n+10*(side+1)
	if a.state==stamp:return
	a.state=stamp
	a.age=.0
	a.ready=false
	a.step=0
	a.node.mesh=Art.new().build(k==TRACE,n,side)
	for child in a.node.get_children():child.queue_free()
	a.erase("tool")
	a.erase("twin")
	a.erase("helper")
	if k==KEY and (n==5 or side==1):
		a.helper=l.g.castbook.spawn(a.node,"Соседка Миры",Vector2(-.63,-.79))
		a.helper.scale*=.82
	if side>=0:
		a.title=(["Два удара","Созвучие"] if k==TRACE else ["Нить","Раструб"])[side]
		return
	a.title="Две точки" if k==TRACE else "У двери"
	if n>1:
		var parts=s.witness.Evac238
		a.tool=parts.part(a.node,Art.new().tool(k==TRACE,n))
		if k==TRACE:a.twin=parts.part(a.node,Art.new().pulse())
		if k==TRACE and n==5:a.age=weak(s)*.57
	tick_local(l,.0)

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s) or room(l)!=job(s):return
	var key:String=SITES[int(s.tracing)]
	if not l.sites.has(key):return
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	var n:=stage(s,job(s))
	if not n:return
	var edge:=int(signf(d.x)) if absf(d.x)>.31 and d.length()<.96 else 0
	if n==1:
		a.title=(["Пульс","К краю","Свести"] if s.tracing else ["Нить","К краю","Дверь"])[edge+1]
		return
	if s.tracing:pulses(a,n,d,edge,weak(s),dt)
	else:door(a,n,d,edge,weak(s),dt)

static func pulses(a:Dictionary,n:int,d:Vector2,edge:int,end:int,dt:float):
	if n==5:
		a.age=clampf(a.age+edge*dt*.61,-.62,.62)
	else:a.age+=dt
	var swing:=sin(a.age*2.8)
	a.tool.position=Vector3(end*.52,2.39,-.47)
	a.twin.position=Vector3(-end*.52,2.39,-.47)
	match n:
		2:
			a.tool.visible=swing>-.49
			a.twin.scale=Vector3.ONE*(1.1+.31*swing)
			a.ready=edge==end and not a.tool.visible
			a.title="Подхвати" if a.ready else "Жди" if edge==end else "Вправо" if end>0 else "Влево"
		3:
			a.tool.position.y+=.44*swing
			a.twin.position.y-=.44*swing
			var top:=d.distance_to(Vector2.UP*.6)<.28
			a.ready=top and absf(swing)<.37
			a.title="Сцепить" if a.ready else "Жди" if top else "Вверх"
		4:
			var free:=d.distance_to(Vector2.DOWN*.65)<.28
			if not free:a.age=.0
			a.tool.scale=Vector3.ONE*(.76+.64*maxf(.0,-cos(a.age*TAU)))
			a.ready=a.age>=1.96 and free
			a.title="Отпустить" if a.ready else "Слушай" if free else "Вниз"
		5:
			a.tool.position.y+=a.age
			a.ready=absf(a.age)<.18 and d.length()<.27
			a.title="В лад" if a.ready else "В центр" if absf(a.age)<.18 else "Вправо" if a.age<0 else "Влево"

static func door(a:Dictionary,n:int,d:Vector2,edge:int,end:int,dt:float):
	var center:=d.length()<.26
	match n:
		2,3:
			var axis:=Vector2.RIGHT*end if n==2 else Vector2.UP
			if d.length()>1.04 or absf(axis.cross(d))>.35:a.step=0
			if d.distance_to(axis*.57)<.26:a.step=1
			if a.step==1 and center:a.step=2
			a.ready=a.step==2 and d.distance_to(-axis*.57)<.26
			var aim:=axis if not a.step else -axis
			a.title=("Продеть" if n==2 else "Упереть") if a.ready else "В центр" if a.step==1 else ("Влево" if aim.x<0 else "Вправо") if n==2 else "Вверх" if aim.y<0 else "Вниз"
			var pull:=clampf(d.dot(axis),-.57,.57) if a.step else .57
			a.tool.position=Vector3(axis.x*pull if n==2 else -.66,1.12,-.26)
			if n==3:a.tool.rotation.y=(.57-pull)*1.21
		4:
			if center:a.step=1
			if d.length()>.97 or absf(d.x)>.42:a.step=0
			var taut:=d.distance_to(Vector2.DOWN*.59)<.23
			a.age=minf(1.,a.age+dt) if a.step and taut else .0
			a.tool.position=Vector3(.0,1.25-clampf(d.y,.0,.74),-.24)
			a.ready=a.age>=.98
			a.title="Связать" if a.ready else "Держи" if taut and a.step else "К метке" if a.step else "В центр"
		5:
			if not a.step:
				a.age=minf(1.46,a.age+dt) if edge else .0
				if a.age>=1.45:a.step=1
			a.tool.position=Vector3(.0,1.,-.95+a.age*.76)
			a.helper.position.z=a.tool.position.z-.2
			a.ready=a.step and center
			a.title="Говорить" if a.ready else "В центр" if a.step else "Жди" if edge else "В сторону"

static func advance(l,k:int,n:int):
	var s=l.g.saga
	s.witness.progress[k]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func use(l,key:String):
	var k:=room(l)
	if k<0 or key!=SITES[int(k==TRACE)] or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	tick_local(l,.0)
	if (n==1 and (absf(d.x)<=.31 or d.length()>=.96)) or (n>1 and not a.ready):
		l.g.note(hint(s),6.)
		return
	if n<4:advance(l,k,1 if not n else 2+int(d.x>0.) if n==1 else n+2)
	else:complete(l,k,n%2)

static func complete(l,k:int,side:int):
	var s=l.g.saga
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	s.signal_event("meet" if k==TRACE else "room",REGION,s.speaker() if k==TRACE else l.kind)
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Мира")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func pulse()->Mesh:
		jewel(.0,.0,.0,.134,SNOW,LIGHT)
		return finish()

	func horn(y:=.0):
		for j in 6:
			var c:=Vector3(.0,y,j*.1)
			rod(c,c+Z*.1,.08+.012*j*j,BRASS,METAL,12,.08+.012*(j+1)*(j+1))
		rod(y*U+.6*Z,y*U+.61*Z,.44,DARK,WOOD,12)

	func tool(trace:bool,n:int)->Mesh:
		if trace:jewel(.0,.0,.0,.13,FIRE,LIGHT)
		elif n==3:box(.65,.0,.0,1.32,1.88,.075,OAK,WOOD)
		elif n==5:horn()
		else:
			rod(-U*.14,U*.14,.12,WATER_BLUE,CLOTH)
			jewel(.0,.17,.0,.085,BRASS,METAL)
		return finish()

	func build(trace:bool,n:int,side:int)->Mesh:
		if trace:
			band(.0,.0,.0,.76,.16,IRON,METAL)
			for d:float in S:
				rod(.71*d*X-.47*Z,.71*d*X+2.94*U-.47*Z,.052,BRONZE,METAL)
				jewel(.71*d,2.96,-.47,.097,BRASS,METAL)
			for j in 3:box(.0,1.95+.44*j,-.51,1.42,.04,.045,WATER_BLUE,CLOTH)
			if side>=0:
				for d:float in S:
					jewel(.52*d,2.39,-.47,.15,SNOW if d>0 else FIRE,LIGHT)
					if side==1:rod(Vector3(.52*d,2.39,-.47),Vector3(.0,1.95,-.47),.038,BRASS,METAL)
				if side==0:jewel(.0,2.39,-.47,.086,FIRE,LIGHT)
		else:
			for d:float in S:
				box(.74*d,1.,-.31,.13,2.,.14,BEAM,WOOD)
			box(.0,2.02,-.31,1.69,.1,.21,OAK,WOOD)
			if n in [2,4] or side==0:
				box(.0,1.09,-.42,1.38,1.63,.06,DARK,GLASS)
				for d:float in S:rod(Vector3(.71*d,1.18,-.24),Vector3(.0,.66,-.24),.039,WATER_BLUE,CLOTH)
				band(.0,.59,.02,.19,.06,BRASS,METAL)
				if side==0:jewel(.0,.66,-.24,.16,SNOW,LIGHT)
			elif side==1:
				band(.0,.0,.0,.26,.65,OAK,WOOD)
				rod(.65*U,1.11*U,.14,BRASS,METAL)
				horn(1.11)
		return finish()
