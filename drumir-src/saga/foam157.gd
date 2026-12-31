extends RefCounted

const ID:=157
const REGION:=10
const KEY:=629
const SITES:=["foam157_gate","foam157_tub","foam157_leak","foam157_pool"]
const OFFSETS:=[Vector2(0,-15),Vector2(7.5,-15),Vector2(-7.5,-15),Vector2(0,-7)]
const AFTER:=[
	"Глина держит. У подпорок сухо, а русло скрыто.",
	"Пена вышла у сброса. Под подпорками бежит ручей."
]
const CLAY:=1
const FLOW:=2
const NET:=3
const CAUGHT:=4
const SEALED:=5
const FOUND:=6
const TRAVEL:=5.
const WINDOW:=3.

static func valid(n:int)->bool:return n>=0 and n<=CAUGHT
static func stage(s)->int:return s.witness.progress.get(KEY,0)
static func applies(s)->bool:return s.current()==ID and s.tracing
static func live(s)->bool:
	return applies(s) and s.active and not s.receipt and not s.ready() and not s.witness.history.has(KEY)

static func hint(s)->String:
	match stage(s):
		CLAY:return "Обойди струю с севера. Замажь течь слева."
		FLOW:return "Беги на юг к сбросу. Опусти сачок до ухода пены."
		NET:return "Держи сачок у сброса. Дождись белой пены."
		CAUGHT:return "Подними сачок и покажи Ауле белую пену."
	return "На севере открой затвор или возьми глину справа."

static func target(w)->Vector2:
	var n:=stage(w.g.saga)
	var c:Vector2=w.center(REGION)
	if n==CLAY:
		# The straight crossing through the gate washes the patch away.
		var p:Vector2=w.pos()-c
		if p.x>1.6 and p.y>-17.:return c+Vector2(0,-18)
		return c+OFFSETS[2]
	return c+OFFSETS[3 if n>=FLOW else 0]

static func install(w,k:Vector2i,c:Vector2):
	for j in SITES.size():
		w.spawn_site(k,{"key":SITES[j],"kind":"foam157","title":"Белая пена","pos":c+OFFSETS[j],"job":j})

static func visible(s,_item:Dictionary)->bool:return live(s) or s.witness.history.has(KEY)

static func create(w,item:Dictionary,holder:Node3D):
	var mark:=MeshInstance3D.new()
	mark.name="Channel"
	mark.material_override=w.places._material
	mark.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(mark)
	if item.job==0:
		var crest:=MeshInstance3D.new()
		crest.name="Crest"
		crest.material_override=mark.material_override
		crest.cast_shadow=mark.cast_shadow
		crest.mesh=Art.new().foam()
		crest.visible=false
		holder.add_child(crest)
		item.crest=crest

static func refresh(s,item:Dictionary):
	var n:int=SEALED+s.witness.history[KEY][2] if s.witness.history.has(KEY) else stage(s)
	if item.get("foam_state",-1)==n:return
	item.foam_state=n
	var j:int=item.job
	if n==SEALED:item.title=["Затвор","Кадка","Сухие подпорки","Сухой сброс"][j]
	elif n==FOUND:item.title=["Отвод","Кадка","Течь","Скрытое русло"][j]
	else:
		item.title=["Пустить пену","Взять глину","Заделать течь","Сброс"][j]
		if j==0 and n>=FLOW:item.title="Закрыть затвор"
		if j==1 and n==CLAY:item.title="Вернуть глину"
		if j==3 and n>=FLOW:item.title=["Опустить сачок","Держать сачок","Поднять сачок"][n-FLOW]
	if j==0:item.crest.visible=n in [FLOW,NET]
	item.node.get_node("Channel").mesh=Art.new().model(j,n)

static func _change(w,n:int,line:=""):
	var s=w.g.saga
	if n:s.witness.progress[KEY]=n
	else:s.witness.progress.erase(KEY)
	if w.objs.has(SITES[0]):
		var gate:Dictionary=w.objs[SITES[0]]
		if n==FLOW:
			gate.opened=w.travel_time
			gate.crest.position=Vector3.ZERO
		elif n!=NET:gate.erase("opened")
	w.refresh()
	w.g.note(hint(s) if line.is_empty() else line,5.)
	w.g.save_game()

# The valve releases one pulse. Reloading a moving pulse replays its run,
# while a full net or completed repair stays in place after a transfer.
static func tick(w,p:Vector2):
	var s=w.g.saga
	var n:=stage(s)
	if not n or not live(s) or w.g.page!="":return
	var q:Vector2=p-w.center(REGION)
	if n==CLAY:
		if q.distance_to(OFFSETS[0])<1.4:_change(w,0,"Струя смыла глину. Обойди затвор с севера.")
		return
	if n==CAUGHT:return
	if not w.objs.has(SITES[0]):
		_change(w,0,"Пена ушла. Вернись к затвору.")
		return
	var gate:Dictionary=w.objs[SITES[0]]
	if not gate.has("opened"):gate.opened=w.travel_time
	var age:float=w.travel_time-gate.opened
	gate.crest.position.z=minf(1.,age/TRAVEL)*(OFFSETS[3].y-OFFSETS[0].y)
	if n==NET and q.distance_to(OFFSETS[3])>w.DIST:
		_change(w,0,"Сачок упал. Открой затвор ещё раз.")
	elif n==NET and age>=TRAVEL:
		_change(w,CAUGHT)
		w.g.ring(w.center(REGION)+OFFSETS[3],1.2,Color("bbfaff"),.8)
	elif age>TRAVEL+WINDOW:_change(w,0,"Пена ушла под камни. Снова открой затвор.")

