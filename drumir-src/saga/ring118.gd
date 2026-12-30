extends RefCounted

const ID:=118
const REGION:=30
const RECORD:=472
const INSPECT:="ring118_cradle"
const SILVER:=Color("b4bec5")
const RELAYS:=["ring118_wall","ring118_wire"]
const TITLES:=["Отражатель у стены","Караульная жила"]
const ORDER:=[
	"Северная створка открыта. Приложи кольцо к отражателю: жила ещё несёт чужой гул.",
	"Западный дозор держит проушины. Замкни караульную жилу: отражатель смотрит в пустую створку."
]
const AFTER:=[
	"Створка вернула слова Лаита. Тавор услышал голос со стороны пустого северного хода.",
	"Дозор передал слова Лаита по жиле. Отражатель остался тёмным, и Тавор не увидел раму."
]

static func live(s)->bool:
	return s.active and s.current()==ID and not s.tracing and not s.oath and not s.scout and not s.receipt

static func direction(s)->int:
	return s.witness.history.get(s.witness.Exit117.LATCH,[15,"dungeon",0])[2]

static func available(l)->bool:
	return l.active and l.kind=="dungeon" and l.region==REGION and not l.vault and not l.annex and l.level==l.hollows.floors(REGION)-1 and l.done("boss")

static func positions(l)->Array[Vector2]:
	var result:Array[Vector2]=[]
	for origin:Vector2 in [l.sites.get("boss",{"pos":l.data.start}).pos,l.data.start]:
		for radius:float in [2.7,4.1,5.5]:
			for j in 12:
				var point:=origin+Vector2.RIGHT.rotated(j*TAU/12.)*radius
				if not l.valid(point,.68) or l.nav.plan(l.data.start,point).is_empty():continue
				var clear:=true
				for item in l.sites.values():
					if point.distance_squared_to(item.pos)<4.84:clear=false
				for used in result:
					if point.distance_squared_to(used)<9.:clear=false
				if clear:result.append(point)
				if result.size()==3:return result
	return result

static func install(l):
	if not available(l):return
	var s=l.g.saga
	var answer:int=s.witness.history.get(RECORD,[REGION,"dungeon",-1])[2]
	if answer<0 and (not live(s) or s.ready()):return
	var keys:Array=[INSPECT]+RELAYS
	var points:Array[Vector2]=[]
	for key in keys:
		if not l.sites.has(key):continue
		if l.sites[key].answer==answer:return
		points.append(l.sites[key].pos)
		l.sites[key].node.queue_free()
		l.sites.erase(key)
	if points.size()!=3:points=positions(l)
	if points.size()<3:return
	for i in 3:
		var node:=MeshInstance3D.new()
		node.name=keys[i]
		node.mesh=Art.new().station(i,answer==i-1 and answer>=0)
		node.material_override=l.hollows._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.position=Vector3(points[i].x,0.,points[i].y)
		l.root.add_child(node)
		l.sites[keys[i]]={"key":keys[i],"node":node,"pos":points[i],"title":"Гнездо кольца" if i==0 else TITLES[i-1],"answer":answer}

static func route(l)->String:
	if not available(l) or not live(l.g.saga) or not l.sites.has(INSPECT):return ""
	var s=l.g.saga
	return RELAYS[direction(s)] if s.witness.progress.get(RECORD,0)>1 else INSPECT

static func use(l,key:String):
	if not l.near(key) or not available(l):return
	var s=l.g.saga
	if s.witness.history.has(RECORD):
		l.g.note(AFTER[s.witness.history[RECORD][2]],5.)
		return
	if not live(s) or s.ready():return
	var side:=direction(s)
	if key==INSPECT:
		s.witness.progress[RECORD]=2
		l.g.note(ORDER[side] if s.witness.history.has(s.witness.Exit117.LATCH) else "В гнезде дрожит серебряная стрелка. Она указывает на отражатель у стены.",6.)
		l.g.save_game()
		return
	if s.witness.progress.get(RECORD,0)<2:
		l.g.note("Прежде чем замыкать связь, проверь кольцо в гнезде.",5.)
		return
	if key!=RELAYS[side]:
		l.g.note("Ответа нет. Сверь направление по стрелке на гнезде.",5.)
		return
	s.witness.history[RECORD]=[REGION,"dungeon",side]
	s.witness.progress.erase(RECORD)
	s.signal_event("boss",REGION,"dungeon")
	l.g.trail.speech.say(l.g.trail,AFTER[side],"Лаит")
	l.g.note(AFTER[side],5.)
	install(l)
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func station(form:int,linked:bool)->Mesh:
		rng.seed=1180+form
		ashlar(Vector3(0.,.18,0.),Vector3(.63,.24,.50),.046,STONE_GREY,STONE)
		for x:float in [-.28,.28]:rod(Vector3(x,.25,-.12),Vector3(x,.81,.04),.052,IRON,METAL,8)
		var glow:=Color("78c3cb") if linked else IRON
		if form==0:
			for i in 10:
				var angle:=i*TAU/10.
				band(cos(angle)*.21,.90,sin(angle)*.21,.062,.064,SILVER,METAL,8)
		elif form==1:
			ashlar(Vector3(0.,.74,.06),Vector3(.53,.39,.10),.074,glow,METAL)
			box(0.,.73,.12,.22,.10,.022,SILVER,METAL)
		else:
			for i in 7:band(-.25+i*.083,.70+sin(i*.45)*.15,.10,.075,.039,glow,METAL,8)
		if linked:stone(Vector3(0.,1.01,.06),Vector3(.104,.16,.104),glow,METAL,8)
		return finish()
