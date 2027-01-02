extends RefCounted

const ID:=254
const REGION:=34
const KEY:=1016
const TRACE:=1017
const SITES:=["wall254_lift","wall254_call"]
const TURN:=[Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]
const AFTER:=[
	"Пленный спустился на противовесе. Слуга остановил часы, и теперь оба держат канат под стеной. Хронос указывает на шаткие камни.",
	"Часы на боковой ветке. Слуга запер стрелку, пленный разобрал клетку на распорки. Хронос указывает на шаткие камни."
]
const SIGNS:=[
	"С правой башни ответила новая смена. Слева караульный впервые за ночь может отойти от рупора.",
	"В левом рупоре застрял медный язычок. Чужак повторял голос часового, но не знал, что на второй оклик молчат."
]

static func valid(k:int,n:int)->bool:return k in [KEY,TRACE] and n>=0 and n<=5
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func victory(s):
	if live(s) and not s.tracing and not stage(s) and s.g.siege.won and s.g.siege.region==REGION and s.g.siege.defending:
		s.witness.progress[KEY]=1

static func room(l)->int:
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return -1
	if l.kind=="castle":return TRACE
	if l.kind=="city":return KEY
	return -1

static func hint(s)->String:
	if s.tracing:return [
		"В замке найди рупоры Стоединого. С двух башен отозвался один и тот же голос.",
		"Слева проверь, где нужна смена. Справа задай караулу двойной оклик.",
		"Послушай у обоих рупоров по очереди. Встань в центре и позови смену.",
		"Дай двойной оклик. Коснись левого рупора при вспышке, потом так же правого.",
		"Слева слышны шаги, справа пусто. Подведи смену снизу к безлюдной башне и отправь наверх.",
		"На второй оклик часовой молчит. Смотри, какой рупор вспыхнет дважды. Перекрой его."
	][stage(s,TRACE)]
	return [
		"Начни оборону у Стоединого. Удержи ворота и знамя.",
		"У подъёмника пленный рвётся к слуге. Слева раздели их противовесом. Справа отведи часы на боковой путь.",
		"Внизу на грузе уравновесь клетку с пленным. Когда цепь натянется, сними тормоз.",
		"Обойди ворот по солнцу, начиная сверху. В конце оборота переведи стрелку.",
		"В центре поймай клетку на уровне мостков, пока пленный не проскочил мимо.",
		"Встань справа на тормоз рельса. Пока часы стоят, вытащи заводной ключ."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if l.kind=="city":
		if s.tracing:return "castle"
		return SITES[0] if stage(s) else "companion"
	return SITES[1] if s.tracing and room(l)==TRACE else "exit"

static func place(l,k:int)->Vector2:
	if k==TRACE:
		for i in 240:
			var pos:Vector2=l.data.start+Vector2.from_angle(TAU*i/24.)*(2.25+floori(i/24.)*.6)
			if not l.valid(pos,1.01) or l.nav.plan(l.data.start,pos).is_empty():continue
			var free_spot:=true
			for tag in l.sites:
				if tag not in SITES and pos.distance_to(l.sites[tag].pos)<1.91:free_spot=false
			if free_spot:return pos
		return l.g.saga.witness.spot(l)

	if not l.sites.has("castle"):return Vector2.INF
	for r:float in [3.,4.5,6.,7.5,9.,10.5,12.,15.]:
		for j in 24:
			var p:Vector2=l.sites.castle.pos+Vector2.from_angle(TAU*j/24.)*r
			if not l.valid(p,1.32):continue
			var clear:=true
			for tag in l.sites:
				if tag.begins_with("citizen") or tag.begins_with("guard") or tag.begins_with("neighbor_") or tag=="merchant1":continue
				if l.sites[tag].pos.distance_to(p)<2.88:
					clear=false
					break
			if clear and not l.nav.plan(l.data.start,p).is_empty():return p
	return Vector2.INF

static func install(l):
	var k:=room(l)
	if k<0:return
	var s=l.g.saga
	var key:String=SITES[int(k==TRACE)]
	var side:=result(s,k)
	if side<0 and (not live(s) or k!=job(s) or (k==KEY and not stage(s))):
		if l.sites.has(key):
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	if not l.sites.has(key):
		var p:=place(l,k)
		if not p.is_finite():return
		var node:=MeshInstance3D.new()
		node.name=key
		node.position=Vector3(p.x,0.,p.y)
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
	var a:Dictionary=l.sites[key]
	var n:=stage(s,k)
	var stamp:=n+10*(1+side)
	if a.state==stamp:return
	a.state=stamp
	a.age=0.
	a.ready=false
	a.step=0
	for child in a.node.get_children():child.queue_free()
	for tag in ["tool","prisoner","shift"]:a.erase(tag)
	a.node.mesh=Art.new().build(k==TRACE,n,side)
	if k==KEY:
		a.prisoner=l.g.castbook.spawn(a.node,"Пленный",Vector2(-.76,-.45))
		a.prisoner.scale*=.7
		l.g.castbook.spawn(a.node,"Слуга",Vector2(.89,-.68)).scale*=.72
		if side<0 and n in [1,2]:a.prisoner.position.y=1.1
	elif side==0 or n==4:
		a.shift=l.g.castbook.spawn(a.node,"Дозорный",Vector2(.86,-.38) if side==0 else Vector2(.0,.66))
		a.shift.scale*=.72
	if side>=0:
		a.title=(["Смена","Язычок"] if k==TRACE else ["Канат","Распорки"])[side]
		return
	a.title="Перекличка" if k==TRACE else "Подъёмник"
	if n>=2:
		a.tool=s.witness.Evac238.part(a.node,Art.new().tool(k==TRACE,n))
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
	if n==1:
		var edge:=int(signf(d.x)) if absf(d.x)>.31 and d.length()<1. else 0
		a.title=(["Смена","К краю","Оклик"] if s.tracing else ["Груз","К краю","Рельс"])[1+edge]
	if n<2:return
	if n==3 and not s.tracing:
		if d.length()>1.05:a.step=0
		if a.step<5 and d.distance_to(TURN[a.step%4]*.56)<.3:a.step+=1
		a.ready=a.step==5 and d.distance_to(Vector2.UP*.56)<.31
		a.tool.position.y=.82
		a.tool.rotation.y=-PI*.5*maxi(0,a.step-1)
		a.title="Перевести" if a.ready else ["Вверх","Вправо","Вниз","Влево"][a.step%4]
	elif s.tracing:listen(a,n,d,dt)
	else:lower(a,n,d,dt)

static func listen(a:Dictionary,n:int,d:Vector2,dt:float):
	if n==2:
		var ear:=1 if d.distance_to(Vector2.LEFT*.56)<.3 else 2 if d.distance_to(Vector2.RIGHT*.56)<.3 else 0
		a.age=a.age+dt if ear else .0
		if a.age>=.95:a.step|=ear
		a.tool.visible=ear>0
		a.tool.position=Vector3(.58 if ear==2 else -.58,.85+.12*sin(a.age*9.),-.16)
		a.ready=a.step==3 and d.length()<.3
		a.title="Позвать" if a.ready else ["К рупорам","Вправо","Влево","В центр"][a.step]
		if ear:a.title=(("Шаги" if ear==1 else "Тишина") if a.step&ear else "Слушай")
	elif n==3:
		a.age+=dt
		a.tool.visible=fmod(a.age,1.75)>.94
		var x:=.58 if a.step else -.58
		a.tool.position=Vector3(x,.93,-.18)
		a.ready=a.tool.visible and d.distance_to(Vector2.RIGHT*x)<.31
		a.title="Окликнуть" if a.ready else "Справа" if a.step else "Слева"
	elif n==4:
		if d.length()>1.05:a.step=0
		if d.distance_to(Vector2.DOWN*.56)<.3:a.step=1
		a.shift.position=Vector3(d.x,.0,d.y+.17) if a.step else Vector3(.0,.0,.66)
		a.tool.position=a.shift.position+Vector3.UP*.85
		a.ready=a.step and d.distance_to(Vector2.RIGHT*.56)<.29
		a.title="На башню" if a.ready else "К пустой" if a.step else "Вниз"
	else:
		a.age+=dt
		var beat:=fmod(a.age,3.6)
		a.tool.visible=beat<.56 or (beat>=.95 and beat<1.51) or (beat>=1.9 and beat<2.46)
		a.tool.position=Vector3(.58 if beat<.95 else -.58,.93,-.18)
		a.ready=a.age>=2.46 and d.distance_to(Vector2.LEFT*.56)<.3
		a.title="Слушай" if a.age<2.46 else "Перекрыть" if a.ready else "Где два?"

static func lower(a:Dictionary,n:int,d:Vector2,dt:float):
	if n==4:
		a.age+=dt
		a.tool.position=Vector3(-.76,.62+.56*cos(a.age*2.2),-.45)
		a.prisoner.position=a.tool.position
		a.ready=d.length()<.3 and a.tool.position.y<.28
		a.title="Поймать" if a.ready else "В центр" if d.length()>=.3 else "Жди клетку"
		return
	var on_plate:=d.distance_to((Vector2.DOWN if n==2 else Vector2.RIGHT)*.56)<.3
	a.age=clampf(a.age+dt*(1. if on_plate else -2.),.0,1.2)
	a.ready=on_plate and a.age>=1.2
	if n==2:
		a.tool.position=Vector3(.0,.42-a.age*.28,.56)
		a.prisoner.position.y=1.1-a.age*.35
		a.title="Снять тормоз" if a.ready else "Тяни" if on_plate else "На груз"
	else:
		a.tool.position=Vector3(.59-.62*cos(a.age*1.3),.46,-.36)
		a.title="Вынуть ключ" if a.ready else "Тормози" if on_plate else "Вправо"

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
	if (n==1 and (absf(d.x)<=.31 or d.length()>=1.)) or (n>=2 and not a.ready):
		l.g.note(hint(s),6.)
		return
	if k==TRACE and n==3 and not a.step:
		a.step=1
		a.age=.0
		tick_local(l,.0)
		l.g.note("Теперь справа. Дай второй оклик при вспышке.",4.)
		return
	if n<=3:
		s.witness.progress[k]=1 if not n else 2+int(d.x>0.) if n==1 else n+2
		install(l)
		l.g.note(hint(s),6.)
		l.g.save_game()
		return
	side=n%2
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	s.signal_event("siege" if k==KEY else "meet",REGION,"defend" if k==KEY else s.speaker())
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Стоединый")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func tool(trace:bool,n:int)->Mesh:
		if n==3 and not trace:
			rod(U*.0,-Z*.57,.059,BRASS,METAL)
			jewel(.0,.0,-.57,.092,FIRE,LIGHT)
		elif trace:
			ring(.0,.0,.0,.18,.05,.18,BRASS,LIGHT,12)
			jewel(.0,.0,.0,.098,FIRE,LIGHT)
		elif n==2:box(.0,.0,.0,.53,.19,.34,IRON,METAL)
		elif n==4:
			box(.0,.0,.0,.59,.083,.57,OAK,WOOD)
			for d:float in S:box(d*.29,.54,.0,.042,1.1,.06,IRON,METAL)
		else:clock(.0,.0)
		return finish()

	func clock(x:float,h:float):
		var centre:=X*x+U*h
		for i in 12:
			var a:=TAU*i/12.
			var b:=TAU*(i+1)/12.
			rod(centre+(X*sin(a)+U*cos(a))*.26,centre+(X*sin(b)+U*cos(b))*.26,.038,BRASS,METAL)
		rod(X*x+U*h,X*x+U*(h+.24),.034,FIRE,LIGHT)
		rod(X*x+U*h,X*(x+.15)+U*h,.032,IVORY,STONE)

	func build(trace:bool,n:int,side:int)->Mesh:
		if trace:
			for d:float in S:
				var p:=X*.58*d-Z*.46
				rod(p,p+U*.59,.08,IRON,METAL)
				rod(p+U*.59,p+U*.8+Z*.22,.071,BRASS,METAL,10,.19)
				if side==1 and d<0:box(p.x,.8,-.21,.11,.3,.08,ROSE,METAL)
		else:
			for d:float in S:
				box(-.76+d*.33,.91,-.62,.084,1.82,.1,IRON,METAL)
				box(.26,.07,-.36+d*.15,1.12,.09,.054,IRON,METAL)
				if side==1:rod(X*.23-Z*.42,X*(.23+d*.54)+U*1.04-Z*.42,.064,OAK,WOOD)
			box(-.76,1.8,-.62,.8,.11,.18,OAK,WOOD)
			if n!=5:clock(.57 if side==1 else .09,.47)
			if side==0:rod(X*(-.76)+U*.5-Z*.49,X*.87+U*.54-Z*.49,.034,IVORY,CLOTH)
		if n==3 and not trace:band(.0,.0,.0,.145,.82,BRONZE,METAL)
		return finish()