static func use(w,item:Dictionary):
	var s=w.g.saga
	if s.witness.history.has(KEY):
		w.g.note(AFTER[s.witness.history[KEY][2]],5.)
		return
	if not live(s):return
	var n:=stage(s)
	match item.job:
		0:
			_change(w,FLOW if n<FLOW else 0)
			w.g.sound.play("heavy")
			return
		1:
			_change(w,0 if n==CLAY else CLAY)
			return
		2:
			if n!=CLAY:
				w.g.note("Течь у балки. Возьми глину у восточной кадки.",5.)
				return
		3:
			if n==FLOW:
				_change(w,NET)
				return
			if n!=CAUGHT:
				w.g.note(hint(s),5.)
				return
		_:return
	var side:=int(item.job==3)
	s.witness.progress.erase(KEY)
	s.witness.history[KEY]=[REGION,"city",side]
	s.signal_event("gather",REGION,"foam157")
	w.g.note(AFTER[side],6.)
	w.g.trail.speech.say(w.g.trail,AFTER[side],"Ауле")
	w.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	const MUD:=Color("c7582f")
	const SURF:=Color("f6ffff")
	const STREAM:=Color("34c6d2")

	func bubbles(at:Vector3):
		for i in 9:
			var p:=at+X*rng.randf_range(-.25,.25)+Z*rng.randf_range(-.23,.23)
			stone(p,Vector3(.17,.09,.13)*rng.randf_range(.6,1.22),SURF,STONE,6)

	func foam()->Mesh:
		rng.seed=157
		bubbles(U*.205)
		bubbles(U*.18-Z*.42)
		return finish()

	func model(j:int,n:int)->Mesh:
		rng.seed=1570+j
		var open:=n in [FLOW,NET,CAUGHT,FOUND]
		match j:
			0:
				# Small gaps in the limestone slabs reveal the buried channel.
				box(0.,.062,4.,.69,.12,8.,STREAM if open else BEAM)
				for i in 7:
					var p:=Z*(i+1)
					for d:float in S:ashlar(p+X*.43*d+U*.08,Vector3(.11,.105,.45),.045,IVORY,STONE)
					if i%2:ashlar(p+U*.34,Vector3(.57,.072,.31),.045,IVORY,STONE)
				stone(U*.06,Vector3(1.4,.11,1.32),STREAM,STONE,13)
				for d:float in S:
					box(.6*d,.8,0.,.18,1.6,.23,BEAM,WOOD)
					band(.6*d,0.,1.35,.15,.16,BRASS,METAL,8)
				for i in 3:box(0.,.24+.22*i+(.65 if open else 0.),0.,1.05,.211,.15,OAK,WOOD)
				box(0.,1.59,0.,1.61,.16,.29,BRONZE,METAL)
				rod(U*(1.18 if open else .53),U*1.99,.06,IRON,METAL,8)
				rod(U*1.96-X*.33,U*1.96+X*.33,.08,BRASS,METAL,8)
				bubbles(U*.22+Z*.56)
			1:
				band(0.,0.,.36,.67,.69,OAK,WOOD,15)
				for h in [.15,.6]:band(0.,0.,h,.695,.1,IRON,METAL,15)
				stone(U*.7,Vector3(.61,.08,.61),MUD,STONE,11)
				if n not in [CLAY,SEALED]:stone(U*.89,Vector3(.39,.24,.36),MUD,STONE,9)
				rod(U*.63-X*.39,U*1.45-X*.66,.058,BEAM,WOOD,6)
			2:
				for d:float in S:
					var post:=X*.75*d
					rod(post,post+U*1.7,.13,BEAM,WOOD,7)
					rod(post+U*.91,post*.35+U*1.59,.075,OAK,WOOD,6)
				box(0.,1.67,0.,2.,.19,.33,OAK,WOOD)
				for i in 3:ashlar(U*(.2+i*.39),Vector3(.65,.195,.31),.05,IVORY,STONE)
				if n==SEALED:stone(U*.62+Z*.32,Vector3(.51,.38,.16),MUD,STONE,11)
				else:
					rod(U*.7+Z*.3,U*.19+Z*.72,.107,STREAM,STONE,8,.16)
					stone(U*.07+Z*.75,Vector3(.8,.12,.52),STREAM,STONE,12)
					bubbles(U*.19+Z*.72)
			3:
				stone(U*.06,Vector3(1.07,.11,.84),STREAM if open else BEAM,STONE,14)
				for i in 10:
					var p:=X.rotated(U,i*TAU/10.)*Vector3(1.,0.,.81)
					stone(p+U*.1,Vector3(.28,.21,.26),IVORY,STONE,8)
				var hub:=U*(.22 if n==NET else .87)+X*(0. if n in [NET,CAUGHT] else .57)
				# A fork in the bank supports the long net at either height.
				var rest:=X*1.21+U*1.02
				rod(X*rest.x,rest,.06,BEAM,WOOD,7)
				for d:float in S:rod(rest-U*.1,rest+Z*.1*d+U*.08,.028,BRASS,METAL,5)
				rod(hub,hub+hub.direction_to(rest)*1.62,.049,OAK,WOOD,7)
				for i in 10:
					var rim:=hub+X.rotated(U,i*TAU/10.)*.37
					rod(rim,hub+X.rotated(U,(i+1)*TAU/10.)*.37,.032,BRASS,METAL,5)
					rod(rim,hub-U*.33,.018,IVORY,CLOTH,4)
				if n in [CAUGHT,FOUND]:bubbles(hub)
				if n==FOUND:bubbles(U*.17)
		return finish()
