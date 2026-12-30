extends RefCounted

const ID:=144
const RECORD:=576
const TRACE:=577
const REGION:=33
const SITES:=["reserve144_guard","reserve144_ledger","reserve144_dial","reserve144_memorial"]
const TITLES:=["Хранитель резерва","Книга смены","Поворотный диск","Памятное место"]
const OUT:=["Хранитель уступил после трёх ударов по щиту. Вторая печать Цао-Цао осталась у Оркуса.","Ты прочитал резервный приказ и повернул диск. Печать открыла нишу без боя."]
const HINT:=["Найди хранителя. Его щит повторяет три удара старой смены.","В книге нет имени. Сверь строку с жетоном Оркуса.","Поверни диск к знаку второй печати.","Осмотри памятное место и забери печать."]

static func live(s)->bool:return s.active and s.current()==ID and not s.tracing and not s.oath and not s.scout and not s.receipt
static func in_room(l)->bool:return l.active and l.kind=="dungeon" and l.region==REGION and l.level==0 and not l.vault and not l.annex
static func stage(s)->int:
	var n:int=s.witness.progress.get(RECORD,0)
	return n if n in [0,1,2,3] else 0
static func side(s)->int:return s.witness.history.get(572,[REGION,"dungeon",0])[2]

static func positions(l)->Array[Vector2]:
	var result:Array[Vector2]=[]
	for origin:Vector2 in [l.data.start,l.sites.chest.pos,l.sites.secret.pos,l.sites.down.pos,l.sites.chest2.pos]:
		var pick:=Vector2.INF
		for radius:float in [2.6,3.7,4.8,5.9]:
			for i in 16:
				var p:=origin+Vector2.RIGHT.rotated(TAU*i/16.)*radius
				if not l.valid(p,.82) or not l.clear_path(origin,p,.34):continue
				var gap:=p.distance_squared_to(l.data.start)
				for other in result:gap=minf(gap,p.distance_squared_to(other)*.5)
				if gap<3.2 or l.nav.plan(l.data.start,p).is_empty():continue
				pick=p;break
			if pick!=Vector2.INF:break
		if pick==Vector2.INF:return []
		result.append(pick)
	return result

static func install(l):
	if not in_room(l):return
	var s=l.g.saga
	if not live(s) and not s.witness.history.has(RECORD):return
	var n:=stage(s) if not s.witness.history.has(RECORD) else 4+side(s)
	var points:Array[Vector2]=[]
	if l.sites.has_all(SITES):
		for key in SITES:points.append(l.sites[key].pos)
	else:points=positions(l)
	if points.size()!=SITES.size():return
	for i in SITES.size():
		var key:String=SITES[i]
		var node
		if l.sites.has(key):node=l.sites[key].node
		else:
			node=MeshInstance3D.new();node.name=key;node.material_override=l.hollows._material;node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;node.position=Vector3(points[i].x,0.,points[i].y);l.root.add_child(node)
		node.mesh=Art.new().model(i,n)
		l.sites[key]={"key":key,"node":node,"title":TITLES[i],"pos":points[i],"state":n}

static func route(l)->String:
	if not in_room(l) or not l.sites.has_all(SITES):return ""
	var s=l.g.saga
	if not live(s) or s.ready() or s.witness.history.has(RECORD):return ""
	return SITES[min(stage(s),3)]

static func use(l,key:String):
	if not in_room(l) or not l.near(key) or not key in SITES:return
	var s=l.g.saga
	if s.witness.history.has(RECORD):l.g.note(OUT[s.witness.history[RECORD][2]],5.);return
	if not live(s) or s.ready():return
	var n:=stage(s);var i:=SITES.find(key)
	if i==0 and n==0:n=1
	elif i==1 and n==1:n=2
	elif i==2 and n==2:n=3
	elif i==3 and n==3:
		var result:=1 if side(s)==1 else 0
		s.witness.history[RECORD]=[REGION,"dungeon",result];s.witness.progress.erase(RECORD);s.signal_event("dungeon",REGION,"0");install(l);l.g.trail.speech.say(l.g.trail,OUT[result],"Оркус");l.g.save_game();if s.ready():s.open();return
	else:l.g.note(HINT[n],5.);return
	s.witness.progress[RECORD]=n;install(l);l.g.note(HINT[n],6.);l.g.trail.speech.say(l.g.trail,HINT[n],"Оркус");l.g.save_game()

static func draw(l,h,s,p:Vector2):
	var m:=p+Vector2(329,0);var r=s.reader
	r._fit(h,"Резерв Цао-Цао",m.x,m.y+34,570,h.GOLD,h.TITLE,29)
	r._paragraph(h,"Вторая печать не лежит в сундуке. Пройди четыре места в нужном порядке и сравни книгу с жетоном.",p+Vector2(42,57),570,88)
	r._fit(h,HINT[stage(s)],m.x,m.y+190,570,h.IVORY,h.BODY,22);r._fit(h,"Шаг %d из 4"%(stage(s)+1),m.x,m.y+442,570,h.GOLD,h.BODY,20)

class Art extends "res://craft24/geometry.gd":
	const JADE:=Color("448e78")
	func model(i:int,n:int)->Mesh:
		rng.seed=1440+i
		match i:
			0:
				ashlar(U*.06,Vector3(.46,.18,.34),.04,STONE_GREY,STONE);box(0,.68,0,.42,.95,.28,IRON,METAL);rod(Vector3(-.28,.23,0),Vector3(-.28,1.18,0),.05,BRONZE,METAL,8);rod(Vector3(.28,.23,0),Vector3(.28,1.18,0),.05,BRONZE,METAL,8)
			1:
				box(0,.42,0,.82,.08,.56,WOOD,WOOD);for j in 4:box(-.28+j*.19,.52,0,.13,.05,.41,IVORY,CLOTH);if n>=2:jewel(0,.63,0,.12,BRASS)
			2:
				band(0,.04,0,.88,.08,JADE,TILE,16);for j in 8:box(.35*cos(j*TAU/8.),.23,.35*sin(j*TAU/8.),.07,.08,.07,BRASS,METAL);if n>=3:box(0,.45,0,.08,.45,.08,ROSE,METAL)
			3:
				ashlar(U*.28,Vector3(.65,.12,.46),.035,STONE_GREY,STONE);box(0,.37,0,.42,.46,.14,WOOD,WOOD);if n>=4:jewel(0,.7,0,.18,BRASS)
		return finish()
