extends RefCounted

const ID:=130
const REGION:=13
const RECORD:=520
const SITES:=["echo130_strike","echo130_return","echo130_join"]
const TITLE:=["Разведочное кольцо","Камень у стены","Опора под сводом"]
const SAMPLE:=[
	"За сводом два коротких удара. На подпоре отзывается ровный длинный звук.",
	"У дальней стены длинный звук отделён от двух коротких. Это ответ, а не новый приказ."
]
const AFTER:=[
	"Арха отбило первую часть. Длинный удар уходит к рудникам, и кузнецы узнают сигнал.",
	"У западной опоры прозвучал ответ. Приблуда слышит в нём задержку привода и идёт следом."
]

static func live(s)->bool:
	return s.active and s.current()==ID and not s.tracing and not s.oath and not s.scout and not s.receipt

static func in_room(l)->bool:
	return l.active and l.kind=="dungeon" and l.region==REGION and l.level==0 and not l.vault and not l.annex

static func install(l):
	if not in_room(l):return
	var s=l.g.saga
	var side:int=s.witness.history.get(RECORD,[REGION,"dungeon",-1])[2]
	if side<0 and (not live(s) or s.ready()):return
	var survey:Array[Vector2]=[]
	for key in SITES:
		if not l.sites.has(key):continue
		var previous:Dictionary=l.sites[key]
		if previous.side==side:return
		survey.append(previous.pos)
		previous.node.queue_free()
		l.sites.erase(key)
	if survey.size()!=3:survey=s.witness.Ring118.positions(l)
	if survey.size()!=3:return
	for i in SITES.size():
		var mark:=MeshInstance3D.new()
		mark.name=SITES[i]
		mark.mesh=Art.new().resonator(i,side)
		mark.material_override=l.hollows._material
		mark.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mark.position=Vector3(survey[i].x,0.,survey[i].y)
		l.root.add_child(mark)
		l.sites[SITES[i]]={"key":SITES[i],"pos":survey[i],"title":TITLE[i],"node":mark,"side":side}

static func mask(s)->int:
	return s.witness.progress.get(RECORD,0)&3

static func route(l)->String:
	if not in_room(l) or not live(l.g.saga) or not l.sites.has_all(SITES):return ""
	var s=l.g.saga
	var first:int=s.witness.history.get(s.witness.Bear129.LOG,[REGION,"dungeon",0])[2]
	var seen:=mask(s)
	if seen==3:return SITES[2]
	return SITES[first if not seen&(1<<first) else 1-first]

static func use(l,key:String):
	if not in_room(l) or not l.near(key):return
	var s=l.g.saga
	var i:=SITES.find(key)
	if s.witness.history.has(RECORD):
		l.g.note(AFTER[s.witness.history[RECORD][2]],5.)
	elif live(s) and not s.ready() and i>=0:
		if i<2:
			var bit:=1<<i
			s.witness.progress[RECORD]=mask(s)|bit
			l.g.note(SAMPLE[i],5.)
			l.g.trail.speech.say(l.g.trail,SAMPLE[i],"Гумунгус")
			l.g.save_game()
		elif mask(s)!=3:l.g.note("Сначала сравни стук у обоих камней.",5.)
		else:
			var side:int=s.witness.history.get(s.witness.Bear129.LOG,[REGION,"dungeon",0])[2]
			s.witness.history[RECORD]=[REGION,"dungeon",side]
			s.witness.progress.erase(RECORD)
			s.signal_event("dungeon",REGION,"0")
			l.g.trail.speech.say(l.g.trail,AFTER[side],"Гумунгус")
			install(l)
			if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func resonator(form:int,side:int)->Mesh:
		rng.seed=1300+form
		ashlar(Vector3(0.,.18,0.),Vector3(.58,.23,.42),.046,STONE_GREY,STONE)
		stone(Vector3(.05,.45,-.13),Vector3(.39,.29,.25),Color("8a846f"),STONE,11)
		for j in form+1:
			var x:=-.32+j*.237
			band(x,.11,.56,.097,.069,BRASS if side>=0 else IRON,METAL,9)
		return finish()
