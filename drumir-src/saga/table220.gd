extends RefCounted

const ID:=220
const REGION:=8
const KEY:=880
const TRACE:=881
const SITES:=["table220_cat","table220_fish","table220_bait","table220_cups","table220_tea","table220_cloth"]
# The previous inn's bench, window and vendor remain accessible on both routes.
const PLACES:=[Vector2(-2.68,-.47),Vector2(0.,1.18),Vector2(1.96,3.61),Vector2(0.,3.16),Vector2(-3.85,-1.53),Vector2(3.9,-1.52)]
const AFTER:=[
	"Кот уснул с клубком в лапах. Рыба плещется в садке. Ужин для троих готов.",
	"Сетка подвешена над столом. Наживка в коробке, а кот выпрашивает у Диа добавку."
]
const SIGNS:=[
	"Три чашки дымятся вниз. В чае на дне маленькой чашки проступил адрес Канцелярии.",
	"Стол снова стоит на ножках. На изнанке скатерти отпечатались строки прошения."
]

static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=5) or (k==TRACE and n<=7))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func hint(s)->String:
	if s.tracing:return [
		"В трактире возьми чайник слева или скатерть справа, за дальними столами.",
		"У двери встань рядом с большой чашкой слева и налей чай.",
		"Перейди к средней чашке посередине. Налей чай.",
		"Осталась маленькая чашка справа.",
		"Закрепи скатерть с двух сторон стола у входа. Начни с любого края.",
		"Левый край закреплён. Натяни ткань справа.",
		"Правый край закреплён. Натяни ткань слева.",
		"Встань в центре и опрокинь стол на скатерть."
	][stage(s,TRACE)]
	return [
		"В доме проверь садок с рыбой. Кот уже точит когти.",
		"Отвлеки кота клубком слева или спрячь червя в коробку справа.",
		"Иди с клубком прямо от лежанки к садку. Дождись кота и отдай ему клубок.",
		"Кот уснул. Забери наживку и подай ужин.",
		"Наживка под крышкой. Накинь сетку на садок.",
		"Иди от садка к двери, пока сетка не поднимется. Закрепи снасть."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	var room:="inn" if s.tracing else "house"
	if l.kind=="city":return room
	if l.kind!=room:return "exit"
	return SITES[3 if stage(s,TRACE) else 4] if s.tracing else SITES[[1,0,1,2,1,1][stage(s)]]

static func title(i:int,n:int,side:int)->String:
	if side>=0:return ["Соня" if side==0 else "Кот","Садок" if side==0 else "Сетка","Ужин","Чаепитие" if side==0 else "Прошение","Чайник","Скатерть"][i]
	match i:
		0:return "Взять клубок" if n==1 else "Лежанка"
		1:return ["Проверить садок","Садок","Примани кота","Садок","Накинуть сетку","Подними сетку"][n]
		2:return "Закрыть коробку" if n==1 else "Подать ужин" if n==3 else "Наживка"
		3:return ["Три чашки","Большая слева","Средняя в центре","Малая справа","Тяни за углы","Закрепи справа","Закрепи слева","Переверни в центре"][n]
		4:return "Взять чайник" if n==0 else "Чайник"
		_:return "Взять скатерть" if n==0 else "Скатерть"

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["house","inn"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var k:=KEY if l.kind=="house" else TRACE
	var n:=stage(s,k)
	var side:=result(s,k)
	for i in (range(3) if k==KEY else range(3,6)):
		var key:String=SITES[i]
		if side<0 and (not live(s) or k!=job(s)):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=PLACES[i]
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
			if i in [0,1]:
				var part:=MeshInstance3D.new()
				var tool:=StandardMaterial3D.new()
				tool.vertex_color_use_as_albedo=true
				part.material_override=tool
				part.cast_shadow=node.cast_shadow
				part.mesh=Art.new().part(i)
				node.add_child(part)
				l.sites[key].part=part
		var item:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if item.state==mark:continue
		item.state=mark
		item.title=title(i,n,side)
		item.node.mesh=Art.new().build(i,n,side)
		item.aligned=false
		if i==0:
			item.part.position=Vector3(2.1,0.,1.31) if side==0 or n==3 else Vector3.ZERO
			item.part.rotation.z=.83 if side==0 or n==3 else 0.
		elif i==1:item.part.position.y=1.03 if side==1 else 0.

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.kind!="house" or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s) or s.tracing or not l.sites.has_all(SITES.slice(0,3)):return
	var fish:Dictionary=l.sites[SITES[1]]
	var delta:Vector2=l._pos()-fish.pos
	if stage(s)==2:
		var cat:Dictionary=l.sites[SITES[0]]
		var at:Vector2=cat.pos+l.g.xz(cat.part.position)
		var d:Vector2=l._pos()-at
		if d.length()<2.28 and d.length()>.64 and l.clear_path(at,l._pos(),.21):
			var step:=d.normalized()*minf(dt*3.5,d.length()-.64)
			cat.part.position+=Vector3(step.x,0.,step.y)
			cat.part.rotation.y=atan2(d.x,d.y)
		fish.aligned=at.distance_to(fish.pos)<1.19
		fish.title="Отдать клубок" if fish.aligned else "Примани кота"
	elif stage(s)==5:
		var height:=clampf(delta.y-.14,0.,1.06) if absf(delta.x)<.62 else 0.
		fish.part.position.y=height
		fish.aligned=height>.78 and delta.y<1.34
		fish.title="Закрепить снасть" if fish.aligned else "Подними сетку"

static func advance(l,n:int):
	var s=l.g.saga
	s.witness.progress[job(s)]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=job(s)
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	s.signal_event("room",REGION,l.kind)
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Авось")
	l.g.save_game()
	if s.ready():s.open()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.danger() or l.g.hp<=0.:return
	if l.kind!=("house" if i<3 else "inn"):return
	var s=l.g.saga
	var k:=KEY if i<3 else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	if i==1 and n==0:advance(l,1)
	elif i==0 and n==1:advance(l,2)
	elif i==1 and n==2 and l.sites[key].aligned:advance(l,3)
	elif i==2 and n==3:finish_job(l,0)
	elif i==2 and n==1:advance(l,4)
	elif i==1 and n==4:advance(l,5)
	elif i==1 and n==5 and l.sites[key].aligned:finish_job(l,1)
	elif i==4 and n==0:advance(l,1)
	elif i==5 and n==0:advance(l,4)
	elif i==3 and n!=0:
		var delta:Vector2=l._pos()-l.sites[key].pos
		var spot:=roundi(delta.x/.78)
		if absf(spot)>1 or absf(delta.y)>.95 or absf(delta.x-.78*spot)>.32:
			l.g.note(hint(s),6.)
		elif n<=3 and spot==n-2:
			if n==3:finish_job(l,0)
			else:advance(l,n+1)
		elif n in [4,5,6] and spot!=0:advance(l,n|(1 if spot<0 else 2))
		elif n==7 and spot==0:finish_job(l,1)
		else:l.g.note(hint(s),6.)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func part(i:int)->Mesh:
		rng.seed=2200+i
		if i==0:
			stone(U*.32,Vector3(.24,.28,.41),OAK,CLOTH,10)
			stone(U*.61+Z*.29,Vector3(.26,.238,.22),BRASS,CLOTH,10)
			for d:float in S:
				ring(d*.16,.29,.76,.1,.99,.004,OAK,CLOTH)
				jewel(d*.105,.65,.489,.049,SOOT,METAL)
				rod(U*.28+X*.14*d+Z*.22,U*.07+X*.14*d+Z*.22,.085,IVORY,CLOTH)
			stem([-Z*.28+U*.29,-Z*.58+U*.37,-Z*.61+U*.75,-Z*.47+U*.88],[.066,.062,.06,.047],OAK,CLOTH,7)
		else:
			stone(U*.73,Vector3(.39,.163,.102),IVORY,METAL,10)
			jewel(.24,.773,.096,.045,SOOT,METAL)
			for d:float in S:rod(-X*.28+U*.72,-X*.51+U*(.73+d*.16),.077,BRASS,METAL)
		return finish()

	func cup(x:float,r:float,filled:bool,h:float):
		ring(x,0.,h,.08,h+.29,r,IVORY,CLOTH)
		band(x,0.,h+.28,r+.01,.039,BRASS,METAL)
		band(x,0.,h+.31,r-.025,.015,BEAM if filled else SOOT,WOOD)
		if filled:
			for j in 3:stone(X*x+U*(h+.42+j*.115),Vector3(.051,.08,.054),IVORY,CLOTH,6)

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=2200+i
		match i:
			0:
				band(0.,0.,.015,.6,.18,BEAM,WOOD)
				band(0.,0.,.19,.51,.045,ROSE,CLOTH)
				if n<2:stone(X*.49+U*.38,Vector3.ONE*.174,ROSE,CLOTH,8)
			1:
				ring(0.,0.,.02,.47,.61,.66,OAK,WOOD)
				band(0.,0.,.57,.67,.08,BRASS,METAL)
				band(0.,0.,.65,.59,.02,Color("389baa"),METAL)
				if side==1 or n==5:
					for j in 9:
						var a:=TAU*j/9.
						rod(Vector3(.59*cos(a),.66,.59*sin(a)),U*2.14,.021,IVORY,CLOTH)
					band(0.,0.,2.09,.11,.15,BRASS,METAL)
				if n==3 or side==0:stone(-X*.81+U*.19,Vector3.ONE*.17,ROSE,CLOTH,8)
			2:
				box(0.,.31,0.,1.39,.62,.71,BEAM,WOOD)
				if side>=0:
					for j in 3:cup(.43*(j-1),.163,true,.63)
				elif n>=4:box(0.,.67,0.,1.41,.145,.78,OAK,WOOD)
				else:stem([X*.22+U*.72,U*.78,-X*.25+U*.74],[.041,.055,.036],ROSE,CLOTH,7)
			3:
				var h:=.76 if side==1 else .23
				box(0.,h-.07,0.,2.14,.14,.84,OAK,WOOD)
				for d:float in S:
					for z:float in S:box(.98*d,.37 if side==1 else .51,.35*z,.12,.71,.12,BEAM,WOOD)
					if n>=4 and n&(1 if d<0. else 2):box(.52*d,.244,0.,1.04,.023,.86,ROSE,CLOTH)
				if side==1:box(0.,h,.0,1.67,.032,.79,IVORY,CLOTH)
				for j in 3:cup(.78*(j-1),.251-.06*j,side==0 or (n in [2,3] and j<n-1),h+.024)
			_:
				band(0.,0.,.01,.46,.63,BEAM,WOOD)
				if i==4 and n not in [1,2,3]:
					stone(U*.87,Vector3(.31,.258,.29),BRASS,METAL,10)
					rod(U*.86+X*.16,U*1.16+X*.52,.073,BRASS,METAL)
				if i==5 and n<4:
					for j in 3:box(0.,.675+j*.084,0.,.69,.083,.57,ROSE if j%2 else IVORY,CLOTH)
		return finish()
