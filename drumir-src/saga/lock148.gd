extends RefCounted

const ID:=148
const KEY:=592
const REGION:=18
const SITES:=["line148_case","line148_organ","line148_press"]
const TITLES:=["Шкатулка дона","Клавиши очереди","Пресс Первохрама"]
const AFTER:=[
	"Под ложным дном Супер-Нова нашла пустую матрицу Тёмных Чертогов. Бэрримор впустил посланника дона Луккезе к Первожрецу без записи.",
	"На воске дважды проступил номер гонца. Бэрримор задержал самозванца. Супер-Нова забрала пустую матрицу Тёмных Чертогов из-под ложного дна."
]
const HINT:=[
	"Найди шкатулку у сундука и клавиши органа в первом зале. Начать можно с любого места.",
	"На воске оттиск четырёх зубцов. Нажми клавиши органа, чтобы вызвать последнего посетителя.",
	"Орган вызвал посланника. Сними воском номер с замка шкатулки у сундука.",
	"Открой шкатулку без записи или отнеси воск к прессу у тайника и сверь номера."
]

static func live(s)->bool:
	return s.active and s.current()==ID and not s.tracing and not s.oath and not s.scout and not s.receipt

static func in_room(l)->bool:
	return l.active and l.kind=="dungeon" and l.region==REGION and l.level==0 and not l.vault and not l.annex

static func stage(s)->int:
	var n:int=s.witness.progress.get(KEY,0)
	return n if n in [0,1,2,3] else 0

static func choice(s)->int:
	return s.witness.history.get(593,s.witness.history.get(588,[18,"dungeon",0]))[2]

static func positions(l)->Array[Vector2]:
	var console:Vector2=l.data.start
	var mount:Transform3D=l.hollows._mount
	if mount!=Transform3D.IDENTITY:
		var organ:=Vector2(mount.origin.x,mount.origin.z)
		if l.valid(organ,.4) and not l.nav.plan(l.data.start,organ).is_empty():console=organ
	return around(l,[l.sites.chest.pos,console,l.sites.secret.pos])

static func around(l,anchors:Array,ignored:Array=[],reserved:Array=[])->Array[Vector2]:
	# Evidence in the nave stays put when the grate opens. Pick from the
	# original layout without changing the hero's walkable grid or route.
	var nav=l.nav
	if l.region==34 and not l.level and l.kind=="dungeon" and not l.annex and not l.vault and l.data.has("gate") and not nav.walls.has(l.data.gate):
		nav=preload("res://journey/navigation.gd").new()
		nav.setup(l.data)
		nav.walls.append(l.data.gate)
	var result:Array[Vector2]=[]
	for origin:Vector2 in anchors:
		var best:=-1.
		var pick:=Vector2.INF
		for radius:float in [2.83,3.98,5.17]:
			for i in 12:
				var p:=origin+Vector2.RIGHT.rotated(TAU*i/12.)*radius
				if not nav.valid(p,.83) or not nav.clear(origin,p,.37):continue
				var gap:=p.distance_squared_to(l.data.start)
				for k in l.sites:
					if k not in ignored:gap=minf(gap,p.distance_squared_to(l.sites[k].pos))
				for q:Vector2 in reserved:gap=minf(gap,p.distance_squared_to(q))
				for trap in l.data.traps:gap=minf(gap,p.distance_squared_to(trap))
				for other in result:gap=minf(gap,p.distance_squared_to(other)*.45)
				if gap<=best or gap<3.6 or nav.plan(l.data.start,p).is_empty():continue
				best=gap
				pick=p
			if best>6.2:break
		if pick==Vector2.INF:return []
		result.append(pick)
	return result

