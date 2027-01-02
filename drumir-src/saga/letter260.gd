extends RefCounted

const ID:=260
const REGION:=0
const KEY:=1040
const TRACE:=1041
const OATH:=1042
const SITES:=["letter260_window","letter260_ink","letter260_watch"]
const ROOMS:=["inn","castle"]
const AFTER:=[
	"На подоконнике сохнет ответ. Мира узнаёт твою букву и раскрывает створки. Таня изнутри тянется к задвижке.",
	"Два отверстия в бумаге сложились в окно. Мира различает Таню и держит лист на свету, пока та ищет задвижку."
]
const SIGNS:=[
	"На стекле проступило «Сестре». Мира произносит слово вслух, и девушка за стеклом оборачивается.",
	"На промокашке сохранился адрес отправителя. От последней строки тянется нить к окну Тани."
]
const WATCH:=[
	"За длинным столом осталось место для Тани. Мира нашла письмо под её тарелкой и услышала стук из окна.",
	"В караульной книге появилась ещё одна подпись. Часовые вернули письмо Мире. Из-за стекла Таня просит слова."
]
const SIGN:=[Vector2(-.51,.37),Vector2(-.42,-.43),Vector2.ZERO,Vector2(.42,-.43),Vector2(.51,.37)]
const FOLD:=[Vector2.LEFT,Vector2.RIGHT,Vector2.DOWN]
const PLATES:=[Vector2(-.49,-.36),Vector2(.49,-.36),Vector2(.0,.51)]

static func valid(k:int,n:int)->bool:return n>=0 and (n<=4 if k==OATH else k in [KEY,TRACE] and n<=5)
static func stage(s,k:int=KEY)->int:
	var n:int=s.witness.progress.get(k,0)
	if k==OATH and n and int(n>2)!=s.promise(ID):return 0
	return n
static func result(s,k:int=KEY)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else OATH if s.oath else KEY
static func applies(s)->bool:return s.current()==ID and not s.scout and (job(s)!=OATH or s.promise(ID)>=0)
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0
static func room(l)->int:
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return -1
	if l.kind=="city":return TRACE
	if l.kind=="house":return KEY
	if l.kind in ROOMS:return OATH
	return -1

static func destination(s)->String:
	if s.tracing:return "Площадь · Чужие чернила"
	if not s.oath:return "Дом · Письмо Миры"
	return "Замок · Перекличка" if s.promise(ID) else "Таверна · Длинный стол"

