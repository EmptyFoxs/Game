extends RefCounted

const ID:=98
const REGION:=17
const KEY:=393
const SITES:=["courier98_linen","courier98_leather"]
const NAMES:=["Мягкий лён у навеса","Кожаная обвязка у дороги"]
const LABELS:=["Перевязь фамилиара","Карман для донесений"]
const CLUES:=[
	"Лён не режет лапку. Под навесом можно перевязать её, прежде чем посылать гонца.",
	"Кожаный клапан держит письмо даже в полёте. Край надо прошить, иначе за него зацепится лента."
]
const REPORT:=[
	"Дракончик вернулся с мягкой перевязью. Оркус оставил запас льна возле навеса.",
	"Донесения дошли сухими. На стойке у дороги висит образец потайного кармана."
]

static func tracing(s)->bool:
	return s.current()==ID and s.active and s.tracing and not s.receipt

static func mask(s)->int:
	return s.witness.progress.get(KEY,0)&3

static func install(l):
	if l.region!=REGION or l.kind!="city" or not l.sites.has("landmark"):return
	var s=l.g.saga
	var picked:int=s.witness.history.get(KEY,[REGION,"city",-1])[2]
	var working:=tracing(s)
	var taken:Array[Vector2]=[]
	for i in SITES.size():
		var key:String=SITES[i]
		var state:=2 if picked==i else (int(bool(mask(s)&(1<<i))) if working else -1)
		var at:=Vector2.INF
		if l.sites.has(key):
			var old:Dictionary=l.sites[key]
			at=old.pos
			if old.state==state:
				taken.append(at)
				continue
			if l.target==key:l.stop()
			old.node.queue_free()
			l.sites.erase(key)
		if state<0:continue
		if not at.is_finite():at=s.witness.Palms80.place(l,l.sites.landmark.pos,2*i+1,taken,SITES)
		taken.append(at)
		var node:=MeshInstance3D.new()
		node.name=key
		node.mesh=Art.new().sewing(i,state)
		node.position=Vector3(at.x,0.,at.y)
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		l.sites[key]={"key":key,"title":LABELS[i] if state==2 else NAMES[i],"pos":at,"node":node,"state":state}

static func route(l)->String:
	for k in SITES:
		if l.sites.has(k) and l.sites[k].state==0:return k
	return SITES[0]

static func use(l,key:String)->bool:
	var i:=SITES.find(key)
	if i<0 or not l.sites.has(key):return false
	var s=l.g.saga
	if l.sites[key].state==2:
		l.g.note(REPORT[i],6.)
	elif tracing(s):
		var old:=mask(s)
		var bit:=1<<i
		if not old&bit:
			s.witness.progress[KEY]=old|bit
			s.signal_event("gather",REGION,key)
			install(l)
		l.g.note(CLUES[i],6.)
		l.g.trail.speech.say(l.g.trail,CLUES[i],"Оркус")
	return true

static func finish(s):
	s.witness.history[KEY]=[REGION,"city",s.decision]
	s.witness.progress.erase(KEY)

class Art extends "res://craft24/geometry.gd":
	func sewing(side:int,stage:int)->Mesh:
		rng.seed=985+side
		for x:float in [-.5,.5]:
			rod(Vector3(x,.03,-.08),Vector3(x,.69,-.02),.079,OAK,WOOD,10)
		ashlar(Vector3(0.,.66,0.),Vector3(1.28,.18,.69),.057,BEAM,WOOD)
		var color:=IVORY if side==0 else Color("976952")
		box(-.16,.779,.066,.56,.071,.42,color,CLOTH)
		for j in 5:
			rod(Vector3(-.42+.11*j,.816,-.135),Vector3(-.38+.11*j,.817,-.051),.014,BEAM,CLOTH,6)
		if stage==2:
			var roll:=Vector3(.30,.848,.154)
			if side==0:
				rod(roll-Vector3.RIGHT*.19,roll+Vector3.RIGHT*.19,.091,IVORY,CLOTH,12)
				jewel(roll.x,roll.y+.07,roll.z,.065,Color("91b78e"),CLOTH)
			else:
				ashlar(roll,Vector3(.34,.13,.23),.035,color,CLOTH)
				jewel(roll.x,.936,roll.z,.067,BRASS,METAL)
		return finish()
