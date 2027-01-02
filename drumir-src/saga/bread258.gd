extends RefCounted

const ID:=258
const REGION:=19
const KEY:=1032
const TRACE:=1033
const SITES:=["bread258_bowl","bread258_scales"]
const ROOMS:=["house","market"]
const AFTER:=[
	"Бранка жуёт. «Вкус вернулся!» Звенит медяк Ясного города.",
	"«Тмин!» Бранка вспомнила пекарню у ворот Ясного города."
]
const SIGNS:=[
	"На свёртке Бранки проступил след медяка — башня.",
	"На слепке и медяке Дурина один и тот же скол башни."
]
const GRIND:=[Vector2.LEFT,Vector2.RIGHT,Vector2.LEFT,Vector2.RIGHT]
const SCOOP:=[Vector2(-.48,.34),Vector2(0.,.51),Vector2(.48,.34),Vector2.ZERO]

static func valid(k:int,n:int)->bool:return k in [KEY,TRACE] and n in range(6)
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func room(l)->int:
	if not l.active or l.region!=REGION or not l.sites.has("exit") or l.kind not in ROOMS:return -1
	return TRACE if l.kind=="market" else KEY

static func hint(s)->String:
	if s.tracing:return [
		"Найди пекаря на рынке. На хлебе отпечаталась монета.",
		"Слева взвесь хлеб для Бранки, справа сравни с медяком.",
		"Справа добавь хлеб, слева убери. Сними в центре при равновесии.",
		"Встань сверху. Совмести золото медяка с красной меткой.",
		"Загни края слева и справа. Сверху перевяжи свёрток.",
		"Подведи воск снизу. Держи в центре до оттиска башни."
	][stage(s,TRACE)]
	return [
		"Зайди в дом Бранки. На столе возле неё лежит надкушенный сухарь.",
		"Слева размочи сухарь, справа разотри его в ступке.",
		"Справа грей, слева остуди. На зелёной метке иди в центр.",
		"Дважды прокати пестик слева направо. Ссыпь крошки справа.",
		"Сверху размочи сухарь. Вернись в центр и подай Бранке.",
		"Веди ложку слева снизу по дуге вправо, затем в центр."
	][stage(s)]

static func route(l)->String:
	if not l.active or l.region!=REGION or not live(l.g.saga):return ""
	var i:=int(l.g.saga.tracing)
	if l.kind=="city":return ROOMS[i]
	return SITES[i] if room(l)==job(l.g.saga) else "exit"