static func install(l):
	if not in_room(l):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[REGION,"dungeon",-1])[2]
	if side<0 and (not live(s) or s.ready()):return
	var n:=stage(s) if side<0 else 4+side
	var mark:=choice(s)
	var points:Array[Vector2]=[]
	if l.sites.has_all(SITES):
		if l.sites[SITES[0]].state==n and l.sites[SITES[0]].mark==mark:return
		for key in SITES:points.append(l.sites[key].pos)
	else:points=positions(l)
	if points.size()!=3:return
	for i in 3:
		var key:String=SITES[i]
		var part:MeshInstance3D
		if l.sites.has(key):part=l.sites[key].node
		else:
			part=MeshInstance3D.new()
			part.name=key
			part.material_override=l.hollows._material
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			part.position=Vector3(points[i].x,0.,points[i].y)
			l.root.add_child(part)
		part.mesh=Art.new().model(i,n,mark)
		var title:String=TITLES[i]
		if i==0 and n>=4:title="Открытое дно"
		if i==1 and n&2 and side<0:title="Вызов прозвучал"
		if i==2 and side==1:title="Двойной оттиск"
		l.sites[key]={"key":key,"node":part,"title":title,"pos":points[i],"state":n,"mark":mark,"side":side}

static func route(l)->String:
	if not in_room(l) or not l.sites.has_all(SITES):return ""
	var s=l.g.saga
	if not live(s) or s.ready() or s.witness.history.has(KEY):return ""
	return SITES[[choice(s),1,0,2 if choice(s) else 0][stage(s)]]

static func use(l,key:String):
	if not in_room(l) or not l.near(key) or not key in SITES:return
	var s=l.g.saga
	if s.witness.history.has(KEY):
		l.g.note(AFTER[s.witness.history[KEY][2]],5.)
		return
	if not live(s) or s.ready():return
	var n:=stage(s)
	var i:=SITES.find(key)
	if n==3 and i in [0,2]:
		var side:=1 if i==2 else 0
		s.witness.history[KEY]=[REGION,"dungeon",side]
		s.witness.progress.erase(KEY)
		s.signal_event("chest",REGION,"")
		install(l)
		l.g.trail.speech.say(l.g.trail,AFTER[side],"Бэрримор")
		l.g.save_game()
		if s.ready():s.open()
		return
	if i==2 or n&(1<<i):
		l.g.note(HINT[n],5.)
		return
	n|=1<<i
	s.witness.progress[KEY]=n
	install(l)
	l.g.note(HINT[n],6.)
	l.g.trail.speech.say(l.g.trail,HINT[n],"Бэрримор")
	l.g.save_game()

class Art extends "res://craft24/geometry.gd":
	func model(i:int,n:int,mark:int)->Mesh:
		rng.seed=1480+i
		ashlar(U*.245,Vector3(.54,.25,.39),.056,STONE_GREY,STONE)
		box(0.,.52,0.,1.14,.074,.86,BEAM,WOOD)
		match i:
			0:
				box(0.,.667,0.,.92,.21,.62,OAK,WOOD)
				box(0.,.776,0.,.83,.02,.53,IRON,METAL)
				var hinge:=start(Vector3(0.,.78,-.31))
				if n>=4:frame=frame.rotated_local(X,-1.26)
				box(0.,.05,.31,.94,.094,.62,BEAM,WOOD)
				for x:float in S:box(x*.32,.055,.31,.071,.11,.63,BRASS,METAL)
				frame=hinge
				jewel(0.,.717,.324,.091,ROSE if n in [0,2] else BRASS)
			1:
				for j in 7:
					var x:float=(j-3)*.135
					var low:bool=n>=4 or (n&2 and j==mark+2)
					box(x,.608 if low else .667,.116,.126,.075,.43,IVORY,CLOTH)
					band(x,-.199,.56,.05,.18 if low else .32,BRONZE,METAL,8)
					if j==mark+2:jewel(x,.851 if not low else .724,-.199,.085,ROSE)
			2:
				for x:float in S:box(x*.444,.99,0.,.085,.86,.104,OAK,WOOD)
				box(0.,1.39,0.,1.01,.114,.141,BEAM,WOOD)
				var slide:=start(U*(.67 if n==5 else 1.08))
				band(0.,0.,0.,.31,.083,BRONZE,METAL,12)
				band(0.,0.,.08,.063,.751,IRON,METAL,8)
				rod(-X*.36+U*.84,X*.36+U*.84,.036,BRASS,WOOD,7)
				frame=slide
				if n==5:
					box(0.,.57,.098,.742,.025,.54,IVORY,CLOTH)
					for x:float in S:jewel(x*.162,.601,.289,.096,ROSE)
		return finish()
