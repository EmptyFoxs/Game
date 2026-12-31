extends RefCounted

const ID:=170
const REGION:=7
const KEY:=681
const SITES:=["strand170_register","strand170_plank","strand170_weight"]
const AFTER:=[
	"У Метки переноса вывесили имена Ники и Лада. Родные узнали вымпел с их лодки.",
	"На камне осталась медная черта. По ней стрелок видит, как далеко снесёт баржу."
]
const SCALE:=6

static func stage(s)->int:return s.witness.progress.get(KEY,0)
static func valid(n:int)->bool:return n>=0 and n<=SCALE+5
static func live(s)->bool:
	return s.active and s.current()==ID and s.tracing and not s.receipt and not s.oath and not s.scout and not s.ready() and not s.witness.history.has(KEY)

static func in_room(l)->bool:
	return l.active and l.region==REGION and l.kind=="city" and l.sites.has("landmark")

static func raft(s)->bool:return s.witness.history.get(676)==[REGION,"city",1]
static func level(s)->int:return 5 if raft(s) else 3
static func aligned(s)->int:return 5 if raft(s) else 4

static func hint(s)->String:
	var n:=stage(s)
	if n>=SCALE:
		var h:=n-SCALE
		if h==level(s):return "Риски совпали! Перенеси высоту на Метку переноса."
		return "Указатель на %d, соль на %d. Противовес поднимает на две риски, доска опускает на одну."%[h,level(s)]
	if n==0:return "Сверь бирку с доски и корешок из журнала приюта. Или измерь след соли у противовеса."
	if n==1:return "В приюте есть запись о брате и сестре. Найди вторую половину бирки на обломке."
	if n==2:return "На доске обломок бирки. Проверь корешок в журнале приюта."
	if n==aligned(s):return "Срез совпал. Ника и Лад спасены! Вывеси их имена у Метки переноса."
	return "В журнале %s. На доске %s. Поворачивай бирку на доске до совпадения."%["две волны" if raft(s) else "одна волна",["гладкий срез","одна волна","две волны"][n-3]]

static func route(l)->String:
	if not in_room(l) or not live(l.g.saga) or not l.sites.has_all(SITES):return ""
	var s=l.g.saga
	var n:=stage(s)
	if n==aligned(s) or n==SCALE+level(s):return "landmark"
	if n>=SCALE:return SITES[1] if n>=SCALE+4 else SITES[2]
	return SITES[0 if n in [0,2] else 1]

static func spot(l,i:int)->Vector2:
	# Old landing and portal choices can both leave objects on this square.
	# Prefer opposite sides of the landmark without displacing existing props.
	var origin:Vector2=l.sites.landmark.pos
	var desired:Vector2=origin+[Vector2(-6,1),Vector2(5,4),Vector2(0,6)][i]
	var best:=Vector2.INF
	var score:=INF
	for radius:float in [4.,5.8,7.6,9.4,11.2]:
		for j in 20:
			var p:=origin+Vector2.RIGHT.rotated(TAU*j/20.)*radius
			var d:=p.distance_squared_to(desired)
			if d>=score or not l.valid(p,.76):continue
			var gap:=p.distance_squared_to(l.data.start)
			for k in l.sites:
				if k.begins_with("guard") or k.begins_with("citizen") or k=="merchant1":continue
				gap=minf(gap,p.distance_squared_to(l.sites[k].pos))
			if gap<6.25 or l.nav.plan(origin,p).is_empty():continue
			best=p
			score=d
	return best

static func install(l):
	if not in_room(l):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[REGION,"city",-1])[2]
	var n:=stage(s)
	var titles:=["Журнал приюта","Бирка на доске","Взять отвес"]
	if side>=0:titles=["Список спасённых","Обломок лодки","Шкала паводка"]
	elif n>=SCALE:titles=["Убрать отвес","Опустить на 1","Поднять на 2"]
	elif n>=3:titles=["Корешок бирки","Повернуть бирку","Взять отвес"]
	for i in SITES.size():
		var key:String=SITES[i]
		if side<0 and not live(s):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var pos:=spot(l,i)
			if not pos.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.position=Vector3(pos.x,0.,pos.y)
			l.root.add_child(node)
			l.sites[key]={"key":key,"node":node,"pos":pos,"state":-1}
		var item:Dictionary=l.sites[key]
		var state:=n+16*(side+1)
		if item.state==state:continue
		item.state=state
		item.title=titles[i]
		item.node.mesh=Art.new().build(i,n,side,level(s))
	if side>=0 and not l.root.has_node("Salt170"):
		var plaque:=MeshInstance3D.new()
		plaque.name="Salt170"
		plaque.material_override=l.streets._material._material
		plaque.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		plaque.position=Vector3(-.86,0.,1.54)
		plaque.mesh=Art.new().plaque_mesh(side,level(s))
		l.root.add_child(plaque)

