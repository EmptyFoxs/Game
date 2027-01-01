extends RefCounted

const KEY:=722
const AFTER:=["Дозор отвёл обе семьи к переправе. Эрик вычеркнул их из списка пропавших.","Поворотное зеркало маяка направлено на отмель. Лодки видят безопасный створ."]

static func live(s)->bool:
	return s.active and s.current()==180 and s.oath and not s.tracing and not s.receipt and not s.ready() and not s.witness.history.has(KEY)

static func hint(s)->String:
	var n:int=s.witness.progress.get(KEY,0)
	if s.promise(180):
		return ["У памятника найди оправу старого маяка.","Узнай у стражника, с какой стороны видна отмель.","Вернись к памятнику. Настрой зеркало по метке стражника."][mini(2,n)]
	return ["Сверь с Эриком список семей у переправы.","Разыщи жителя и дозорного в любом порядке.","Дозор готов. Найди жителя с детьми.","Семья собралась. Позови дозорного."][n]

static func route(l)->String:
	var s=l.g.saga
	if not live(s):return ""
	if l.kind!="city":return "exit"
	var n:int=s.witness.progress.get(KEY,0)
	if s.promise(180):return "guard2" if n==1 else "landmark"
	return ["companion","guard1","citizen1","guard1"][n]

static func use(l,key:String)->bool:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=22 or l.kind!="city" or l.g.hp<=0. or not l.near(key):return false
	var side:int=s.promise(180)
	var n:int=s.witness.progress.get(KEY,0)
	if side:
		if key!=route(l):return false
		n+=1
	elif not n:
		if key!="companion":return false
		n=1
	elif (key=="guard1" and n!=2) or (key=="citizen1" and n!=3):
		n=(2 if key=="guard1" else 3) if n==1 else 4
	else:return false
	if n<(3 if side else 4):
		s.witness.progress[KEY]=n
		l.g.note(hint(s),6.)
	else:
		s.witness.progress.erase(KEY)
		s.witness.history[KEY]=[22,"city",side]
		install(l)
		s.signal_event("landmark" if side else "meet",22,"" if side else s.speaker())
		l.g.note(AFTER[side],6.)
		l.g.trail.speech.say(l.g.trail,AFTER[side],"Эрик")
	l.g.save_game()
	if s.ready():s.open()
	return true

# An actual keepsake on the square. It has no collision or independent
# action, so later quests can still use the monument and both patrols.
static func install(l):
	if not l.active or l.kind!="city" or l.region!=22 or not l.sites.has("landmark"):return
	var record=l.g.saga.witness.history.get(KEY)
	if record==null or l.root.has_node("Crossing180"):return
	var side:int=record[2]
	var node:=MeshInstance3D.new()
	node.name="Crossing180"
	node.mesh=Art.new().build(side)
	node.material_override=l.streets._material._material
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position=Vector3(.82,0.,1.15)
	l.root.add_child(node)
	l.sites.landmark.say=AFTER[side]
	if not side and l.sites.has("guard1"):l.sites.guard1.say=AFTER[0]

class Art extends "res://craft24/geometry.gd":
	func build(side:int)->Mesh:
		rng.seed=722
		if side:
			band(0.,0.,.02,.32,.19,IRON,METAL)
			rod(.12*U,1.55*U,.064,BRASS,METAL,8)
			for i in 7:
				var y:=float(i-3)*.114
				var w:=sqrt(.181-y*y)
				rod(U*(1.56+y)-w*X,U*(1.56+y)+w*X,.067,WATER_BLUE,GLASS,7)
			for i in 12:
				var a:=TAU*i/12.
				jewel(.46*cos(a),1.56+.46*sin(a),.0,.085,BRASS)
		else:
			for d:float in S:box(.36*d,.73,0.,.08,1.46,.09,OAK,WOOD)
			box(0.,1.,0.,1.,.84,.10,BEAM,WOOD)
			for d:float in S:
				box(.209*d,1.,.062,.35,.58,.018,IVORY,CLOTH)
				for j in 5:box(.209*d,.82+.09*j,.077,.21,.025,.018,SOOT,WOOD)
				jewel(.209*d,1.245,.081,.051,ROSE)
		return finish()
