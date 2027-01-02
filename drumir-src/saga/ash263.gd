extends RefCounted

const ID:=263
const REGION:=0
const KEY:=1052
const TRACE:=1053
const SITES:=["ash263_tablet","ash263_bowl"]
const ROOMS:=["temple","inn"]
const AFTER:=[
	"В стружке блестит нож Араша. На доске проступили его слова. «Я убил Творца».",
	"Под воском открылась ладонь Сиреневого. Из жара слышно его признание. «Я убил Творца»."
]
const SIGNS:=[
	"В сите осталось кольцо с клеймом Араша. Трактирщик снова оставляет ему место за столом.",
	"У очага стоит сшитая золотом чаша. Хозяин налил в неё молоко для домашнего бога."
]

static func valid(k:int,n:int)->bool:return k in [KEY,TRACE] and n in range(6)
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func room(l)->int:
	if not l.active or l.region!=REGION or not l.sites.has("exit") or l.kind not in ROOMS:return -1
	return KEY+ROOMS.find(l.kind)

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if l.kind=="city":return ROOMS[int(s.tracing)]
	return SITES[int(s.tracing)] if room(l)==job(s) else "exit"

static func spiral(s)->bool:return result(s,1049)==1

static func hint(s)->String:
	if s.tracing:return [
		"В таверне проверь золу у очага.",
		"Слева просей золу. Справа обожги обломки чаши.",
		"Качни сито от левого края к правому и обратно дважды.",
		"Зажми оба черепка у углей в любом порядке. Обожги в середине.",
		"Сдуй пепел снизу, когда кольцо блеснёт в середине сита.",
		"Залей шов золотом по кругу. От верха обойди чашу по часовой."
	][stage(s,TRACE)]
	return [
		"В храме Ясного города осмотри восковую табличку.",
		"Слева возьми скребок. Справа наклони доску над жаровней.",
		"Сними две полосы воска. Веди скребок сверху вниз, потом обратно.",
		"Грей доску сверху до капли. Наклони вниз, пока воск не застыл.",
		"Завиток Тани справа. Поддень край и тяни к центру." if spiral(s) else "Имя Араш слева. Поддень край и тяни к центру.",
		"По кальке Тани подставь форму справа и дождись отлива." if spiral(s) else "Под именем Араш подставь форму слева и дождись отлива."
	][stage(s)]

