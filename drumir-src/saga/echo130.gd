extends RefCounted

const ID:=130
const REGION:=13
const RECORD:=520
const WATCH:=521
const FIT:=261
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

const WATCH_AFTER:=[
	"На часах закрепили кольцо. Оно отзывается дважды, и шахтёры теперь слышат верный путь.",
	"Сдвиг записали на крышке тайника. Приблуда сверит его с ответом привода."
]

static func clock(f,s,a:Array,cmd:String):
	f.notice=""
	match cmd:
		"clock130":a[1]|=1
		"beat130":a[1]|=2
		"signal130","log130":
			if a[1]!=3:f.notice="Сравни стрелки и задержку удара."
			else:
				var side:=int(cmd=="log130")
				s.witness.history[WATCH]=[REGION,"dungeon",side]
				f.finish(s,s.g.locals,a)
				s.g.trail.speech.say(s.g.trail,WATCH_AFTER[side],"Приблуда")
				return
		_:return
	f.work[FIT]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw_clock(f,h,s,o:Vector2,a:Array):
	var m:=o+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Два времени",m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Часы лежат в шахтном сундуке. Удар лапы и стук из глубины расходятся. Осмотри стрелки и прислушайся к задержке.",o+Vector2(43,74),575,88)
	r._paragraph(h,"Тонкая стрелка повернулась назад." if a[1]&1 else "Стрелки ещё не осмотрены.",o+Vector2(43,171),575,55)
	r._paragraph(h,"Стук слышен раньше движения. Он повторяется через два удара." if a[1]&2 else "Задержка пока не измерена.",o+Vector2(43,230),575,57)
	f.btn(h,m,0,2,"clock130","Проверить стрелки",301)
	f.btn(h,m,1,2,"beat130","Сравнить удары",301)
	f.btn(h,m,0,2,"signal130","Оставить сигнал",378)
	f.btn(h,m,1,2,"log130","Записать сдвиг",378)
	r._fit(h,f.notice,m.x,m.y+441,575,h.GOLD,h.BODY,18)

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
	func watch(state:int)->Mesh:
		rng.seed=1305
		ashlar(Vector3(0.,.16,0.),Vector3(.65,.19,.42),.046,STONE_GREY,STONE)
		stone(Vector3(0.,.47,.08),Vector3(.31,.28,.077),BRASS,METAL,17)
		for i in 12:
			var t:=i*TAU/12.
			box(cos(t)*.226,.47+sin(t)*.209,.158,.021,.024,.018,IRON,METAL)
		rod(Vector3(0.,.47,.172),Vector3(.10,.56,.17),.018,SOOT,METAL,7)
		if state==0:ring(-.31,.12,.28,.12,.13,.045,BRASS,METAL,12)
		if state==1:box(.38,.368,.12,.25,.023,.20,IVORY,CLOTH)
		return finish()

	func resonator(form:int,side:int)->Mesh:
		rng.seed=1300+form
		ashlar(Vector3(0.,.18,0.),Vector3(.58,.23,.42),.046,STONE_GREY,STONE)
		stone(Vector3(.05,.45,-.13),Vector3(.39,.29,.25),Color("8a846f"),STONE,11)
		for j in form+1:
			var x:=-.32+j*.237
			band(x,.11,.56,.097,.069,BRASS if side>=0 else IRON,METAL,9)
		return finish()