static func install(l):
	var k:=room(l)
	if k<0:return
	var s=l.g.saga
	var key:String=SITES[int(k==TRACE)]
	var side:=result(s,k)
	if side<0 and (not live(s) or job(s)!=k):
		if l.sites.has(key):
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	if not l.sites.has(key):
		var p:Vector2=s.witness.Collection251.place(l)
		if not p.is_finite():return
		var node:=MeshInstance3D.new()
		node.name=key
		node.position=Vector3(p.x,0.,p.y)
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
		if k==KEY:l.sites[key].person=l.g.castbook.spawn(node,"Бранка",Vector2(.78,-.78))
	var a:Dictionary=l.sites[key]
	var n:=stage(s,k)
	var stamp:=n+(side+1)*8
	if a.state==stamp:return
	a.state=stamp
	a.node.mesh=Art.new().build(k==TRACE,n,side)
	a.age=.0
	a.step=0
	a.ready=false
	if a.has("tool"):
		a.tool.queue_free()
		a.erase("tool")
	if side>=0:
		a.title=(["Свёрток","Башня"] if k==TRACE else ["Медяк","Тмин"])[side]
		return
	a.title="Горбушка" if k==TRACE else "Сухарь"
	if n>=2:a.tool=s.witness.Evac238.part(a.node,Art.new().tool(k==TRACE,n))
	if n>=2:
		a.tool.position=Vector3(.0,1.3 if k==TRACE and n==2 else 1.03 if k==TRACE and n==3 else .86,.42 if k==KEY and n==2 else .0)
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
	var edge:=int(signf(d.x)) if absf(d.x)>.31 and d.length()<.92 else 0
	if n==1:
		a.title=(["Взвесить","К краю","Сравнить"] if s.tracing else ["Вода","К краю","Ступка"])[1+edge]
		return
	a.ready=false
	var top:=d.distance_to(Vector2.UP*.56)<.29
	var center:=d.length()<.27
	if s.tracing:
		match n:
			2:
				a.tool.rotation.z=(2-a.step)*.14
				a.ready=a.step==2 and center
				a.title="Забрать" if a.ready else ["Убрать","В центр" if a.step==2 else ("Мало" if a.step<2 else "Много"),"Добавить"][1+edge]
			3:
				a.age=fmod(a.age+dt,2.4)
				a.tool.rotation.y=a.age*TAU/2.4
				a.ready=top and absf(a.age-1.2)<.21
				a.title="Совместить" if a.ready else "Жди метку" if top else "Вверх"
			4:
				if edge:a.step|=1 if edge<0 else 2
				a.tool.scale.x=1.-.26*(int(a.step&1)+int(a.step>>1))
				a.ready=a.step==3 and top
				a.title="Перевязать" if a.ready else ["К краю","Вправо","Влево","Вверх"][a.step]
			5:
				if d.distance_to(Vector2.DOWN*.56)<.28:a.step=1
				a.age=clampf(a.age+dt if a.step and center else .0,.0,.9)
				a.tool.position=Vector3(.0,1.06-.18*a.age,clampf(d.y,.0,.56) if a.step else .56)
				a.ready=a.age>=.89
				a.title="Снять воск" if a.ready else "Прижать" if a.step else "Вниз"
	else:
		match n:
			2:
				a.age=clampf(a.age+dt*edge*.65,.0,1.)
				a.tool.position.x=(a.age-.5)*.96
				var warm:bool=absf(a.age-.5)<.16
				a.ready=warm and center
				a.title="Снять" if a.ready else "В центр" if warm else "Грей →" if a.age<.5 else "← Остуди"
			3:
				if a.step<4 and d.distance_to(GRIND[a.step]*.56)<.28:a.step+=1
				a.tool.position.x=clampf(d.x,-.52,.52)
				a.tool.rotation.z=-a.tool.position.x*.7
				a.ready=a.step==4 and edge>0
				a.title="Ссыпать" if a.ready else "Вправо" if a.step%2 or a.step==4 else "Влево"
			4:
				if top:a.age=minf(1.,a.age+dt)
				a.tool.position.y=1.04-.15*a.age if top else 1.04
				a.tool.scale=Vector3.ONE*(1.+.32*a.age)
				a.ready=center and a.age>=1.
				a.title="Подать" if a.ready else "В центр" if a.age>=1. else "Размочи" if top else "Вверх"
			5:
				if a.step<4 and d.distance_to(SCOOP[a.step])<.26:a.step+=1
				a.tool.position=Vector3(clampf(d.x,-.54,.54),.92,clampf(d.y,.0,.5))
				a.ready=a.step==4 and center
				a.title="Подать" if a.ready else ["Влево вниз","Вниз","Вправо","В центр","В центр"][a.step]