static func install(l):
	var k:=room(l)
	if k<0:return
	var s=l.g.saga
	var key:String=SITES[int(k==TRACE)]
	var side:=result(s,k)
	var n:=stage(s,k)
	if side<0 and (not live(s) or k!=job(s)):
		if l.sites.has(key):
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	if not l.sites.has(key):
		var p:Vector2=s.witness.Vow253.place(l)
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
	a.node.mesh=Art.new().build(k==TRACE,n,side,spiral(s))
	if a.has("tool"):
		a.tool.queue_free()
		a.erase("tool")
	if side>=0:
		a.title=(["Кольцо","Чаша"] if k==TRACE else ["Нож","Признание"])[side]
		return
	a.title="Зола" if k==TRACE else "Воск"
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
		a.title=(["Сито","К краю","Обжиг"] if s.tracing else ["Скребок","К краю","Жаровня"])[1+edge]
		return
	var top:=d.distance_to(Vector2.UP*.56)<.28
	var bottom:=d.distance_to(Vector2.DOWN*.56)<.28
	var center:=d.length()<.27
	var mark:=1 if spiral(s) else -1
	var x:=clampf(d.x,-.56,.56)
	var y:=clampf(d.y,-.56,.56)
	a.ready=false
	if s.tracing:
		match n:
			2:
				if a.step<5 and edge==(-1 if a.step%2==0 else 1):a.step+=1
				a.tool.position=Vector3(x*.56,.88+.04*cos(12.*x),-.35)
				a.tool.rotation.z=-.38*x
				a.ready=a.step==5 and edge==-1
				a.title="Высыпать" if a.ready else "Влево" if a.step%2==0 or a.step==5 else "Вправо"
			3:
				if a.step==3 and center:a.age=minf(1.2,a.age+dt)
				a.tool.position=Vector3(x*.72,1.2-.24*a.age,-.36)
				a.tool.rotation.y=PI*a.age
				a.ready=center and a.age>=1.2
				a.title="Зажать" if edge and not (a.step & (1 if edge<0 else 2)) else "Вынуть" if a.ready else "Грей" if center and a.step==3 else "В центр" if a.step==3 else "Влево" if a.step==2 else "Вправо"
			4:
				a.age=fmod(a.age+dt,3.4)
				var offset:=.43*cos(a.age*TAU/3.4)
				a.tool.position=Vector3(offset,.99,-.37)
				a.ready=bottom and absf(offset)<.17
				a.title="Сдуть" if a.ready else "Жди" if bottom else "Вниз"
			5:
				var arc:=[Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP]
				if a.step<5 and d.distance_to(arc[a.step]*.56)<.28:a.step+=1
				a.tool.position=Vector3(x*.56,.96,-.3+y*.56)
				a.ready=a.step==5 and top
				a.title="Спаять" if a.ready else ["Вверх","Вправо","Вниз","Влево","Вверх","Вверх"][a.step]
	else:
		match n:
			2:
				if a.step==0 and top:a.step=1
				if a.step==1 and bottom:a.step=2
				a.tool.position=Vector3(-.23 if a.step<2 else .23,1.24-y*.59,-.31)
				a.ready=a.step==2 and top
				a.title="Счистить" if a.ready else "Вниз" if a.step==1 else "Вверх"
			3:
				a.age=clampf(a.age+dt*(1. if top else -.32),.0,1.6)
				a.tool.position=Vector3(.0,1.27,-.26)
				a.tool.rotation.x=-.86*y
				a.tool.scale.y=.55+.3*a.age
				a.ready=bottom and a.age>.75
				a.title="Слить" if a.ready else "Вниз" if a.age>1.3 else "Грей" if top else "Вверх"
			4:
				if edge:a.step=int(edge==mark)
				a.tool.position=Vector3(x*.8,1.03,-.23)
				a.tool.rotation.z=mark*.5
				a.ready=a.step==1 and center
				a.title="Поддеть" if a.ready else "В центр" if a.step else "Влево" if mark<0 else "Вправо"
			5:
				a.age=minf(1.25,a.age+dt) if edge==mark else .0
				a.tool.position=Vector3(x*.71,.88,-.23)
				a.tool.scale.y=.4+a.age
				a.ready=a.age>=1.25
				a.title="Отливка" if a.ready else "Жди" if edge==mark else "Влево" if mark<0 else "Вправо"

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
	if k==TRACE and n==3 and absf(d.x)>.31 and d.length()<.96:
		a.step|=1 if d.x<.0 else 2
		tick_local(l,.0)
		l.g.note("Придержи оба черепка в середине." if a.step==3 else "Зажми черепок с другой стороны.",4.)
		return
	if (n==1 and (absf(d.x)<=.31 or d.length()>=.96)) or (n>1 and not a.ready):
		l.g.note(hint(s),6.)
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
	s.signal_event("room",REGION,l.kind)
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Сиреневый" if k==KEY else "Трактирщик")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func hoop(r:float,y:float,c:Color):
		for i in 14:
			var a:=TAU*i/14.
			var b:=TAU*(i+1)/14.
			rod(Vector3(cos(a)*r,y,sin(a)*r),Vector3(cos(b)*r,y,sin(b)*r),.031,c,METAL,6)

	func tool(trace:bool,n:int)->Mesh:
		if trace:
			if n==2:
				hoop(.34,.0,BRASS)
				for j in range(-3,4):
					var span:=sqrt(.34*.34-j*j*.0081)
					box(.0,.0,.09*j,span*2,.028,.023,IRON,METAL)
					box(.09*j,.0,.0,.023,.028,span*2,IRON,METAL)
			elif n==3:
				for side:float in S:stone(Vector3(side*.17,.0,.0),Vector3(.14,.12,.29),ROSE,TILE,7)
			elif n==4:hoop(.125,.0,BRASS)
			else:jewel(.0,.0,.0,.093,FIRE,LIGHT)
		elif n==2 or n==4:
			box(.0,.0,.0,.43,.17,.053,IVORY,METAL)
			box(.0,.0,.16,.099,.099,.33,OAK,WOOD)
		elif n==3:box(.0,.0,.0,1.04,.74,.072,BRASS,TILE)
		else:band(.0,.0,.0,.156,.17,FIRE,LIGHT)
		return finish()

	func build(trace:bool,n:int,side:int,spiral_mark:bool)->Mesh:
		box(.0,.34,-.42,1.27,.68,.69,IRON,STONE)
		box(.0,.69,-.42,1.44,.13,.78,BEAM,WOOD)
		for d:float in S:
			box(d*.56,.36,-.087,.11,.68,.12,BRONZE,METAL)
			jewel(d*.56,.58,-.01,.048,BRASS,METAL)
		for j in range(-3,4):
			jewel(j*.13,.3,-.057,.08,FIRE if j%2 else ROSE,LIGHT)
		if trace:
			start(Vector3(0.,.79,-.42))
			band(.0,.0,.0,.34,.092,SOOT,STONE)
			if side==1 or side<0 and n==5:
				for i in 4:band(.0,.0,.05+i*.073,.18+.054*i,.075,WATER_BLUE,TILE)
				hoop(.34,.35,BRASS)
				if side==1:
					band(.0,.0,.349,.297,.026,SNOW,GLASS)
					rod(Vector3(.0,.05,.17),Vector3(.0,.35,.36),.034,BRASS,METAL)
			elif side==0:
				hoop(.31,.08,IRON)
				hoop(.14,.16,BRASS)
				jewel(.14,.18,.0,.077,FIRE,LIGHT)
			else:
				for i in 7:
					stone(Vector3(.21*cos(i),.083,.21*sin(i)),Vector3(.145,.068,.12),STONE_GREY,STONE,6)
		else:
			box(.0,1.24,-.51,1.21,.94,.15,OAK,WOOD)
			box(.0,1.24,-.42,1.11,.82,.061,BRASS if side<0 and n<4 else IVORY,TILE)
			for i in 4:
				box(.0,1.5-i*.14,-.37,.68-.08*(i%3),.038,.019,BEAM,WOOD)
			if side==0:
				rod(Vector3(-.55,.86,-.3),Vector3(.51,1.61,-.3),.073,IRON,METAL,6,.01)
				box(-.32,1.,-.31,.28,.057,.09,BRASS,METAL)
			elif side==1:
				stone(Vector3(.0,1.15,-.29),Vector3(.16,.17,.047),FIRE,LIGHT,8)
				for i in range(-2,3):
					box(i*.078,1.39,-.29,.061,.37-.066*absf(i),.05,FIRE,LIGHT)
			else:jewel(.47 if spiral_mark else -.47,.95,-.33,.089,SNOW,LIGHT)
		return finish()
