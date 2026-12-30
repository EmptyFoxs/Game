extends RefCounted

const ID:=128
const REGION:=13
const RECORD:=512
const SITES:=["vein128_ice","vein128_copper"]
const POSITIONS:=[Vector2(-10.,16.),Vector2(10.2,14.9)]
const TITLES:=["Холодная жила под известняком","Медная жила у россыпи"]
const FOLLOW:=["Аналитик вывел след к холодной жиле. Зверь за перегородкой ещё слышит шаги у северной стены.","Медь отозвалась из боковой штольни. Гумунгус держится у скобы, повёрнутой к старому выходу."]
const CLUES:=[
	"На холодной жиле иней лежит под пеплом. Соль сохранилась ниже ледяной кромки.",
	"Медь осталась под солью. На сколе есть непрерывный след переносного круга."
]
static func applies(s)->bool:
	return s.current()==ID and not s.tracing and not s.oath and not s.scout

static func live(s)->bool:
	return applies(s) and s.active and not s.receipt and not s.ready()

static func mask(s)->int:
	return s.witness.progress.get(RECORD,0)&3

static func next(s)->int:
	var preferred:int=s.witness.history.get(s.witness.Shadow127.KEY,[31,"city",0])[2]
	return 1-preferred if mask(s)&(1<<preferred) else preferred

static func anchors(w,k:Vector2i,center:Vector2,spots:Array,objects:Array):
	if k!=w.data.CELLS[REGION]:return
	for i in SITES.size():
		spots.append(POSITIONS[i])
		objects.append({"key":SITES[i],"kind":"vein128","title":TITLES[i],"pos":center+POSITIONS[i],"job":i})

static func visible(s,item:Dictionary)->bool:
	return live(s) or s.witness.history.get(RECORD,[REGION,"city",-1])[2]==item.job

static func create(w,item:Dictionary,holder:Node3D):
	var marker:=MeshInstance3D.new()
	marker.mesh=Art.new().vein(item.job)
	marker.material_override=w.scenery._style(false)
	marker.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(marker)

static func use(w,item:Dictionary):
	var s=w.g.saga
	var part:int=item.job
	if not live(s):
		if visible(s,item):w.g.note(CLUES[part],5.)
		return
	var bit:=1<<part
	w.g.note(CLUES[part],5.)
	if mask(s)&bit:return
	s.witness.progress[RECORD]=mask(s)|bit
	w.g.trail.speech.say(w.g.trail,CLUES[part],"Аналитик")
	var both:=mask(s)==3
	if both:s.witness.history[RECORD]=[REGION,"city",part]
	s.signal_event("gather",REGION,item.key)
	if both and s.ready():s.open()
	s.g.save_game()

class Art extends "res://craft24/geometry.gd":
	func vein(part:int)->Mesh:
		rng.seed=1280+part
		stone(Vector3(0.,.25,0.),Vector3(.68,.41,.52),Color("888681"),STONE,12)
		for j in 7:
			var x:=-.44+j*.147
			rod(Vector3(x,.35,-.22),Vector3(x+.28,.53,.14),.032,Color("9cbfd3") if part==0 else Color("9f6944"),STONE,7)
		return finish()
