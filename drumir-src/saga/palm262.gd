extends RefCounted

const ID:=262
const REGION:=0
const KEY:=1048
const TRACE:=1049
const SITES:=["palm262_window","palm262_prints"]
const AFTER:=[
	"Таня отвечает пятым жестом. За стеклом виден Сиреневый.",
	"Задвижка сдвинулась. Сиреневый заглянул в открытое окно."
]
const SIGNS:=[
	"На тёплом стекле Таня вывела пальцем имя Араш.",
	"На кальке остался завиток. Такой же на табличке в храме."
]
const REVERSE:=[Vector2.DOWN,Vector2.RIGHT,Vector2.LEFT,Vector2.UP]
const NAMES:=["Кнопка ↓","Стекло →","Сердце ←","Лоб ↑"]

static func valid(k:int,n:int)->bool:return k in [KEY,TRACE] and n in range(6)
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0
static func recorded(s)->bool:return s.answers.size()>261 and s.answers[261]==1

static func room(l)->int:
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return -1
	if l.kind=="city":return KEY
	if l.kind=="house":return TRACE
	return -1

static func hint(s)->String:
	if s.tracing:return [
		"В доме Миры найди две ладони на стекле.",
		"Слева верни тепло, справа возьми кальку для сверки.",
		"Грей руку справа. Неси тепло влево, пока не остыла.",
		"Сними линии с обеих ладоней. Начни с любой стороны.",
		"Держи ладонь в центре. Когда Таня ответит, отступи вниз.",
		"Запись перевёрнута. Приложи кальку снизу к стеклу." if recorded(s) else "Таня говорит вживую. Приложи кальку сверху к стеклу."
	][stage(s,TRACE)]
	return [
		"Найди окно Тани у памятника на площади Ясного города.",
		"Слева повтори жесты наоборот, справа выбей новый ритм.",
		"Нажимай по порядку. Низ, право, лево, верх.",
		"Рука справа? Стучи слева. Затем ответь с другой стороны.",
		"Жди внизу. Ответь сверху, когда Таня поднимет ладонь.",
		"Приподними крюк сверху и сдвинь задвижку направо."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if l.kind=="city":
		if s.tracing:return "house"
		return SITES[0] if stage(s) else "landmark"
	return SITES[1] if l.kind=="house" and s.tracing else "exit"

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

static func install(l):
	var k:=room(l)
	if k<0:return
	var s=l.g.saga
	var key:String=SITES[int(k==TRACE)]
	var side:=result(s,k)
	var n:=stage(s,k)
	if side<0 and (not live(s) or k!=job(s) or (k==KEY and not n)):
		if l.sites.has(key):
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	if not l.sites.has(key):
		var p:Vector2=s.witness.Pendulum253.place(l,1013) if k==KEY else s.witness.Map256.press_site(l)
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
	a.ready=false
	a.age=.0
	a.step=0
	a.node.mesh=Art.new().build(k==TRACE,n,side,recorded(s))
	if a.has("tool"):
		a.tool.queue_free()
		a.erase("tool")
	if side>=0:
		a.title=(["Имя","Завиток"] if k==TRACE else ["Жест","Ставня"])[side]
		return
	a.title="Ладони" if k==TRACE else "Окно"
	if n>1:a.tool=s.witness.Evac238.part(a.node,Art.new().tool(k==TRACE,n))
	tick_local(l,.0)

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var key:String=SITES[int(s.tracing)]
	if not l.sites.has(key):return
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	var n:=stage(s,job(s))
	if not n:return
	if d.length()>1.32:
		a.step=0
		a.age=.0
	var edge:=int(signf(d.x)) if absf(d.x)>.31 and d.length()<.96 else 0
	if n==1:
		a.title=(["Тепло","К краю","Калька"] if s.tracing else ["Жесты","К краю","Стук"])[1+edge]
		return
	var top:=d.distance_to(Vector2.UP*.56)<.28
	var bottom:=d.distance_to(Vector2.DOWN*.56)<.28
	a.ready=false
	if s.tracing:
		match n:
			2:
				a.age=clampf(a.age+dt*(1. if edge>0 else -.42),.0,1.35)
				a.tool.position=Vector3(clampf(d.x,-.4,.4),.95+a.age*.21,.06)
				a.tool.scale=Vector3.ONE*(.45+a.age*.5)
				a.ready=a.age>.68 and edge<0
				a.title="Согреть" if a.ready else "Влево" if a.age>1.21 else "Грей" if edge>0 else "Вправо"
			3:
				a.tool.position=Vector3(clampf(d.x,-.4,.4),1.18,.12)
				a.ready=edge!=0 and (a.step==0 or a.step==-edge)
				a.title="Снять" if a.ready else "Вправо" if a.step<0 else "Влево" if a.step>0 else "К краю"
			4:
				if d.length()<.27:a.age=minf(1.35,a.age+dt)
				elif a.age<1.35:a.age=.0
				a.tool.position=Vector3(-.38+a.age*.29,1.1,.09)
				a.ready=bottom and a.age>=1.35
				a.title="Прочесть" if a.ready else "Отступи ↓" if a.age>=1.35 else "Жди" if d.length()<.27 else "В центр"
			5:
				var matched:=bottom if recorded(s) else top
				a.age=clampf(a.age+(1. if matched else -1.)*dt,.0,1.)
				a.tool.position=Vector3(.0,1.15-d.y*.27,.07+.28*(1.-a.age))
				a.ready=matched and a.age>=1.
				a.title="Сверить" if a.ready else "Прижми" if matched else "Снизу" if recorded(s) else "Сверху"
	else:
		match n:
			2:
				var point:Vector2=REVERSE[a.step]*.56
				a.tool.position=Vector3(point.x*.76,1.26-point.y*.55,.04)
				a.ready=d.distance_to(point)<.28
				a.title="Коснуться" if a.ready else NAMES[a.step]
			3:
				a.age=fmod(a.age+dt,3.2)
				var shift:=.47*cos(TAU*a.age/3.2)
				a.tool.position=Vector3(shift,1.21,.04)
				a.ready=edge*shift<-.25 and edge==(-1 if not a.step else 1)
				a.title="Стучи" if a.ready else "Жди" if edge==(-1 if not a.step else 1) else "Вправо" if a.step else "Влево"
			4:
				if bottom:a.age=minf(1.25,a.age+dt)
				a.tool.position=Vector3(.0,.94+a.age*.47,.06)
				a.ready=top and a.age>=1.25
				a.title="Ответить" if a.ready else "Вверх" if a.age>=1.25 else "Жди" if bottom else "Вниз"
			5:
				if top:a.step=1
				if bottom:a.step=0
				a.tool.position=Vector3(clampf(d.x,.0,.49) if a.step else .0,1.2+.18*a.step,.04)
				a.ready=a.step==1 and edge>0
				a.title="Открыть" if a.ready else "Вправо" if a.step else "Вверх"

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
	if k==KEY and ((n==2 and a.step<3) or (n==3 and not a.step)):
		a.step+=1
		tick_local(l,.0)
		l.g.note("Теперь "+NAMES[a.step].to_lower()+"." if n==2 else "Таня стучит слева. Ответь справа.",4.)
		return
	if k==TRACE and n==3 and not a.step:
		a.step=int(signf(d.x))
		tick_local(l,.0)
		l.g.note("Сними оттиск со второй ладони.",4.)
		return
	if n<4:
		s.witness.progress[k]=1 if not n else 2+int(d.x>0.) if n==1 else n+2
		install(l)
		l.g.note(hint(s),6.)
		l.g.save_game()
		return
	side=n%2
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	s.signal_event("landmark" if k==KEY else "room",REGION,l.kind if k==TRACE else "")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Лаит" if k==KEY else "Мира")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func palm(x:float,y:float,z:float,hand:float,color:Color):
		stone(Vector3(x,y,z),Vector3(.11,.13,.038),color,LIGHT,10,.0)
		for i in 4:
			var offset:=(i-1.5)*.054
			rod(Vector3(x+offset,y+.07,z),Vector3(x+offset*1.28,y+.27-.037*absf(i-1.),z),.022,color,LIGHT)
		rod(Vector3(x+hand*.08,y,z),Vector3(x+hand*.166,y+.105,z),.031,color,LIGHT)

	func tool(trace:bool,n:int)->Mesh:
		if not trace and n==5:
			box(.0,.0,.0,.59,.078,.09,BRASS,METAL)
			box(-.23,.089,.0,.08,.19,.1,BRONZE,METAL)
		elif trace and n in [3,5]:
			box(.0,.0,.0,.52,.58,.024,IVORY,CLOTH)
			palm(.0,-.08,.04,1.,BRONZE)
		else:palm(.0,.0,.0,-1.,FIRE if trace else SNOW)
		return finish()

	func build(trace:bool,n:int,side:int,record:bool)->Mesh:
		for d:float in S:
			box(.69*d,.89,-.14,.12,1.78,.14,BEAM,WOOD)
			box(.68*d,.065,-.14,.29,.13,.68,BRONZE,METAL)
			jewel(.69*d,1.84,-.14,.099,BRASS,METAL)
			box(.0,1.26+.49*d,-.14,1.5,.115,.14,OAK,WOOD)
		if not trace and side==1:
			for d:float in S:
				box(d*.68,1.26,-.44,.061,.83,.59,WATER_BLUE,GLASS)
				box(d*.68,1.26,-.73,.081,.92,.064,BRASS,METAL)
		else:box(.0,1.26,-.14,1.29,.87,.065,WATER_BLUE,GLASS)
		if trace and side==1:
			for i in 18:
				var t:=i*.61
				var p:=Vector3(.028*t*cos(t),1.25+.028*t*sin(t),-.046)
				jewel(p.x,p.y,p.z,.044,IVORY,LIGHT)
		elif trace and side==0:
			for i in 3:
				var x:=i*.35-.35
				rod(Vector3(x-.12,1.05,-.07),Vector3(x,1.48,-.07),.027,BRASS,LIGHT)
				rod(Vector3(x,1.48,-.07),Vector3(x+.12,1.05,-.07),.027,BRASS,LIGHT)
				if not i:box(x,1.24,-.07,.18,.04,.04,BRASS,LIGHT)
		elif trace:
			for d:float in S:palm(.35*d,1.18,-.049,d,FIRE if d>0 else SNOW)
			if n==5:jewel(.0,.95 if record else 1.53,-.06,.062,BRASS,LIGHT)
		elif side==0:palm(.0,1.17,-.035,1.,FIRE)
		elif side<0:
			for v:Vector2 in REVERSE:jewel(v.x*.43,1.26-v.y*.31,-.056,.067,BRASS,METAL)
		return finish()
