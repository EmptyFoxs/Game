extends RefCounted

const ID:=248
const REGION:=35
const KEY:=992
const TRACE:=993
const SITES:=["hunters248_watch","hunters248_wheel"]
const AFTER:=[
	"В зеркале застыли два чёрных силуэта. Гамми выбрался из колючек и сам забрался на плечо Ратураса.",
	"От охотников остались два когтя внутри световой петли. Ратурас разжал ветви и выпустил Гамми."
]
const SIGNS:=[
	"В жёлобе струится чистая вода. На мокром камне видны два отпечатка лап Гамми без единой капли сока.",
	"Пахучая тряпица качается на крюке. Царапины на камне уходят по ложному следу в боковой ход."
]

static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=4) or (k==TRACE and n<=5))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func room(l)->int:
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return -1
	if l.kind=="city":return KEY
	if l.kind=="dungeon" and not l.level and not l.annex and not l.vault and l.sites.has("secret"):return TRACE
	return -1

static func hint(s)->String:
	if s.tracing:
		var l=s.g.locals
		if room(l)!=TRACE or not l.done("secret"):return "Подними решётку Застывшего караула на первом ярусе."
		return [
			"Посмотри, что застряло между зубьями шестерни Ратураса у тайника.",
			"Слева возьми лейку для лап Гамми. Справа возьми тряпицу для приманки.",
			"Стой у левого отпечатка, пока вода не смоет сок. Перекрой струю.",
			"Подставь тряпицу в центре. Сними каплю, когда золотой зубец окажется внизу.",
			"Теперь смой сок с правой лапы и перекрой воду.",
			"Потяни крюк за кольцо сверху, отведи его влево и привяжи приманку."
		][stage(s,TRACE)]
	return [
		"У городских ворот Ратурас держит ветви над Гамми. Узнай, как отогнать тени.",
		"Возьми слева зеркало, чтобы ловить тени по одной, или справа петлю для обеих.",
		"Встань справа. Направь блик на тень, когда она бросится на Ратураса.",
		"Вымани обе тени в нижний круг. Когда они внутри, отскочи вверх и затяни петлю.",
		"Перенеси зеркало влево. Поймай вторую тень во время броска."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if room(l)!=job(s):return "dungeon" if l.kind=="city" else "exit"
	if s.tracing and not l.done("secret"):return "secret"
	return SITES[int(s.tracing)]

static func place(l,k:int)->Vector2:
	if k==TRACE:
		for anchor in ["secret","relic","chest","exit","down","draft","chest2"]:
			if not l.sites.has(anchor):continue
			var picks:Array=l.g.saga.witness.Lock148.around(l,[l.sites[anchor].pos],SITES)
			if not picks.is_empty():return picks[0]
		return Vector2.INF
	# Keep the discarded harness in place. Search from the same city gate
	# after all earlier props have claimed their stations.
	return l.g.saga.witness.Gear247.gate(l)

static func install(l):
	var k:=room(l)
	if k<0:return
	var s=l.g.saga
	var key:String=SITES[int(k==TRACE)]
	var side:=result(s,k)
	if side<0 and (not live(s) or k!=job(s)):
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
		node.material_override=l.hollows._material if k==TRACE else l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		l.sites[key]={"node":node,"key":key,"pos":p,"state":-1,"shades":[]}
	var a:Dictionary=l.sites[key]
	var n:=stage(s,k)
	var stamp:=n+10*(1+side)
	if a.state==stamp:return
	a.state=stamp
	a.age=0.
	a.ready=false
	a.hooked=false
	a.node.mesh=Art.new().build(k==TRACE,n,side)
	for child in a.node.get_children():child.queue_free()
	a.shades.clear()
	for tag in ["tool","god","bear"]:a.erase(tag)
	var evac=s.witness.Evac238
	if k==TRACE:
		a.title="Шестерня" if side<0 else ["Чистые лапы","Приманка"][side]
		a.wheel=evac.part(a.node,Art.new().gear(n==3))
		a.wheel.position=Vector3(0.,1.11,-.43)
		if n>=2:
			a.tool=evac.part(a.node,Art.new().tool(true,n))
			a.tool.position=Vector3(.0,.5,.0)
	else:
		a.title="Ратурас" if side<0 else ["Отражения","Когти"][side]
		if side>=0:return
		a.god=l.g.castbook.spawn(a.node,"Ратурас",Vector2(-.57,-.92))
		a.bear=evac.part(a.node,s.witness.Gear247.Art.new().bear(result(s,988)))
		a.bear.position=Vector3(.55,0.,-.91)
		var shade:=Art.new().shadow()
		for i in (1 if n==4 else 2):
			var hunter=evac.part(a.node,shade)
			hunter.position=Vector3((2*i-1)*1.18,0.,.61)
			a.shades.append(hunter)
		if n>=2:a.tool=evac.part(a.node,Art.new().tool(false,n))
	tick_local(l,0.)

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
		a.title=(["Лейка","К краю","Тряпица"] if s.tracing else ["Зеркало","К краю","Петля"])[1+edge]
	elif n>=2:
		if s.tracing:wheel(a,n,d,dt)
		elif n==3:snare(a,d,dt)
		else:reflect(a,n,d,dt)

static func reflect(a:Dictionary,n:int,d:Vector2,dt:float):
	var hand:=1. if n==2 else -1.
	var hunter=a.shades[int(n==2)]
	a.age=fmod(a.age+dt,3.)
	var leap:=.5-.5*cos(a.age*TAU/3.)
	hunter.position=Vector3(hand*(1.18-.56*leap),.29*leap,.61-.68*leap)
	a.tool.position=Vector3(clampf(d.x,-.62,.62),.88,-.21)
	a.tool.rotation.y=-.7*a.tool.position.x
	var facing:=d.distance_to(Vector2(hand*.61,0.))<.35
	a.ready=facing and leap>.78
	a.title="Отразить!" if a.ready else "Жди броска" if facing else "Вправо" if hand>0 else "Влево"

static func snare(a:Dictionary,d:Vector2,dt:float):
	var bait:=d.distance_to(Vector2.DOWN*.6)<.34
	var trapped:=0
	for i in 2:
		var hunter=a.shades[i]
		var hand:=2*i-1
		var target:=Vector3(hand*.21,0.,.59) if bait or a.age>0. else Vector3(hand*1.18,0.,.61)
		hunter.position=hunter.position.move_toward(target,dt*(.57 if i else .91))
		if absf(hunter.position.x)<.28:trapped+=1
	if bait and trapped==2:a.age=1.9
	else:a.age=maxf(.0,a.age-dt)
	a.tool.position=Vector3(.0,.07+(.45 if a.age>0. else .0),.59)
	a.ready=a.age>0. and d.distance_to(Vector2.UP*.6)<.34
	a.title="Затянуть!" if a.ready else "Отскочи вверх" if a.age>0. else "В круг %d/2"%trapped

static func wheel(a:Dictionary,n:int,d:Vector2,dt:float):
	if n in [2,4]:
		var x:=-.55 if n==2 else .55
		var over:=d.distance_to(Vector2(x,.0))<.32
		a.age=clampf(a.age+dt*(1. if over else -2.),.0,1.35)
		a.tool.position.x=clampf(d.x,-.55,.55)
		a.tool.scale.y=.12+.88*a.age/1.35
		a.ready=a.age>=1.35
		a.title="Перекрыть" if a.ready else "Мой %d%%"%int(a.age*74.) if over else "Влево" if n==2 else "Вправо"
	elif n==3:
		a.age+=dt
		a.wheel.rotation.z=a.age*1.7
		a.tool.position.x=clampf(d.x,-.53,.53)
		a.ready=d.length()<.33 and cos(a.wheel.rotation.z)<-.76
		a.title="Снять каплю" if a.ready else "В центр" if d.length()>=.33 else "Жди зубец"
	else:
		if d.length()>1.1:a.hooked=false
		if d.distance_to(Vector2.UP*.56)<.32:a.hooked=true
		a.tool.position=Vector3(clampf(d.x,-.58,.58) if a.hooked else 0.,1.56,-.18)
		a.ready=a.hooked and d.distance_to(Vector2.LEFT*.56)<.33
		a.title="Привязать" if a.ready else "Тяни влево" if a.hooked else "Кольцо вверху"

static func use(l,key:String):
	var k:=room(l)
	if k<0 or key!=SITES[int(k==TRACE)] or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	if k==TRACE and not l.done("secret"):
		l.g.note(hint(s),6.)
		return
	var n:=stage(s,k)
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	if (n==1 and (absf(d.x)<=.31 or d.length()>=1.)) or (n>=2 and not a.ready):
		l.g.note(hint(s),6.)
		return
	if n<=2 or (n==3 and k==TRACE):
		s.witness.progress[k]=1 if not n else 2+int(d.x>0.) if n==1 else n+2
		install(l)
		l.g.note(hint(s),6.)
		l.g.save_game()
		return
	side=n%2
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	s.signal_event("secret" if k==TRACE else "kill",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Ратурас")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func shadow()->Mesh:
		for d:float in S:
			rod(X*d*.13+U*.69,X*d*.34+U*.32+Z*.25,.105,SOOT,CLOTH,6,.033)
			rod(X*d*.13+U*.85,X*d*.27+U*1.22-Z*.11,.073,DARK,STONE,6,.012)
			jewel(.09*d,.79,.184,.05,FIRE,LIGHT)
		ring(0.,0.,.01,.26,.68,.14,DARK,CLOTH)
		stone(U*.8,Vector3(.217,.21,.19),SOOT,CLOTH,8)
		return finish()

	func mirror():
		rod(-Z*.07,Z*.06,.38,BRASS,METAL,12)
		rod(Z*.06,Z*.072,.32,WATER_BLUE,LIGHT,12,.0)
		rod(-U*.28,-U*.66,.046,BRASS,METAL)

	func gear(gold:bool)->Mesh:
		rod(-Z*.1,Z*.1,.434,BRONZE,METAL,16)
		for j in 10:
			frame.basis=Basis(Z,TAU*j/10.)
			box(0.,.453,.0,.144,.18,.19,BRASS,METAL)
			rod(U*.1+Z*.111,U*.393+Z*.111,.041,IRON,METAL)
		frame.basis=Basis.IDENTITY
		jewel(.0,.0,.139,.122,WATER_BLUE,LIGHT)
		if gold:jewel(.0,.493,.109,.106,FIRE,LIGHT)
		return finish()

	func tool(trace:bool,n:int)->Mesh:
		if trace:
			if n%2:
				box(.0,.0,.0,.37,.17,.15,IVORY,CLOTH)
				if n==5:jewel(.0,-.07,.06,.088,FIRE,LIGHT)
			else:
				for d:float in S:rod(X*.06*d+U*.44,X*.092*d-Z*.12-U*.43,.038,WATER_BLUE,LIGHT)
				box(.0,.47,.0,.34,.12,.23,BRASS,METAL)
		elif n==3:ring(.0,.0,.0,.62,.07,.71,BRASS,LIGHT,24)
		else:mirror()
		return finish()

	func build(trace:bool,n:int,side:int)->Mesh:
		if trace:
			box(.0,.2,-.55,1.44,.4,.46,STONE_GREY,STONE)
			box(.0,1.06,-.62,.17,1.77,.14,IRON,METAL)
			box(.0,1.8,-.55,1.4,.1,.14,BRASS,METAL)
			for d:float in S:
				var wash:=side==0 or (n==4 and d<0)
				var c:=WATER_BLUE if wash else FIRE
				band(.53*d,.0,.02,.14,.04,c,LIGHT)
				for j in 3:band(.53*d+.108*(j-1),-.186,.02,.047,.03,c,LIGHT)
			if side==0:box(.0,.04,.31,1.44,.047,.15,WATER_BLUE,LIGHT)
			if side==1:
				rod(-X*.58+U*1.8-Z*.55,-X*.58+U*1.51-Z*.19,.04,IRON,METAL)
				box(-.58,1.25,-.19,.29,.56,.1,IVORY,CLOTH)
				jewel(-.58,1.2,-.127,.12,FIRE,LIGHT)
		elif side==0:
			frame.origin=U*.83-Z*.45
			mirror()
			for d:float in S:rod(X*.122*d+Z*.083-U*.139,X*.122*d+Z*.083+U*.12,.087,DARK,CLOTH,6,.038)
		elif side==1:
			ring(.0,.0,.02,.58,.081,.67,BRASS,LIGHT,24)
			for d:float in S:rod(X*d*.29+U*.05,X*d*.13+U*.29,.105,DARK,STONE,6,.012)
		else:
			for d:float in S:
				band(.61*d,.0,.01,.23,.05,WATER_BLUE if d<0 else BRASS,LIGHT)
				var tip:=Vector3(.58+.33*d,.74,-.64)
				rod(tip-U*.74,tip,.04,BEAM,WOOD)
				rod(tip,tip-X*.13*d+U*.21,.069,BEAM,WOOD,6,.0)
			if n==3:band(.0,-.6,.01,.23,.04,BRASS,LIGHT)
		return finish()