static func hint(s)->String:
	var k:=job(s)
	if k==TRACE:return [
		"На площади попроси духа Эрлоста показать оборот письма.",
		"Слева прояви обращение дыханием. Справа сними адрес на бумагу.",
		"Внизу у стекла дыши ровно. Дождись, пока запотеет весь лист.",
		"Прокати валик сверху вниз и обратно до края листа.",
		"Сотри иней слева направо и открой первое слово.",
		"Подними край бумаги слева и переверни его через верх вправо."
	][stage(s,k)]
	if k==OATH:
		if not stage(s,k):return "Ищи список часовых в замке." if s.promise(ID) else "Найди в таверне стол с пустыми тарелками."
		return [
			"Приподними три тарелки в любом порядке. Под одной письмо.",
			"В центре за столом открой письмо в момент удара часов.",
			"Встань слева и ответь часовому, когда его жезл поднимется.",
			"Отзовись справа на втором взмахе, затем распишись в центре."
		][stage(s,k)-1]
	return [
		"В доме Миры найди письмо на подоконнике.",
		"Слева подпиши ответ Мире, справа направь свет через проколы.",
		"Выведи М от левого нижнего угла. Веди перо по золотым меткам.",
		"Сверху поймай два луча, когда они сойдутся у медяка.",
		"Загни края к середине по очереди слева, справа и снизу.",
		"Прижми лист справа у рамы. Удержи луч, пока не покажется Таня."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	var k:=job(s)
	if k==OATH and l.kind!=ROOMS[s.promise(ID)]:return ROOMS[s.promise(ID)] if l.kind=="city" else "exit"
	if room(l)!=k:return "house" if l.kind=="city" else "exit"
	if k==TRACE and not stage(s,k):return "companion"
	return SITES[k-KEY]

static func install(l):
	var k:=room(l)
	if k<0:return
	var s=l.g.saga
	var key:String=SITES[k-KEY]
	var side:=result(s,k)
	if (side<0 and (not live(s) or k!=job(s))) or (k==OATH and ROOMS.find(l.kind)!=(side if side>=0 else s.promise(ID))):
		if l.sites.has(key):
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	if not l.sites.has(key):
		var p:Vector2=s.witness.Ribbon190.place(l,4) if k==TRACE else s.witness.Vow253.place(l)
		if not p.is_finite():return
		var node:=MeshInstance3D.new()
		node.name=key
		node.position=Vector3(p.x,0.,p.y)
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		l.sites[key]={"key":key,"node":node,"pos":p,"state":-1}
	var a:Dictionary=l.sites[key]
	var n:=stage(s,k)
	var stamp:=n+10*(side+1)
	if a.state==stamp:return
	a.state=stamp
	a.step=0
	a.age=.0
	a.ready=false
	var castle:bool=k==OATH and l.kind=="castle"
	a.node.mesh=Art.new().build(k,n,side,castle)
	for child in a.node.get_children():child.queue_free()
	a.erase("tool")
	a.marks=[]
	if side>=0:
		a.title=[["Подпись","Окно"],["Сестре","Адрес"],["Письмо","Список"]][k-KEY][side]
		return
	a.title="Чернила" if k==TRACE else "Письмо" if k==KEY else "Часовые" if castle else "Стол"
	var parts=s.witness.Evac238
	a.tool=parts.part(a.node,Art.new().tool(k,n,castle))
	a.tool.position.y=.87
	if k==KEY and n==2 or k==OATH and n==1:
		var mark:=Art.new().marker(k==KEY)
		for offset:Vector2 in (SIGN if k==KEY else PLATES):
			var gem=parts.part(a.node,mark)
			gem.position=Vector3(offset.x,.8,offset.y)
			a.marks.append(gem)
	tick_local(l,0.)

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var k:=job(s)
	var key:String=SITES[k-KEY]
	if not l.sites.has(key):return
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	var n:=stage(s,k)
	if not n:return
	if d.length()>1.16:a.step=0
	if k==OATH:
		watch(a,d,n,dt)
	elif n==1:
		var edge:=int(signf(d.x)) if absf(d.x)>.31 and d.length()<1. else 0
		a.title=(["Дышать","К краю","Валик"] if k==TRACE else ["Перо","К краю","Свет"])[edge+1]
	elif k==TRACE:ink(a,d,n,dt)
	else:window(a,d,n,dt)

static func watch(a:Dictionary,d:Vector2,n:int,dt:float):
	a.age+=dt
	if n==1:
		for i in 3:
			if d.distance_to(PLATES[i])<.28:a.step|=1<<i
			a.marks[i].position.y=1.06 if a.step&(1<<i) else .8
		a.ready=a.step==7
		a.title="Забрать" if a.ready else "К тарелкам"
	elif n==2:
		a.tool.rotation.z=cos(PI*a.age)*.93
		a.ready=d.length()<.29 and a.tool.rotation.z<-.72
		a.title="Открыть" if a.ready else "Жди боя" if d.length()<.29 else "В центр"
	else:
		var lift:=sin(a.age*PI)
		a.tool.position.y=1.15+lift*.32
		if n==3:
			a.ready=d.distance_to(Vector2.LEFT*.56)<.28 and lift>.73
			a.title="Ответить" if a.ready else "Влево"
		else:
			if d.distance_to(Vector2.RIGHT*.56)<.28 and lift>.73:a.step=1
			a.ready=a.step and d.length()<.29
			a.title="Подписать" if a.ready else "В центр" if a.step else "Жди справа"

static func ink(a:Dictionary,d:Vector2,n:int,dt:float):
	if n==2:
		var near:=d.distance_to(Vector2.DOWN*.56)<.28
		a.age=clampf(a.age+dt*(1. if near else -1.5),.0,1.35)
		a.tool.scale.x=.12+a.age*.65
		a.ready=near and a.age>=1.35
		a.title="Прочесть" if a.ready else "Дыши" if near else "Вниз"
	else:
		var path:Array=[Vector2.UP,Vector2.DOWN,Vector2.UP] if n==3 else [Vector2.LEFT,Vector2.RIGHT] if n==4 else [Vector2.LEFT,Vector2.UP,Vector2.RIGHT]
		if a.step<path.size() and d.distance_to(path[a.step]*.56)<.28:a.step+=1
		a.tool.position=Vector3(.0,.83,clampf(d.y,-.56,.56)) if n==3 else Vector3(clampf(d.x,-.56,.56),.83,.0)
		if n==5:a.tool.rotation.z=-PI*.5*(clampf(d.x/.56,-1.,1.)+1.)
		a.ready=a.step==path.size() and d.distance_to(path.back()*.56)<.28
		a.title="Снять" if a.ready else ("Вверх" if a.step!=1 else "Вниз") if n==3 else "Влево" if not a.step else "Вверх" if n==5 and a.step==1 else "Вправо"

static func window(a:Dictionary,d:Vector2,n:int,dt:float):
	if n==2:
		if a.step<SIGN.size() and d.distance_to(SIGN[a.step])<.27:a.step+=1
		for i in SIGN.size():a.marks[i].visible=i>=a.step
		a.tool.position=Vector3(clampf(d.x,-.55,.55),.86,clampf(d.y,-.5,.5))
		a.ready=a.step==SIGN.size() and d.distance_to(SIGN.back())<.28
		a.title=["Вниз влево","Вверх влево","В центр","Вверх вправо","Вниз вправо","Подписать"][a.step]
	elif n==3:
		a.age+=dt
		a.tool.position=Vector3(.54*cos(PI*a.age),1.21,-.53)
		a.ready=d.distance_to(Vector2.UP*.56)<.28 and absf(a.tool.position.x)<.22
		a.title="Совместить" if a.ready else "Луч сверху"
	elif n==4:
		if a.step<6 and d.distance_to(Vector2.ZERO if a.step%2 else FOLD[a.step>>1]*.56)<.26:a.step+=1
		a.ready=a.step==6 and d.length()<.29
		a.tool.scale.x=1.-minf(4,a.step)*.145
		a.tool.scale.z=.52 if a.step==6 else 1.
		a.title=["Слева","В центр","Справа","В центр","Снизу","В центр","Отдать"][a.step]
	else:
		var near:=d.distance_to(Vector2.RIGHT*.56)<.28
		a.age=clampf(a.age+dt*(1. if near else -2.),.0,1.3)
		a.tool.position=Vector3(.0,1.21,-.53)
		a.tool.scale=Vector3.ONE*(.25+a.age*.7)
		a.ready=near and a.age>=1.3
		a.title="Позвать" if a.ready else "Держи" if near else "Вправо"

static func advance(l,k:int,n:int):
	var s=l.g.saga
	s.witness.progress[k]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func begin(l)->bool:
	var s=l.g.saga
	if room(l)!=TRACE or not live(s) or not s.tracing or not l.near("companion") or l.visitor!=s.speaker() or l.danger() or l.g.hp<=0.:return false
	if not stage(s,TRACE):advance(l,TRACE,1)
	else:l.g.note(hint(s),6.)
	return true

static func use(l,key:String):
	var k:=room(l)
	if k<0 or SITES[k-KEY]!=key or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var line:Array=[AFTER,SIGNS,WATCH][k-KEY]
	var side:=result(s,k)
	if side>=0:
		l.g.note(line[side],6.)
		return
	if not live(s) or k!=job(s):return
	var a:Dictionary=l.sites[key]
	var n:=stage(s,k)
	var d:Vector2=l._pos()-a.pos
	if k==OATH:
		side=s.promise(ID)
		if not n:
			advance(l,k,1+2*side)
			return
		if not a.ready:
			l.g.note(hint(s),6.)
			return
		if n%2:
			advance(l,k,n+1)
			return
	else:
		if (not n and k==TRACE) or (n==1 and (absf(d.x)<=.31 or d.length()>=1.)) or (n>=2 and not a.ready):
			l.g.note(hint(s),6.)
			return
		if n<=3:
			advance(l,k,1 if not n else 2+int(d.x>0.) if n==1 else n+2)
			return
		side=n%2
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	s.signal_event("meet" if k==TRACE else "room",REGION,s.speaker() if k==TRACE else l.kind)
	install(l)
	l.g.note(line[side],6.)
	l.g.trail.speech.say(l.g.trail,line[side],s.speaker() if k==TRACE else "Мира")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func marker(pen:bool)->Mesh:
		if pen:jewel(.0,.0,.0,.07,FIRE,LIGHT)
		else:band(.0,.0,.0,.22,.073,IVORY,STONE,16)
		return finish()

	func tool(k:int,n:int,castle:bool)->Mesh:
		if k==OATH:
			if castle:
				rod(-X*.34,X*.34,.047,BRASS,METAL)
				jewel(.34,.0,.0,.13,ROSE,CLOTH)
			elif n==2:
				rod(Vector3.ZERO,U*.61,.025,BRASS,METAL)
				jewel(.0,.6,.0,.109,FIRE,LIGHT)
			else:box(.0,-.076,-.35,.32,.018,.2,IVORY,CLOTH)
		elif k==TRACE:
			if n==3:rod(-X*.45,X*.45,.067,OAK,WOOD)
			else:box(.0,.0,.0,.86 if n==2 else .22,.024,.53,SNOW if n==2 else WATER_BLUE,GLASS)
		elif n==2:
			rod(Vector3.ZERO,U*.58+X*.2,.026,BRASS,METAL)
			jewel(.2,.6,.0,.085,PINE,CLOTH)
		elif n in [3,5]:jewel(.0,.0,.0,.14,FIRE,LIGHT)
		else:box(.0,.0,.0,.93,.028,.55,IVORY,CLOTH)
		return finish()

	func build(k:int,n:int,side:int,castle:bool)->Mesh:
		box(.0,.7,.0,1.55,.13,1.31,OAK,WOOD)
		for sign_x:float in S:
			for sign_z:float in S:box(.61*sign_x,.36,.5*sign_z,.11,.72,.11,BEAM,WOOD)
		if k==KEY:
			box(.0,1.32,-.61,1.24,1.05,.061,WATER_BLUE if side>=0 else DARK,GLASS)
			for edge:float in S:
				box(.64*edge,1.32,-.6,.11,1.24,.12,BRASS,METAL)
				box(.0,1.32+.56*edge,-.6,1.34,.11,.12,BEAM,WOOD)
			jewel(.0,1.21,-.55,.08,BRASS,METAL)
			if side==1:
				rod(-X*.42+U*1.59-Z*.5,U*1.21-Z*.5,.034,IVORY,LIGHT)
				rod(X*.42+U*1.59-Z*.5,U*1.21-Z*.5,.034,IVORY,LIGHT)
		elif k==TRACE:
			band(-.56,-.4,.77,.145,.21,BRONZE,METAL)
			band(-.56,-.4,.98,.124,.01,SOOT,STONE)
			box(.0,.78,.0,.82,.023,.59,WATER_BLUE if side==0 else IVORY,CLOTH)
		elif castle:
			box(.0,.806,.0,1.01,.08,.72,ROSE,CLOTH)
			box(.0,.85,.0,.94,.02,.66,IVORY,CLOTH)
		else:
			band(-.52,-.51,.77,.18,.37,BRASS,METAL)
			if side==0:band(.42,.15,.77,.25,.06,IVORY,STONE)
		if side>=0:
			var h:=.875 if castle else .809
			box(.0,h,.0,.57,.023,.42,IVORY,CLOTH)
			for i in 3:box(.0,h+.016,(i-1)*.074,.3+i*.04,.01,.02,SOOT,STONE)
			band(.17,.12,h+.016,.073,.024,ROSE if not side else BRASS,CLOTH)
		return finish()
