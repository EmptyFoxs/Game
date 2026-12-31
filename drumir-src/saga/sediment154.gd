extends RefCounted

# Each sluice holds one divided tray. Washing another sample replaces
# only its own pan. The beam compares the two deposits before sealing.
const ID:=154
const KEY:=617
const REGION:=3
const SITES:=["sediment154_left","sediment154_right","sediment154_beam"]
const AFTER:=[
	"У развилки поставили зелёные вехи. Семьи ушли в обход, а у весов остался слепок безопасной тропы.",
	"Дозор свёл две дороги на карте. Там, где сходятся красные нити, под помостом звероловов собирается стая."
]
const LOCK:=16
const LEFT:=["","брод","роща","насыпь"]
const RIGHT:=["","арка","овраг"]
# The sabretooth reaching the ruins brings a second trail into play.
# Rows are indexed by the two pan selectors, including an empty pan.
const LOADS:=[[0,1,2,4],[0,2,3],[0,3,4,2],[0,1,2]]

static func layout(s)->int:
	return int(s.answers.size()>153 and s.answers[153]==1)

static func valid(n:int)->bool:return (n>=0 and n<=11) or n in [22,27]

static func live(s)->bool:
	return s.active and s.current()==ID and s.tracing and not s.receipt and not s.ready() and not s.witness.history.has(KEY)

static func in_room(l)->bool:
	return l.active and l.kind=="dungeon" and l.region==REGION and l.level==0 and not l.vault and not l.annex

static func stage(s)->int:
	var n:int=s.witness.progress.get(KEY,0)
	if not valid(n):return 0
	if n&LOCK and balance(n,layout(s))!=0:return n&15
	return n

static func load_at(n:int,row:int,i:int)->int:
	return LOADS[2*row+i][(n>>(2*i))&3]

static func balance(n:int,row:int)->int:
	return load_at(n,row,0)-load_at(n,row,1)

static func hint(s)->String:
	var n:=stage(s)
	if n&LOCK:return "Совпали %s и %s. На левом жёлобе отметь объезд для жителей, на правом — место сбора стаи."%[LEFT[n&3],RIGHT[(n>>2)&3]]
	if not n:return "Под Потерянным городом промой пробы с пяти дорог. Начни с любого жёлоба. Ещё одно касание меняет пробу."
	if not n&3:return "Промой пробу в левом жёлобе. Правая чаша уже полна."
	if not n&12:return "Промой пробу в правом жёлобе. Левая чаша уже полна."
	var names:="%s и %s"%[LEFT[n&3],RIGHT[(n>>2)&3]]
	var diff:=balance(n,layout(s))
	if not diff:return "В равновесии %s. Закрепи коромысло весов, чтобы сравнить цвет глины."%names
	return "На весах %s. %s Тронь любой жёлоб, чтобы сменить пробу."%[names,"Левая чаша тяжелее." if diff>0 else "Правая чаша тяжелее."]

static func route(l)->String:
	if not in_room(l) or not l.sites.has_all(SITES) or not live(l.g.saga):return ""
	var s=l.g.saga
	var n:=stage(s)
	if n&LOCK:return SITES[0]
	if not n&3:return SITES[0]
	if not n&12:return SITES[1]
	var row:=layout(s)
	if not balance(n,row):return SITES[2]
	# Prefer changing only the mismatched side. Neither direction is locked.
	return SITES[1] if load_at(n,row,0)==2 else SITES[0]

static func positions(l)->Array[Vector2]:
	var anchors:=[l.sites.secret.pos,l.sites.chest.pos,l.data.start]
	for i in 3:
		var points:Array[Vector2]=l.g.saga.witness.Lock148.around(l,anchors)
		if points.size()==3:return points
		anchors.append(anchors.pop_front())
	return []

static func title(i:int,n:int,side:int)->String:
	if side==0:return ["Зелёные вехи","Закрытый сток","Слепок тропы"][i]
	if side==1:return ["Закрытый сток","Сбор стаи","Карта дозора"][i]
	if n&LOCK:return ["Отметить объезд","Указать сбор","Глина совпала"][i]
	if i==2:return "Сверить осадок"
	if i==0:return "Левый · "+LEFT[n&3] if n&3 else "Левый жёлоб"
	return "Правый · "+RIGHT[n>>2] if n&12 else "Правый жёлоб"

