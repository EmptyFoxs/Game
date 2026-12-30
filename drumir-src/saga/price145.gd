extends RefCounted

const ID:=145
const RECORD:=580
const REGION:=33
const SITES:=["price145_gold","price145_goose"]
const TITLES:=["Золотое перо · Заветы Мао","Гусиное перо · Дети Ночи"]
const LINES:=[
	"Золото. Гонец Сай, три медяка. Под распиской — след медного засова.",
	"Гусиное. Гонец Сай, три медяка. На полях — имена беглецов."
]
const EVIDENCE:=[
	"Приказ заперт в раме. Плати по следу засова. Пометь копию, чтобы Сай получил плату один раз.",
	"Гарнизон получил список беглецов. Плати по именам. Пометь копию, чтобы Сай получил плату один раз."
]
const AFTER:=[
	"Сай отвёз на стену бинты и воду. В общем лазарете раненых принимают без герба клана.",
	"Сай разнёс два знамени по участкам стены. Отступать велено лишь по сигналу обеих башен."
]

static func live(s)->bool:
	return s.current()==ID and s.active and not s.tracing and not s.oath and not s.scout and not s.receipt and not s.ready()

static func result(s)->int:
	return s.answers[ID] if s.answers.size()>ID and s.answers[ID] in [0,1] else -1

# Bits 0 and 1 retain each receipt. Bits 2 and 3 mark the selected copy.
# Both upper bits together record reconciliation, never the player's vow.
static func state(s)->int:return s.witness.progress.get(RECORD,0)
static func signed(s)->bool:return state(s)==15
static func original(s)->int:
	return int(s.witness.history.get(576)==[33,"dungeon",1])

static func place(l):
	if l.kind!="castle" or l.region!=REGION:return
	var s=l.g.saga
	var outcome:=result(s)
	var positions:Array[Vector2]=[]
	for i in 2:
		var key:String=SITES[i]
		var phase:=int(bool(state(s)&(1<<i))) if live(s) else (2+outcome if outcome>=0 else -1)
		var at:=Vector2.INF
		if l.sites.has(key):
			var old:Dictionary=l.sites[key]
			if phase==old.state:
				positions.append(old.pos)
				continue
			at=old.pos
			old.node.free()
			l.sites.erase(key)
		if phase<0:continue
		if not at.is_finite():at=s.witness.Palms80.place(l,l.data.start,2*i+1,positions,SITES)
		positions.append(at)
		var node:=MeshInstance3D.new()
		node.name=key
		node.position=Vector3(at.x,0.,at.y)
		node.mesh=Art.new().desk(i,phase)
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		var title:String=TITLES[i] if phase<2 else ("Общий лазарет" if phase==2 else "Сигнал со стены")
		l.sites[key]={"key":key,"title":title,"pos":at,"node":node,"state":phase}

static func look(l,key:String)->bool:
	var i:=SITES.find(key)
	if i<0 or not l.sites.has(key) or not l.near(key):return false
	var s=l.g.saga
	if result(s)>=0:l.g.note(AFTER[result(s)],6.)
	elif live(s):
		s.witness.progress[RECORD]=state(s)|(1<<i)
		l.g.note(LINES[i],6.)
		l.g.trail.speech.say(l.g.trail,LINES[i],TITLES[i])
		place(l)
		l.g.save_game()
	return true

static func next(l)->String:
	for key in SITES:
		if l.sites.has(key) and l.sites[key].state==0:return key
	return "witness34"

static func act(w,s,cmd:String):
	if not live(s):return
	w.notice=""
	if state(s)&3!=3:w.notice="Возьми обе расписки у писцов."
	elif cmd in ["gold145","goose145"]:
		w.progress[RECORD]=7 if cmd=="gold145" else 11
		s.g.save_game()
	elif cmd=="confirm145":
		if state(s) not in [7,11]:w.notice="Пометь копию одной из двух расписок."
		elif state(s)==(7 if original(s)==0 else 11):w.notice="Это подлинник. Сверь метку с приказом."
		else:
			w.progress[RECORD]=15
			s.signal_event("room",REGION,"castle")
			w.install(s.g.locals)
			s.g.trail.speech.say(s.g.trail,"Саю заплачено. А кому повезёт он наш договор?","Оркус")
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Один гонец на два клана",m.x,m.y+40,576,h.GOLD,h.TITLE,30)
	var hint:String=EVIDENCE[original(s)] if s.witness.history.has(576) else "Плати по следу засова на расписке. Вторую пометь как копию."
	r._paragraph(h,hint,p+Vector2(43,68),572,94)
	for i in 2:
		r._paragraph(h,LINES[i] if state(s)&(1<<i) else TITLES[i]+" · найди писца",p+Vector2(43,163+57*i),572,56)
	w.button(h,m,"gold145","Копия · золото",-145,308,273,state(s)==7)
	w.button(h,m,"goose145","Копия · гусиное",145,308,273,state(s)==11)
	w.button(h,m,"confirm145","Выдать три медяка",0,386,420)
	r._fit(h,w.notice,m.x,m.y+447,578,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func desk(i:int,phase:int)->Mesh:
		rng.seed=1450+i
		var cloth:=Color("8e3623") if i==0 else Color("374377")
		var pen:=Color("ffc34a") if i==0 else IVORY
		for x:float in [-.44,.44]:box(x,.41,.13,.12,.82,.49,BEAM,WOOD)
		ashlar(Vector3(0.,.85,.13),Vector3(.62,.06,.36),.035,OAK,WOOD)
		if phase<2:
			stem([Vector3(0.,.05,-.38),Vector3(0.,.84,-.38),Vector3(0.,1.24,-.35)],[.32,.19,.28],cloth,CLOTH,12)
			stone(Vector3(0.,1.48,-.31),Vector3(.17,.21,.17),Color("c68d64"),CLOTH,12,.025)
			band(0.,-.31,1.58,.20,.12,cloth,CLOTH,12)
			band(0.,-.31,1.56,.21,.035,pen,METAL,12)
			box(0.,.923,.18,.52,.021,.42,IVORY,CLOTH)
			for side:float in [-1.,1.]:
				rod(Vector3(side*.22,1.19,-.32),Vector3(side*.36,.99,.10),.095,cloth,CLOTH,8)
				stone(Vector3(side*.34,.99,.11),Vector3(.08,.07,.07),Color("c68d64"),CLOTH,8)
			stem([Vector3(.20,.94,.18),Vector3(.37,1.09,.12),Vector3(.54,1.41,.03),Vector3(.60,1.68,-.10)],[.012,.025,.085,.002],pen,CLOTH,8)
			if phase==1:band(-.16,.27,.95,.07,.035,ROSE,METAL,10)
		elif phase==2:
			for n in 3:
				var p:=Vector3(-.27,.99+n*.16,.10)
				rod(p,p+Vector3(0.,0.,.30),.11,IVORY,CLOTH,12)
			stem([Vector3(.28,.92,.19),Vector3(.28,1.18,.19),Vector3(.28,1.32,.19)],[.16,.18,.08],Color("5ba4a6"),TILE,12)
		else:
			box(-.28,1.43,.13,.06,1.06,.06,BRASS,METAL)
			box(.04,1.66,.13,.60,.51,.04,cloth,CLOTH)
			box(.04,1.66,.16,.12,.50,.02,pen,CLOTH)
			jewel(-.28,1.99,.13,.09,BRASS)
		return finish()
