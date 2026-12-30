extends RefCounted

const ID:=139
const REGION:=18
const KEY:=557
const SITES:=["slope139_fill","slope139_gate","slope139_frame"]
const POSITIONS:=[Vector2(-13.,9.),Vector2(13.,9.),Vector2(0.,12.)]
const AFTER:=["Настил выдержал. Раненых выносят под стеной.", "Осадная башня завязла в осыпи. Под стеной остались только следы полозьев."]
const TITLES:=["Взять связку жердей","Затвор водосброса","Три пустоты в насыпи"]
enum {EMPTY, CARRY, LEFT, RIGHT, DRAIN, FLOW}

static func tracing(s)->bool:
	return s.current()==ID and s.active and s.tracing and not s.receipt and not s.ready()

static func stage(s)->int:
	return s.witness.progress.get(KEY,EMPTY)

static func guide(s)->int:
	match stage(s):
		CARRY,LEFT,RIGHT,FLOW:return 2
		DRAIN:return 1
	return 2 if s.answers.size()>138 and s.answers[138]==1 else 0

static func target(w)->Vector2:
	var s=w.g.saga
	var at:Vector2=w.center(REGION)+POSITIONS[guide(s)]
	match stage(s):
		CARRY,RIGHT:at.x-=1.64
		LEFT:at.x+=1.64
	return at

static func hint(s)->String:
	match stage(s):
		CARRY:return "Подойди к провалу сбоку. Закрепи жерди с двух разных краёв."
		LEFT:return "Левый край держит. Обойди настил и закрепи правый."
		RIGHT:return "Правый край держит. Обойди настил и закрепи левый."
		DRAIN:return "Канава открыта. У восточного затвора пусти воду под насыпь."
		FLOW:return "Вода подмыла основание. Выбей среднюю стойку у провала."
	return "На западе возьми жерди для настила или открой канаву у провала и пусти воду с востока."

static func anchors(w,k:Vector2i,center:Vector2,spots:Array,objects:Array):
	if k!=w.data.CELLS[REGION]:return
	for i in SITES.size():
		spots.append(POSITIONS[i])
		objects.append({"key":SITES[i],"kind":"slope139","title":TITLES[i],"pos":center+POSITIONS[i],"job":i})

static func visible(s,item:Dictionary)->bool:
	return tracing(s) or (item.job==2 and s.witness.history.has(KEY))

static func create(w,item:Dictionary,holder:Node3D):
	var prop:=MeshInstance3D.new()
	prop.name="BankWorks"
	prop.material_override=w.scenery._style(false)
	prop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(prop)

static func refresh(s,item:Dictionary):
	var tag:int=6+s.witness.history[KEY][2] if s.witness.history.has(KEY) else stage(s)
	if item.get("slope_stage",-1)==tag:return
	item.slope_stage=tag
	item.title=TITLES[item.job]
	if item.job==0 and tag in [CARRY,LEFT,RIGHT]:item.title="Вернуть жерди"
	if item.job==1 and tag==DRAIN:item.title="Открыть затвор"
	if item.job==2:
		item.title=["Прочистить канаву","Закрепить жерди","Закрепить справа","Закрепить слева","Осмотреть канаву","Выбить стойку","Настил носильщиков","Смытый откос"][tag]
	item.node.get_node("BankWorks").mesh=Art.new().model(item.job,tag)

static func settle(s,result:int):
	s.witness.history[KEY]=[REGION,"city",result]
	s.witness.progress.erase(KEY)
	s.signal_event("gather",REGION,SITES[2])
	s.g.trail.speech.say(s.g.trail,AFTER[result],"Дурин")
	if s.ready():s.open()
	s.g.save_game()