static func use(l,key:String):
	var k:=room(l)
	if k<0 or key!=SITES[int(k==TRACE)] or not l.near(key) or l.danger() or l.g.hp<=.0:return
	var s=l.g.saga
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	var edge:=int(signf(d.x)) if absf(d.x)>.31 and d.length()<.92 else 0
	if k==TRACE and n==2 and edge:
		a.step=clampi(a.step+edge,0,4)
		tick_local(l,.0)
		l.g.note("Чаши наравне. Забери горбушку в центре." if a.step==2 else "Хлеба мало." if a.step<2 else "Лишний ломтик.",4.)
		return
	if (n==1 and not edge) or (n>=2 and not a.ready):
		l.g.note(hint(s),6.)
		return
	if n<4:
		s.witness.progress[k]=1 if n==0 else 2+int(edge>0) if n==1 else n+2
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
	l.g.trail.speech.say(l.g.trail,line,"Бранка" if k==KEY else "Дурин")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func loaf(x:float,z:float,y:float):
		stone(Vector3(x,y,z),Vector3(.32,.14,.175),BRASS,WOOD,10,.04)
		for i in 3:
			rod(Vector3(x-.16+i*.13,y+.128,z-.083),Vector3(x-.1+i*.13,y+.128,z+.083),.021,IVORY,CLOTH)
	func tool(trace:bool,n:int)->Mesh:
		if trace:
			match n:
				2:
					rod(-X*.54,X*.54,.034,BRONZE,METAL)
					for i:float in S:
						rod(X*i*.48,X*i*.48-U*.21,.025,BRONZE,METAL)
						band(i*.48,.0,-.23,.187,.053,BRASS,METAL)
				3:
					band(.0,.0,.0,.28,.055,BRONZE,METAL)
					rod(U*.07,U*.07+Z*.41,.044,BRASS,LIGHT)
				4:box(.0,.0,.0,1.43,.042,.73,IVORY,CLOTH)
				5:band(.0,.0,.0,.226,.078,ROSE,CLOTH)
		else:
			match n:
				2:jewel(.0,.0,.0,.076,BRASS,LIGHT)
				3:rod(Vector3.ZERO,U*.55,.11,OAK,WOOD,8,.06)
				4:box(.0,.0,.0,.28,.14,.12,BRASS,WOOD)
				5:
					band(.0,.0,.0,.12,.045,IVORY,WOOD)
					rod(Vector3.ZERO,U*.24-X*.42,.035,OAK,WOOD)
		return finish()

	func build(trace:bool,n:int,side:int)->Mesh:
		for i:float in S:
			for j:float in S:box(i*.53,.34,j*.31,.084,.7,.084,BEAM,WOOD)
		box(.0,.71,.0,1.55,.09,1.1,OAK,WOOD)
		if trace:
			if side==0:
				ashlar(U*.92,Vector3(.44,.16,.29),.08,IVORY,CLOTH)
				box(.0,1.09,.0,.055,.02,.57,ROSE,CLOTH)
				box(.0,1.09,.0,.88,.02,.055,ROSE,CLOTH)
			elif side==1:
				band(.0,.0,.76,.34,.069,ROSE,CLOTH)
				for i:float in S:box(i*.08,.86,.0,.115,.062,.31,BRASS,METAL)
				box(.0,.86,.1,.3,.065,.112,BRASS,METAL)
			elif n==2:
				rod(U*.76,U*1.3,.053,IRON,METAL)
				jewel(.0,1.3,.0,.08,BRONZE,METAL)
			elif n==3 or n==5:
				loaf(.0,.0,.84)
				jewel(.0,.99,-.42,.073,ROSE,LIGHT)
			else:
				loaf(.0,.0,.94)
				band(.55,.0,.77,.137,.03,BRONZE,METAL)
		else:
			ring(.0,.0,.76,.2,.93,.32,IVORY,STONE)
			band(.0,.0,.89,.29,.014,WATER_BLUE if n in [2,4] or side==0 else BRASS,CLOTH)
			if n==2:
				for i in 3:box((i-1)*.32,.83,.42,.31,.057,.117,[WATER_BLUE,PINE,ROSE][i],CLOTH)
			if side>=0:
				band(-.49,.0,.76,.19,.06,IVORY,STONE)
				band(-.49,.0,.82,.14,.035,BRONZE,METAL)
				if side:rod(X*.32+U*.86,X*.68+U*1.08,.039,OAK,WOOD)
				else:loaf(.46,.24,.89)
			elif n in [3,5]:
				for p:Vector2 in SCOOP:jewel(p.x,.82,p.y,.055,BRASS,WOOD)
			else:box(.51,.89,.0,.28,.14,.13,BRASS,WOOD)
		return finish()
