extends RefCounted

const ID:=243
const REGION:=34
const KEY:=972
const TRACE:=973
const SITES:=["shad243_rim","shad243_catch"]
const AFTER:=[
	"В разбитом ободе торчит меч Шада. Безоружный бог дал Стражам слово уйти один.",
	"Клинок ушёл в камень. Петля от купола держит Шада за все четыре запястья. Его ждёт суд Стражей."
]
const SIGNS:=[
	"Из лаза тянет воздухом. Три цепочки следов ведут к лестнице. Все пленники выбрались.",
	"На зубьях затвора осталась перевязь наёмника. Свита Шада не смогла пройти к поединку."
]

static func valid(k:int,n:int)->bool:return k in [KEY,TRACE] and n>=0 and n<=4
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0
static func room(l,trace:bool)->bool:
	if not l.active or l.kind!="dungeon" or l.region!=REGION or l.annex or l.vault or not l.sites.has("exit"):return false
	return (not l.level and l.sites.has("secret")) if trace else (l.level==l.hollows.floors(REGION)-1 and l.sites.has("boss"))

static func hint(s)->String:
	var l=s.g.locals
	if s.tracing:
		if not room(l,true):return "Найди защёлку у тайника в первом зале Расколотого нефа."
		if not l.done("secret"):return "Открой тайник, чтобы добраться до защёлки."
		return [
			"Подними кожух защёлки. По ту сторону пленники и наёмники.",
			"Слева возьми противовес лаза. Справа можно запереть проход к поединку.",
			"Стань на плиту внизу и держи лаз открытым, пока не пройдут трое. Затем отпусти.",
			"Дождись, пока зубец окажется точно между скобами. Нажми, чтобы заклинить его.",
			"Подойди сверху и вбей чеку с обратной стороны."
		][stage(s,TRACE)]
	if not room(l,false):return "Спустись к куполу на нижнем этаже Расколотого нефа."
	if not l.done("boss"):return "Одолей хранителя у купола Шада."
	return [
		"Подойди к Шаду и прими вызов.",
		"Слева возьми щит для разоружения. Справа возьми аркан, чтобы пленить Шада.",
		"Отбей выпад со стороны меча, когда клинок опустится. Нужно два удачных блока подряд.",
		"Уклонись вниз от удара Шада. Когда клинок застрянет, накинь петлю.",
		"Затяни аркан. Натяни обе ветви по краям и стяни узел у ног Шада вверху."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not l.active or l.region!=REGION or not live(s):return ""
	if l.kind=="city":return "dungeon"
	if not room(l,s.tracing):return "down" if not s.tracing and l.kind=="dungeon" and not l.vault and not l.annex and l.sites.has("down") else "exit"
	var gate:="secret" if s.tracing else "boss"
	return SITES[int(s.tracing)] if l.done(gate) else gate

static func place(l,trace:bool)->Vector2:
	var witness=l.g.saga.witness
	for anchor in ["secret" if trace else "boss","relic","chest","exit","down","draft","chest2"]:
		if not l.sites.has(anchor):continue
		var points:Array=witness.Lock148.around(l,[l.sites[anchor].pos],SITES)
		if not points.is_empty():return points[0]
	return Vector2.INF

static func install(l):
	var trace:=room(l,true)
	if not trace and (not room(l,false) or not l.done("boss")):return
	var s=l.g.saga
	var k:=TRACE if trace else KEY
	var key:String=SITES[int(trace)]
	var n:=stage(s,k)
	var side:=result(s,k)
	if side<0 and (not live(s) or k!=job(s)):
		if l.sites.has(key):
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	if not l.sites.has(key):
		var p:=place(l,trace)
		if not p.is_finite():return
		var node:=MeshInstance3D.new()
		node.name=key
		node.position=Vector3(p.x,0.,p.y)
		node.material_override=l.hollows._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		var tool:=MeshInstance3D.new()
		tool.material_override=node.material_override
		tool.cast_shadow=node.cast_shadow
		node.add_child(tool)
		l.sites[key]={"node":node,"key":key,"pos":p,"state":-1,"tool":tool}
	var a:Dictionary=l.sites[key]
	var mark:=n+10*(1+side)
	if a.state==mark:return
	a.state=mark
	a.age=0.
	a.count=0
	a.ready=false
	a.title=("Защёлка" if trace else "Шад") if side<0 else (["Свобода","Затвор"] if trace else ["Меч","Пленник"])[side]
	a.node.mesh=Art.new().build(trace,n,side)
	if not trace:
		if side!=0 and not a.has("shad"):a.shad=l.g.castbook.spawn(a.node,"Шад",Vector2(0.,-.71))
		elif side==0 and a.has("shad"):
			a.shad.queue_free()
			a.erase("shad")
	a.tool.visible=side<0 and n>=2
	if a.tool.visible:
		a.tool.mesh=Art.new().tool(trace,n)
		a.tool.position=Vector3.ZERO
		a.tool.rotation=Vector3.ZERO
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
	var edge:=int(signf(d.x)) if absf(d.x)>.3 else 0
	if n==1:
		a.title=(["Лаз","К краю","Затвор"] if s.tracing else ["Щит","К краю","Аркан"])[edge+1]
	elif s.tracing and n==2:
		var hold:=d.distance_to(Vector2.DOWN*.6)<.3
		if hold:a.age=minf(3.,a.age+dt)
		else:a.age=floorf(a.age)
		a.tool.position.y=1.6 if hold else .0
		a.ready=hold and a.age>=3.
		a.title="Отпустить" if a.ready else "%d из 3"%int(a.age) if hold else "На плиту"
		var passed:=int(a.age)
		if passed!=a.count:
			a.count=passed
			a.node.mesh=Art.new().build(true,n,-1,passed)
	elif s.tracing and n==3:
		a.age+=dt
		a.tool.position.x=.68*cos(a.age*1.55)
		a.ready=absf(a.tool.position.x)<.26 and d.length()<.35
		a.title="Стоп!" if a.ready else "В центр" if d.length()>=.35 else "Жди"
	elif not s.tracing and n in [2,3]:
		a.age=fmod(a.age+dt,2.2)
		var drop:=clampf((a.age-.45)*2.,0.,1.)
		var hand:=1 if a.count else -1
		a.tool.position=Vector3(hand*.55 if n==2 else 0.,1.58-drop*1.37,-.17)
		a.ready=drop>=.95 and (d.distance_to(Vector2.DOWN*.6)<.31 if n==3 else edge==hand)
		a.title=("Петля" if n==3 else "Блок!") if a.ready else "Вниз" if n==3 else "Справа" if a.count else "Слева"
	elif n==4:
		if not s.tracing:
			if edge:a.count|=(1 if edge<0 else 2)
			a.tool.position=Vector3(clampf(d.x,-.6,.6),1.,clampf(d.y,-.6,.6))
		a.ready=(s.tracing or a.count==3) and d.distance_to(Vector2.UP*.58)<.28
		a.title=("Вбить" if s.tracing else "Связать") if a.ready else "Вверх" if s.tracing or a.count==3 else "Левая" if a.count==2 else "Правая"

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not room(l,bool(i)) or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var k:=TRACE if i else KEY
	var side:=result(s,k)
	if side>=0:
		l.g.note(SIGNS[side] if i else AFTER[side],6.)
		return
	if not live(s) or k!=job(s):return
	if not l.done("secret" if i else "boss"):
		l.g.note(hint(s),6.)
		return
	var n:=stage(s,k)
	var a:Dictionary=l.sites[key]
	var dx:float=l._pos().x-a.pos.x
	if not n or (n==1 and absf(dx)>.3) or (n==3 and a.ready):
		s.witness.progress[k]=n+1+int(n==1 and dx>0.)
		install(l)
		l.g.note(hint(s),6.)
		l.g.save_game()
		return
	if not i and n==2 and (not a.ready or not a.count):
		a.count=int(a.ready)
		a.age=0.
		a.ready=false
		l.g.note("Второй выпад справа!" if a.count else hint(s),5.)
		return
	if not a.ready:
		l.g.note(hint(s),6.)
		return
	side=int(n==4)
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	s.signal_event("secret" if i else "boss",REGION,"" if i else "dungeon")
	install(l)
	var line:String=SIGNS[side] if i else AFTER[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Лаит")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func sword():
		rod(-X*.22,X*.22,.044,BRASS,METAL)
		rod(-U*.27,U*.04,.046,OAK,WOOD)
		rod(U*.04,U*1.02,.078,IVORY,METAL)
		jewel(0.,.01,0.,.085,ROSE)

	func tool(trace:bool,n:int)->Mesh:
		if trace and n==2:
			for j in 5:box((j-2)*.26,.78,-.18,.071,1.56,.11,IRON,METAL)
			box(0.,.14,-.18,1.24,.16,.16,BRASS,METAL)
		elif trace:box(0.,1.22,-.11,.23,.62,.22,BRASS,METAL)
		elif n==4:ring(0.,0.,0.,.34,.05,.39,OAK,WOOD)
		else:sword()
		return finish()

	func build(trace:bool,n:int,side:int,passed:=0)->Mesh:
		if trace:
			for d:float in S:
				box(.7*d,.93,-.29,.17,1.86,.28,BEAM,WOOD)
				box(.34*d,1.32,-.33,.15,.35,.24,IRON,METAL)
			box(0.,1.79,-.29,1.54,.16,.3,OAK,WOOD)
			if side==1 or (side<0 and n!=2):
				for j in 5:box((j-2)*.26,.78,-.32,.071,1.56,.11,IRON,METAL)
			if side==1:
				box(0.,1.21,-.09,.24,.63,.22,BRASS,METAL)
				box(0.,.92,.07,.29,.66,.055,ROSE,CLOTH)
			if n==2:band(0.,.6,.01,.26,.07,BRASS,METAL)
			for j in (3 if side==0 else passed):
				for h in 4:band((j-1)*.37+.067*(-1 if h%2 else 1),.08+h*.23,.014,.064,.036,IVORY,STONE)
		else:
			ring(0.,0.,.016,.76,.11,.87,BRASS,METAL,24)
			if side==0:
				frame.origin=Vector3(.48,.33,0.)
				sword()
			elif side==1:
				for h in 4:ring(0.,-.71,.83+.11*h,.61,.91+.11*h,.67,OAK,WOOD,20)
			else:
				for d:float in S:band(.56*d,0.,.02,.21,.07,WATER_BLUE if d<0 else FIRE,LIGHT)
				if n>=3:band(0.,.6,.02,.22,.07,BRASS,METAL)
		return finish()