static func use(w,item:Dictionary):
	var s=w.g.saga
	if not tracing(s):
		if visible(s,item):w.g.note(AFTER[s.witness.history[KEY][2]],6.)
		return
	var current:=stage(s)
	var change:=current
	var note:=""
	match item.job:
		0:
			if current==FLOW:note="Поток снесёт жерди. Выбей среднюю стойку у провала."
			elif current in [CARRY,LEFT,RIGHT]:change=EMPTY
			else:change=CARRY
		1:
			if current==DRAIN:change=FLOW
			elif current==FLOW:note=hint(s)
			elif current==EMPTY:note="Вода хлынет на носилки. Сначала расчисти канаву у провала."
			else:note="Чтобы пустить воду, верни жерди и расчисти канаву."
		2:
			if current==FLOW:
				settle(s,1)
				return
			if current in [CARRY,LEFT,RIGHT]:
				# Physical position matters. Repeated taps at one end cannot
				# drive the opposite set of stakes, even after reloading.
				var dx:float=w.pos().x-item.pos.x
				if absf(dx)<.43:note="Здесь пустота под ногами. Сместись к краю настила."
				else:
					var edge:=LEFT if dx<0. else RIGHT
					if current==CARRY:change=edge
					elif edge!=current:
						settle(s,0)
						return
			else:change=DRAIN
	if change!=current:
		s.witness.progress[KEY]=change
		w.g.save_game()
	w.g.note(hint(s) if note.is_empty() else note,6.)

class Art extends "res://craft24/geometry.gd":
	func model(job:int,tag:int)->Mesh:
		rng.seed=1390+job
		if job==0:
			for z:float in [-.48,.48]:
				box(0.,.17,z,1.05,.26,.18,BEAM,WOOD)
				for x:float in [-.55,.55]:rod(Vector3(x,0.,z),Vector3(x,.88,z),.065,OAK,WOOD,6)
			for i in (2 if tag in [CARRY,LEFT,RIGHT] else 7):
				var x:=-.33+.22*(i%4)
				var h:=.40+floorf(i*.25)*.21
				rod(Vector3(x,h,-.85),Vector3(x,h,.85),.109,vary(OAK),WOOD,7)
		elif job==1:
			for x:float in [-.62,.62]:
				ashlar(Vector3(x,.52,0.),Vector3(.135,.62,.44),.042,STONE_GREY,STONE)
				box(x,1.24,0.,.145,.53,.18,BEAM,WOOD)
			box(0.,1.43,0.,1.63,.18,.22,OAK,WOOD)
			for i in 5:box(-.4+.2*i,.45+(.43 if tag==FLOW else 0.),0.,.195,.91,.14,vary(OAK),WOOD)
			rod(Vector3(0.,1.42,.09),Vector3(0.,1.42,.34),.097,BRASS,METAL,8)
			for i in 4:
				var p:=Vector3(0.,1.42,.32)
				rod(p,p+Vector3(.38,0.,0.).rotated(Z,PI*.5*i+.42),.038,BRONZE,METAL,6)
			box(0.,.07,.27,.91,.11,1.06,WATER_BLUE if tag==FLOW else DARK,WATER)
		else:
			for i in 3:
				var x:=-.56+.56*i
				stone(Vector3(x,.04,0.),Vector3(.32,.08,.51),DARK,STONE,7)
				stone(Vector3(x,.14,-.43),Vector3(.31,.24,.21),vary(STONE_GREY),STONE,6)
				if tag==7 or (i==1 and tag in [DRAIN,FLOW]):
					box(x,.13,.14,.33,.06,1.08,WATER_BLUE if tag!=DRAIN else BEAM,WATER if tag!=DRAIN else WOOD)
			if tag==7:
				rod(Vector3(-.72,.23,-.33),Vector3(.46,.19,.57),.086,BEAM,WOOD,7)
				rod(Vector3(.68,.16,.34),Vector3(.29,.64,-.52),.067,OAK,WOOD,7)
			else:
				for x:float in [-.85,.85]:
					var driven:=tag==6 or (tag==LEFT and x<0) or (tag==RIGHT and x>0)
					for z:float in [-.38,.38]:
						var y:=.61 if driven else .91
						rod(Vector3(x,0.,z),Vector3(x,y,z),.092,OAK,WOOD,7)
						band(x,z,y-.08,.102,.069,BRASS if driven else IRON,METAL,7)
				if tag in [LEFT,RIGHT,6]:
					for i in 5:
						var p:=Vector3(-.84,.46+(.22 if tag==RIGHT else 0.),-.34+.17*i)
						var q:=Vector3(.84,.46+(.22 if tag==LEFT else 0.),p.z)
						rod(p,q,.091,vary(OAK),WOOD,7)
				else:box(0.,.54,-.22,.16,1.12,.17,BEAM,WOOD)
		return finish()