static func install(l):
	if not in_room(l):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[REGION,"dungeon",-1])[2]
	if side<0 and not live(s):
		for k in SITES:
			if not l.sites.has(k):continue
			if l.target==k:l.stop()
			l.sites[k].node.queue_free()
			l.sites.erase(k)
		return
	var row:=layout(s)
	var n:=stage(s) if side<0 else (22 if row==0 else 27)
	if not l.sites.has_all(SITES):
		var points:=positions(l)
		if points.size()!=3:return
		for i in 3:
			var key:String=SITES[i]
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(points[i].x,0.,points[i].y)
			node.material_override=l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"key":key,"node":node,"pos":points[i],"state":-1}
	for i in 3:
		var item:Dictionary=l.sites[SITES[i]]
		var mark:=n if i==2 else ((n>>(2*i))&3)|(n&LOCK)
		mark|=(side+1)<<5
		if item.state==mark:continue
		item.title=title(i,n,side)
		item.node.mesh=Art.new().build(i,load_at(n,row,0),load_at(n,row,1),bool(n&LOCK),side,(n>>(2*i))&3)
		item.state=mark

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not in_room(l) or not l.near(key):return
	var s=l.g.saga
	if s.witness.history.has(KEY):
		l.g.note(AFTER[s.witness.history[KEY][2]],6.)
		return
	if not live(s):return
	var n:=stage(s)
	if i==2:
		if n&LOCK or not n&3 or not n&12 or balance(n,layout(s))!=0:
			l.g.note(hint(s),7.)
			return
		n|=LOCK
	elif n&LOCK:
		s.witness.history[KEY]=[REGION,"dungeon",i]
		s.witness.progress.erase(KEY)
		s.signal_event("dungeon",REGION,"0")
		install(l)
		l.g.note(AFTER[i],7.)
		l.g.trail.speech.say(l.g.trail,AFTER[i],"Аналитик")
		l.g.save_game()
		if s.ready():s.open()
		return
	elif i==0:n=(n&12)|((n&3)%3+1)
	else:n=(n&3)|((((n>>2)%2)+1)<<2)
	s.witness.progress[KEY]=n
	install(l)
	l.g.note(hint(s),7.)
	l.g.trail.speech.say(l.g.trail,hint(s),"Аналитик")
	l.g.save_game()

class Art extends "res://craft24/geometry.gd":
	const CLAY:=[Color("342a28"),Color("dcc695"),Color("ca633e"),Color("956853"),Color("59535e")]

	func build(i:int,left:int,right:int,locked:bool,side:int,selected:int)->Mesh:
		rng.seed=1540+i
		if i==2:
			box(0.,.12,0.,1.16,.24,.65,STONE_GREY,STONE)
			band(.0,0.,.24,.072,1.27,BRONZE,METAL,8)
			var rise:=clampf((left-right)*.095,-.24,.24)
			var cross:=Vector3(.63,rise,0.)
			rod(1.34*U-cross,1.34*U+cross,.064,BRASS,METAL,6)
			jewel(.0,1.34,.0,.122,IVORY if locked else OAK)
			for j in 2:
				var p:Vector3=1.34*U+cross*S[j]
				var mass:=left if j==0 else right
				for k in 3:
					var rim:=polar(p.x,p.y-.56,p.z,.235,k*TAU/3.)
					rod(p,rim,.016,BRONZE,METAL,4)
				ring(p.x,p.z,p.y-.68,.108,p.y-.56,.24,BRASS,METAL,9)
				band(p.x,p.z,p.y-.63,.175,.016+.021*mass,CLAY[mass],STONE,9)
			if side>=0:
				box(0.,.27,.195,.99,.034,.23,IVORY,CLOTH)
				for x:float in S:
					rod(Vector3(.42*x,.3,.18),Vector3(0.,.31,.25 if side else .11),.025,ROSE if side else PINE,CLOTH,5)
		else:
			box(.0,.28,.0,1.18,.56,.70,STONE_GREY,STONE)
			box(0.,.58,.0,1.04,.089,.54,WATER_BLUE if side<0 else BEAM,WATER if side<0 else WOOD)
			for x:float in S:box(x*.556,.69,.0,.102,.29,.73,OAK,WOOD)
			for j in 3-i:
				var x:=(j-1.+.5*i)*.35
				var open:=side<0 and selected==j+1
				box(x,.91,-.28,.3,.67,.22,BEAM,WOOD)
				box(x,1.15 if open else .87,-.145,.235,.315,.065,BRASS if open else OAK,METAL)
				if open:
					box(x,.797,-.10,.131,.33,.04,WATER_BLUE,WATER)
					stone(Vector3(x,.65,.1),Vector3(.143,.108,.137),CLAY[left if i==0 else right],STONE,7)
			if side==i:
				for x:float in S:
					band(.43*x,-.32,.56,.036,1.19,OAK,WOOD,6)
					box(.43*x+.12,1.62,-.32,.26,.23,.05,PINE if not side else ROSE,CLOTH)
		return finish()
