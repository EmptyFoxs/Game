extends RefCounted

const ID:=144
const RECORD:=576
const TRACE:=577
const REGION:=33
const SITES:=["reserve144_guard","reserve144_ledger","reserve144_dial","reserve144_memorial"]
const TITLES:=["Караул резерва","Книга смены","Засов карты","Рама приказов"]
const OUT:=[
	"Медный засов запер приказ в раме. Резерв остался на стене, но гонец Цао-Цао ушёл без допроса.",
	"Беглецы перечеркнули приказ своими именами. Гарнизон получил копию, а Цао-Цао теперь знает свидетелей."
]
# 1–3 are also the original save values for the guard-first route.
const HINT:=[
	"На первом ярусе обратись к караулу или сперва разыщи пропавшие имена в книге.",
	"У караула приказ без даты. Найди время пересменки в книге.",
	"Чернила на приказе ещё сырые. Поверни диск, чтобы запереть раму.",
	"Диск держит створки. Вложи в раму приказ, пока гонец не вернулся.",
	"Кто-то выскоблил строку. Покажи страницу караулу и попроси беглецов назвать себя.",
	"Караул узнал голоса. Оставь в раме список с именами, а копию отдай гарнизону."
]

static func live(s)->bool:
	return s.active and s.current()==ID and not s.tracing and not s.oath and not s.scout and not s.receipt

static func in_room(l)->bool:
	return l.active and l.kind=="dungeon" and l.region==REGION and l.level==0 and not l.vault and not l.annex

static func stage(s)->int:
	var n:int=s.witness.progress.get(RECORD,0)
	return n if n in range(HINT.size()) else 0

static func remembered(s)->int:
	return s.witness.history.get(s.witness.Jade.RECORD,[REGION,"dungeon",0])[2]

static func hint(s)->String:
	var n:=stage(s)
	if n==0 and remembered(s):return "Беглецы ждут у книги на первом ярусе. Начни с них или сразу останови гонца у караула."
	if n==4 and not remembered(s):return "На оттиске виден стёртый росчерк. Покажи караулу, чью подпись подделали."
	return HINT[n]

# Resolve anchors against both the existing residence and the locked gate.
# Sorting by clearance keeps the new touch targets away from the previous lead.
static func positions(l)->Array[Vector2]:
	var result:Array[Vector2]=[]
	for origin:Vector2 in [l.data.start,l.sites.chest.pos,l.sites.secret.pos,l.sites.down.pos]:
		var best:=-1.
		var pick:=Vector2.INF
		for radius:float in [2.6,3.7,4.8,5.9,7.]:
			for i in 16:
				var p:=origin+Vector2.RIGHT.rotated(TAU*i/16.)*radius
				if not l.valid(p,.82) or not l.clear_path(origin,p,.34):continue
				var gap:=p.distance_squared_to(l.data.start)
				for k in l.sites:gap=minf(gap,p.distance_squared_to(l.sites[k].pos))
				for trap in l.data.traps:gap=minf(gap,p.distance_squared_to(trap))
				for other in result:gap=minf(gap,p.distance_squared_to(other)*.5)
				if gap<=best or gap<3.6 or l.nav.plan(l.data.start,p).is_empty():continue
				best=gap
				pick=p
			if best>6.2:break
		if pick==Vector2.INF:return []
		result.append(pick)
	return result

static func install(l):
	if not in_room(l):return
	var s=l.g.saga
	var side:int=s.witness.history.get(RECORD,[REGION,"dungeon",-1])[2]
	if side<0 and (not live(s) or s.ready()):return
	var n:=stage(s) if side<0 else 6+side
	var points:Array[Vector2]=[]
	if l.sites.has_all(SITES):
		if l.sites[SITES[0]].state==n:return
		for key in SITES:points.append(l.sites[key].pos)
	else:points=positions(l)
	if points.size()!=SITES.size():return
	for i in SITES.size():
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
		part.mesh=Art.new().model144(i,n)
		var title:String=TITLES[i]
		if i==3 and side>=0:title=["Запертый приказ","Подписи беглецов"][side]
		if i==2 and n in [3,6]:title="Закрытый засов"
		l.sites[key]={"key":key,"node":part,"title":title,"pos":points[i],"state":n}

static func route(l)->String:
	if not in_room(l) or not l.sites.has_all(SITES):return ""
	var s=l.g.saga
	if not live(s) or s.ready() or s.witness.history.has(RECORD):return ""
	return SITES[[remembered(s),1,2,3,0,3][stage(s)]]

static func use(l,key:String):
	if not in_room(l) or not key in SITES or not l.near(key):return
	var s=l.g.saga
	if s.witness.history.has(RECORD):
		l.g.note(OUT[s.witness.history[RECORD][2]],5.)
		return
	if not live(s) or s.ready():return
	var n:=stage(s)
	var i:=SITES.find(key)
	if i==0 and n==0:n=1
	elif i==1 and n==1:n=2
	elif i==2 and n==2:n=3
	elif i==1 and n==0:n=4
	elif i==0 and n==4:n=5
	elif i==3 and n in [3,5]:
		var result:=int(n==5)
		s.witness.history[RECORD]=[REGION,"dungeon",result]
		s.witness.progress.erase(RECORD)
		s.signal_event("boss",REGION,"dungeon")
		install(l)
		l.g.trail.speech.say(l.g.trail,OUT[result],"Оркус")
		l.g.save_game()
		if s.ready():s.open()
		return
	else:
		l.g.note(hint(s),5.)
		return
	s.witness.progress[RECORD]=n
	install(l)
	var msg:=hint(s)
	l.g.note(msg,6.)
	l.g.trail.speech.say(l.g.trail,msg,"Оркус")
	l.g.save_game()

class Art extends "res://saga/jade143.gd".Art:
	func model144(i:int,n:int)->Mesh:
		rng.seed=1440+i
		match i:
			0:
				ashlar(U*.08,Vector3(.51,.11,.39),.045,STONE_GREY,STONE)
				sentry(-.12)
				if n in [5,7]:sentry(.48)
			1:
				box(0,.35,0,.63,.7,.36,BEAM,WOOD)
				box(0,.72,0,1.08,.08,.72,OAK,WOOD)
				for x:float in S:
					box(.22*x,.79,0,.42,.055,.55,IVORY,CLOTH)
					for j in 3:box(.22*x,.826,.13*j-.15,.27,.013,.024,IRON,METAL)
				if n>=2:jewel(.29,.85,.16,.081,ROSE)
			2:
				band(0,0,.03,.64,.19,JADE,TILE,16)
				band(0,0,.22,.48,.12,BRONZE,METAL,16)
				var pivot:=start(U*.35)
				if n in [3,6]:frame=frame.rotated_local(U,PI*.5)
				box(0.,0.,0.,.16,.11,1.12,BRASS,METAL)
				jewel(0,.11,.45,.093,ROSE)
				frame=pivot
			3:
				ashlar(U*.11,Vector3(.71,.14,.4),.065,JADE,TILE)
				for x:float in S:box(.49*x,.79,0,.116,1.32,.154,BEAM,WOOD)
				box(0,1.46,0,1.31,.1,.31,JADE,TILE)
				box(0,.85,0,.88,1.07,.08,IVORY,CLOTH)
				if n==6:
					box(0,.88,.12,1.24,.15,.13,BRONZE,METAL)
					jewel(0,.88,.22,.156,BRASS)
				elif n==7:
					for j in 3:
						box(-.06,.53+.3*j,.061,.41,.068,.035,IRON,METAL)
						jewel(.25,.53+.3*j,.081,.083,ROSE)
		return finish()