static func tell(l,msg:String):
	l.g.note(msg,6.)
	l.g.trail.speech.say(l.g.trail,msg,"Акимов")

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not in_room(l) or not l.near(key) or l.g.hp<=0.:return
	var s=l.g.saga
	if s.witness.history.has(KEY):
		l.g.note(AFTER[s.witness.history[KEY][2]],6.)
		return
	if not live(s):return
	var n:=stage(s)
	if n>=SCALE:
		if i==0:n=0
		elif i==1:n=maxi(SCALE,n-1)
		elif n+2<=SCALE+5:n+=2
		else:
			tell(l,"Противовес упёрся в ограничитель. Прижми доску, чтобы опустить указатель на одну риску.")
			return
	elif i==2:n=SCALE
	elif n<3:n|=1<<i
	elif i==1:n=3+(n-2)%3
	if n!=stage(s):
		if n:s.witness.progress[KEY]=n
		else:s.witness.progress.erase(KEY)
		install(l)
		l.g.save_game()
	tell(l,hint(s))

static func listen(l)->bool:
	if not in_room(l) or not l.near("landmark") or not live(l.g.saga):return false
	var s=l.g.saga
	var n:=stage(s)
	if n!=aligned(s) and n!=SCALE+level(s):
		tell(l,hint(s))
		return true
	var side:=int(n>=SCALE)
	s.witness.progress.erase(KEY)
	s.witness.history[KEY]=[REGION,"city",side]
	s.signal_event("landmark",REGION,"")
	s.plaza.decorate(l)
	tell(l,AFTER[side])
	l.g.save_game()
	if s.ready():s.open()
	return true

class Art extends "res://craft24/geometry.gd":
	func plaque_mesh(side:int,h:int)->Mesh:
		for d:float in S:box(.37*d,.61,0.,.085,1.22,.12,OAK,WOOD)
		if side:
			box(0.,.22+.16*h,0.,.92,.09,.16,BRASS,METAL)
		else:
			box(0.,.92,0.,.93,.61,.1,OAK,WOOD)
			for d:float in S:
				box(.2*d,.92,.075,.34,.48,.05,IVORY,CLOTH)
				for j in 3:box(.2*d,.81+.11*j,.102,.24-.025*j,.031,.022,IRON,METAL)
		return finish()

	func build(i:int,n:int,side:int,h:int)->Mesh:
		rng.seed=1700+i
		if i==0:
			for d:float in S:box(.52*d,.41,0.,.13,.82,.65,OAK,WOOD)
			box(0.,.86,0.,1.44,.13,.87,OAK,WOOD)
			for d:float in S:
				box(.27*d,.995,0.,.49,.12,.62,IVORY,CLOTH)
				for j in 4:box(.27*d,1.063,-.19+.12*j,.32-j*.02,.025,.022,IRON,METAL)
			if n in [1,3,4,5] or side==0:band(.51,.16,1.06,.112,.06,FIRE,LIGHT,7)
		elif i==1:
			for d:float in S:box(.47*d,.28,0.,.26,.54,.61,STONE_GREY,STONE)
			box(0.,.61,0.,1.67,.17,.56,OAK,WOOD)
			var grooves:=n-3 if n in [3,4,5] else 0
			box(0.,.83,0.,.67,.29,.21,IVORY,CLOTH)
			for j in grooves:box(-.15+.3*j,.84,.115,.064,.19,.04,IRON,METAL)
		else:
			band(0.,0.,.02,.43,.17,STONE_GREY,STONE,8)
			box(0.,.87,0.,.27,1.65,.25,OAK,WOOD)
			for j in 6:box(.04,.36+j*.21,.137,.165,.043,.03,IVORY,CLOTH)
			box(-.21,.36+h*.21,.13,.28,.066,.11,WATER_BLUE,WATER)
			var level:=h if side==1 else maxi(n-6,0)
			box(.23,.36+level*.21,.13,.37,.088,.11,BRASS,METAL)
			rod(U*1.68,U*1.68+X*.52,.055,IRON,METAL)
			var low:=1.22-level*.16
			rod(U*1.68+X*.49,U*low+X*.49,.026,IVORY,CLOTH)
			band(.49,0.,low-.22,.14,.24,IRON,METAL,7)
		return finish()
