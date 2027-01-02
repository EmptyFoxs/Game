extends RefCounted

const ID:=252
const REGION:=34
const KEY:=1008
const TRACE:=1009
const SITES:=["spark252_cell","spark252_arc"]
const LEAD:=[Vector2.DOWN,Vector2.LEFT]
const LOOP:=[Vector2.LEFT,Vector2.UP,Vector2.RIGHT]
const AFTER:=[
	"Кладовщик уцелел. Он запер огнеупорную дверь и забрал обгоревший предохранитель. Накопитель остыл.",
	"Накопитель опустел. В сухом журнале одна поставка записана дважды. Время на обеих строках совпадает."
]
const SIGNS:=[
	"В песке остывают две стеклянные лапки. Жители уже возвращаются в кладовую.",
	"Между медными рожками застыла чёрная дуга. Искры рассыпались, запасной резерв цел."
]

static func valid(k:int,n:int)->bool:return k in [KEY,TRACE] and n>=0 and n<=5
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func room(l)->int:
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return -1
	if l.kind=="city":return TRACE
	if l.kind=="dungeon" and not l.level and not l.annex and not l.vault and l.sites.has("chest"):return KEY
	return -1

static func hint(s)->String:
	if s.tracing:return [
		"На улице у спуска в Цитадель отыщи Сиреневого. Две живые искры рвутся к стене.",
		"Слева прикрой людей песком. Справа возьми медный провод для защиты резерва.",
		"Встань слева. Как только искра коснётся земли, засыпь её песком.",
		"Проведи провод от нижнего штыря к левому рожку и закрепи.",
		"Справа подкарауль приземление второй искры. Брось остаток песка.",
		"Проведи дугу от левого рожка через верхний штырь к правому. Замкни цепь."
	][stage(s,TRACE)]
	var l=s.g.locals
	if room(l)!=KEY or not l.done("chest"):return "На первом ярусе Цитадели открой сундук в кладовой. В нём второй накопитель."
	return [
		"Осмотри дымящийся накопитель у сундука.",
		"Слева выведи кладовщика через дверь. Справа спаси журнал со схемой сброса.",
		"Стой внизу на плите, пока дверь не поднимется. Выпусти кладовщика.",
		"В центре выхвати журнал, когда над ним погаснет пламя.",
		"Кладовщик показывает на предохранитель. Возьмись за кольцо сверху и выдерни вниз.",
		"По схеме наступи на обе боковые педали в любом порядке. В центре сбрось заряд."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if room(l)!=job(s):return "dungeon" if l.kind=="city" else "exit"
	if not s.tracing and not l.done("chest"):return "chest"
	return SITES[int(s.tracing)]

static func place(l,k:int)->Vector2:
	if k==KEY:
		for anchor in ["chest","chest2","secret","exit","down","draft"]:
			if not l.sites.has(anchor):continue
			var picks:Array=l.g.saga.witness.Lock148.around(l,[l.sites[anchor].pos],SITES)
			if not picks.is_empty():return picks[0]
		return Vector2.INF
	if not l.sites.has("dungeon"):return Vector2.INF
	for r:float in [3.,4.5,6.,7.5,9.,10.5,12.,15.]:
		for j in 24:
			var p:Vector2=l.sites.dungeon.pos+Vector2.from_angle(TAU*j/24.)*r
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
		node.material_override=l.hollows._material if k==KEY else l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		l.sites[key]={"node":node,"key":key,"pos":p,"state":-1,"sparks":[]}
	var a:Dictionary=l.sites[key]
	var n:=stage(s,k)
	var stamp:=n+10*(1+side)
	if a.state==stamp:return
	a.state=stamp
	a.age=0.
	a.ready=false
	a.step=0
	a.node.mesh=Art.new().build(k==TRACE,n,side)
	for child in a.node.get_children():child.queue_free()
	a.sparks.clear()
	for tag in ["tool","god","keeper"]:a.erase(tag)
	if k==KEY and (side==0 or (side<0 and n in [0,1,2,4])):
		var safe:=side==0 or n==4
		a.keeper=l.g.castbook.spawn(a.node,"Кладовщик",Vector2(-.88,.34 if safe else -.68))
		a.keeper.scale*=.8
	if side>=0:
		a.title=(["Стекло","Дуга"] if k==TRACE else ["Дверь","Журнал"])[side]
		return
	var evac=s.witness.Evac238
	a.title="Сиреневый" if k==TRACE else "Накопитель"
	if k==TRACE:
		a.god=l.g.castbook.spawn(a.node,"Сиреневый",Vector2(-.83,-1.))
		var model:=Art.new().spark()
		for i in 2:
			var flame=evac.part(a.node,model)
			flame.position=Vector3(.57*(2*i-1),.32,.0)
			flame.visible=n!=4 or i==1
			a.sparks.append(flame)
	if n>=2:a.tool=evac.part(a.node,Art.new().tool(k==TRACE,n))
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
		a.title=(["Песок","К краю","Провод"] if s.tracing else ["Кладовщик","К краю","Журнал"])[1+edge]
	elif n>=2:
		if s.tracing:intercept(a,n,d,dt)
		else:disarm(a,n,d,dt)

static func intercept(a:Dictionary,n:int,d:Vector2,dt:float):
	a.age+=dt
	for i in 2:
		var leap:=.5+.5*cos(2.8*a.age+PI*i)
		var flame=a.sparks[i]
		flame.position.y=.13+leap*.81
		flame.position.z=.28*leap
		flame.rotation.z=sin(a.age*4.+PI*i)*.5
	if n%2==0:
		var i:=int(n==4)
		var edge:=Vector2.RIGHT*.57*(2*i-1)
		var facing:=d.distance_to(edge)<.32
		a.tool.position=Vector3(clampf(d.x,-.6,.6),.7,.37)
		a.ready=facing and a.sparks[i].position.y<.32
		a.title="Засыпать" if a.ready else "Жди касания" if facing else "Вправо" if i else "Влево"
		return
	var posts:=LEAD if n==3 else LOOP
	if d.length()>1.05:a.step=0
	if a.step<posts.size() and d.distance_to(posts[a.step]*.55)<.29:a.step+=1
	a.tool.position=Vector3(clampf(d.x,-.58,.58),.64,clampf(d.y,-.58,.58))
	a.ready=a.step==posts.size() and d.distance_to(posts.back()*.55)<.31
	a.title=(["Вниз","Влево","Закрепить"] if n==3 else ["Влево","Вверх","Вправо","Замкнуть"])[a.step]

static func disarm(a:Dictionary,n:int,d:Vector2,dt:float):
	match n:
		2:
			var over:=d.distance_to(Vector2.DOWN*.56)<.31
			a.age=clampf(a.age+dt*(1. if over else -2.),.0,1.35)
			a.tool.position=Vector3(.0,.65+a.age,-.52)
			var escape:=smoothstep(.86,1.35,float(a.age))
			a.keeper.position=Vector3(lerpf(-.18,-.46,escape),.0,lerpf(-1.19,.05,escape))
			a.ready=over and a.age>=1.35
			a.title="Выпустить" if a.ready else "Дверь %d%%"%int(a.age*74.) if over else "На плиту"
		3:
			a.age+=dt
			a.tool.position=Vector3(.0,.82,-.34)
			a.tool.scale.y=.54+.5*cos(a.age*2.4)
			a.ready=d.length()<.29 and a.tool.scale.y<.22
			a.title="Выхватить" if a.ready else "В центр" if d.length()>=.29 else "Жди затишья"
		4:
			if d.length()>1.05:a.step=0
			if d.distance_to(Vector2.UP*.56)<.3:a.step=1
			a.tool.position=Vector3(0.,.89,clampf(d.y,-.56,.56) if a.step else -.56)
			a.ready=a.step and d.distance_to(Vector2.DOWN*.56)<.31
			a.title="Вынуть" if a.ready else "Тяни вниз" if a.step else "Кольцо вверху"
		5:
			if d.distance_to(Vector2.LEFT*.56)<.3:a.step|=1
			if d.distance_to(Vector2.RIGHT*.56)<.3:a.step|=2
			a.tool.position=Vector3(.0,.8,-.39)
			a.tool.rotation.z=[.0,.7,-.7,PI/2.][a.step]
			a.ready=a.step==3 and d.length()<.3
			a.title="Сбросить" if a.ready else ["На педали","Вправо","Влево","В центр"][a.step]

static func use(l,key:String):
	var k:=room(l)
	if k<0 or key!=SITES[int(k==TRACE)] or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	if k==KEY and not l.done("chest"):
		l.g.note(hint(s),6.)
		return
	var n:=stage(s,k)
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	if (n==1 and (absf(d.x)<=.31 or d.length()>=1.)) or (n>=2 and not a.ready):
		l.g.note(hint(s),6.)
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
	s.signal_event("chest" if k==KEY else "kill",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Сиреневый")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func spark()->Mesh:
		jewel(.0,.0,.0,.154,FIRE,LIGHT)
		rod(U*.06,U*.42-Z*.09,.119,BRASS,LIGHT,6,.01)
		for d:float in S:
			rod(X*.08*d,X*.23*d-U*.106+Z*.09,.058,SOOT,STONE,6,.01)
			jewel(.064*d,.04,.113,.034,SOOT,STONE)
		return finish()

	func book():
		box(.0,.68,-.43,.48,.12,.34,IVORY,CLOTH)
		for d:float in S:box(.0,.68+.066*d,-.43,.52,.033,.37,ROSE,CLOTH)
		box(-.16,.68,-.43,.043,.18,.39,BRASS,METAL)

	func tool(trace:bool,n:int)->Mesh:
		if trace:
			if n%2:band(.0,.0,.0,.138,.22,BRONZE,METAL)
			else:
				band(.0,.0,.0,.14,.22,OAK,WOOD)
				band(.0,.0,.22,.137,.04,IVORY,STONE)
		elif n==2:
			for i in 5:box(.0,(i-2)*.24,.0,.92,.219,.083,IRON,METAL)
			box(.0,.0,.06,.085,1.2,.08,BRONZE,METAL)
		elif n==3:
			for i in 3:rod(X*.13*(i-1),X*.17*(i-1)+U*(.74 if i==1 else .47),.127,FIRE,LIGHT,6,.015)
		elif n==4:
			ring(.0,.0,.0,.16,.074,.23,BRASS,METAL,12)
			rod(-Z*.16,-Z*.43,.085,IVORY,STONE)
		else:box(.0,.0,.0,.074,.54,.09,BRASS,METAL)
		return finish()

	func build(trace:bool,n:int,side:int)->Mesh:
		if trace:
			for d:float in S:
				var p:=X*d*.57
				band(p.x,.0,.01,.24,.06,BRASS if d>0 else IVORY,STONE)
				if side==0 or (n==4 and d<0):
					for i in 3:jewel(p.x+.106*(i-1),.106,.0,.087,WATER_BLUE,GLASS)
				else:
					rod(p,p+U*.51,.05,BRONZE,METAL)
					jewel(p.x,.54,.0,.092,BRASS,METAL)
			if n%2 and n>1:
				band(.0,.55,.0,.08,.32,BRONZE,METAL)
				if n==5:
					rod(Z*.55+U*.31,-X*.57+U*.54,.035,BRASS,LIGHT)
					band(.0,-.55,.0,.08,.55,BRONZE,METAL)
			if side==1:
				for d:float in S:rod(X*d*.57+U*.54,U*.8-Z*.19,.044,SOOT,METAL)
		else:
			for d:float in S:
				box(.57*d,.77,-.61,.105,1.54,.12,IRON,METAL)
				box(.57*d,.04,.0,.31,.069,.29,BRONZE if d<0 else ROSE,METAL)
			box(.0,1.53,-.61,1.25,.124,.158,BRONZE,METAL)
			if side==0:
				for j in 6:box(.0,.125+j*.25,-.61,1.06,.24,.106,IRON,METAL)
				box(.0,.7,-.54,1.15,.091,.1,BRASS,METAL)
			elif n!=2:
				band(.0,-.64,.0,.395,.6,BRONZE,METAL)
				for j in 3:band(.0,-.64,.13+j*.16,.41,.059,WATER_BLUE if side==1 else FIRE,LIGHT)
				if n in [0,1,3,5] or side==1:book()
			else:box(.0,.035,.56,.57,.07,.35,BRASS,METAL)
		return finish()
