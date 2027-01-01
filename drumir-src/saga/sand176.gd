extends RefCounted

# The landing and the two stakes are on the western beach, not in the hub.
const ID:=176
const REGION:=21
const KEY:=704
const TRACE:=705
const SITES:=["sand176_drum","sand176_stern","sand176_net","sand176_raft"]
const PLACES:=[Vector2(-466,240),Vector2(-466,236),Vector2(-460,240),Vector2(-470,242)]
const AFTER:=[
	"Андрей услышал щит. Вараны ушли в заросли.",
	"Плот у сходней. Вараны остались за сетью."
]
const SIGNS:=[
	"Вода в борозде приподняла плот. Сеть легче натянуть.",
	"Борозда отсекла корму. Вараны медленнее бросаются."
]
const SHIELD:=4
const SAFE:=6

static func valid(k:int,n:int)->bool:
	return (k==KEY and n>=0 and n<=SAFE) or (k==TRACE and n>=0 and n<=3)

static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:
	return applies(s) and s.active and not s.receipt and not s.ready() and not s.witness.history.has(TRACE if s.tracing else KEY)

static func span(s)->float:
	return .89+(.32 if s.witness.history.get(705)==[21,"city",1] else 0.)+(.19 if s.witness.history.get(701)==[21,"dungeon",1] else 0.)

static func slack(s)->float:
	return .55 if s.witness.history.get(705)==[21,"city",0] else 1.04

static func hint(s)->String:
	if s.tracing:
		return ["На западном пляже возьми у щита медвежий коготь.",
			"Веди борозду прямо к плоту или к северному колу.",
			"У плота открой воду в борозду.",
			"У северного кола отсеки корму от варанов."][stage(s,TRACE)]
	match stage(s):
		1:return "Обойди восточный кол снаружи и привяжи сеть."
		2:return "Зайди за северный кол и натяни сеть."
		3,SAFE:return "На настиле махни Андрею веслом."
		SHIELD,5:return "Ударь по щиту при броске варана!"
	return "На западном пляже возьми щит или растяни сеть между кольями."

static func target(w)->Vector2:
	var s=w.g.saga
	if s.tracing:
		if stage(s,TRACE)==1 and not w.objs.get(SITES[0],{}).get("cutting",false):return PLACES[0]
		return PLACES[[0,3,3,1][stage(s,TRACE)]]
	match stage(s):
		1:return PLACES[2]+Vector2(1.45,0)
		2:return PLACES[1]+Vector2(0,-1.45)
		3,SAFE:return PLACES[3]
	return PLACES[0]

static func install(w,k:Vector2i,_c:Vector2):
	for j in SITES.size():
		w.spawn_site(k,{"key":SITES[j],"kind":"sand176","title":"Тёплый песок","pos":PLACES[j],"job":j})

static func visible(s,_item:Dictionary)->bool:return live(s) or s.witness.history.has(KEY) or s.witness.history.has(TRACE)

static func piece(w,holder:Node3D,label:String)->MeshInstance3D:
	var mark:=MeshInstance3D.new()
	mark.name=label
	mark.material_override=w.places._material
	mark.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(mark)
	return mark

static func create(w,item:Dictionary,holder:Node3D):
	piece(w,holder,"Beach")
	if item.job==0:
		item.reptiles=[piece(w,holder,"Reed"),piece(w,holder,"Stone")]
		item.phase=0.
		item.strike=false

static func pose(item:Dictionary,n:int):
	for j in 2:
		var animal:MeshInstance3D=item.reptiles[j]
		var p:=float(item.phase)
		var lunging:=n==SHIELD+j
		animal.visible=n!=SAFE and n!=7 and not (n==5 and not j)
		var standoff:=3. if n in [3,8] else 1.95
		var r:=standoff-(.99*sin(p*PI/2.) if lunging else .14*sin(p*PI+j))
		animal.position=Vector3(r,.18+.04*cos(p*PI*3.),-r+1.3*j)
		animal.rotation.y=-PI*.25-.17*j
		animal.rotation.z=.06*sin(p*PI*2.)

static func refresh(s,item:Dictionary):
	var n:int=7+s.witness.history[KEY][2] if s.witness.history.has(KEY) else stage(s)
	var t:int=4+s.witness.history[TRACE][2] if s.witness.history.has(TRACE) else stage(s,TRACE)
	var j:int=item.job
	var state:=[n,t,s.tracing,live(s)]
	if item.get("state",[])==state:return
	item.state=state
	item.node.get_node("Beach").mesh=Art.new().make(j,n,t)
	if j==0:
		if not item.reptiles[0].mesh:
			for a in 2:item.reptiles[a].mesh=Art.new().reptile(a)
		pose(item,n)
	if not live(s):item.title=["Щит Гумунгуса","Корма","Сеть","Плот Андрея"][j]
	elif s.tracing:
		item.title=["Взять коготь" if not t else "Начать заново","Отвести воду","Крепление сети","Пустить воду"][j]
	elif j==0:
		item.title="Взять щит" if n<3 else ("Щит" if n in [3,SAFE] else "Ждать броска")
	elif j==3:item.title="Махнуть веслом" if n in [3,SAFE] else "Андрей ждёт"
	else:item.title="Узел сети" if n<4 and n&(1<<(j-1)) else "Привязать сеть"

static func change(w,k:int,n:int):
	var s=w.g.saga
	if n:s.witness.progress[k]=n
	else:s.witness.progress.erase(k)
	w.refresh()
	w.g.note(hint(s),5.)
	w.g.save_game()

static func tick(w,p:Vector2):
	var s=w.g.saga
	if not w.objs.has(SITES[0]) or w.g.page!="" or not live(s):return
	var drum:Dictionary=w.objs[SITES[0]]
	var dt:float=maxf(0.,w.travel_time-drum.get("time",w.travel_time))
	drum.time=w.travel_time
	var n:=stage(s)
	drum.phase=fmod(drum.phase+dt,4.)
	pose(drum,n)
	if s.tracing:
		if stage(s,TRACE)!=1:return
		var delta:Vector2=p-PLACES[0]
		# An imported claw is held until the player reaches the start.
		if delta.length()<=2.65:drum.cutting=true
		if not drum.get("cutting",false) or delta.length()<2.85:return
		drum.cutting=false
		for j in [1,3]:
			var direction:Vector2=PLACES[0].direction_to(PLACES[j])
			if delta.dot(direction)>=2.65 and absf(delta.cross(direction))<1.25:
				change(w,TRACE,2 if j==3 else 3)
				return
		change(w,TRACE,0)
		w.g.note("Стенка осыпалась. Начни борозду у щита.",5.)
	elif n in [SHIELD,5]:
		var open:=absf(drum.phase-1.)<span(s)*.5
		if open and not drum.strike and p.distance_to(drum.pos)<w.DIST:
			w.g.ring(drum.pos,1.,Color("f69435"),.5)
			w.g.note("Варан бросился! Бей по щиту!",span(s))
		drum.strike=open
		drum.title="Отбить бросок!" if open else "Ждать броска"

static func report(w,k:int,side:int):
	var s=w.g.saga
	var line:String=(SIGNS if k==TRACE else AFTER)[side]
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,"city",side]
	s.signal_event("gather" if k==TRACE else "kill",REGION,"sand176")
	w.refresh()
	w.g.note(line,6.)
	w.g.trail.speech.say(w.g.trail,line,"Гумунгус")
	w.g.save_game()
	if s.ready():s.open()

static func use(w,item:Dictionary):
	var s=w.g.saga
	if not w.active or w.pos().distance_to(item.pos)>w.DIST or w.g.hp<=0.:return
	var j:int=item.job
	var book:Dictionary=s.witness.history
	if not live(s):
		if book.has(TRACE) and (j in [0,1] or not book.has(KEY)):w.g.note(SIGNS[book[TRACE][2]],5.)
		elif book.has(KEY):w.g.note(AFTER[book[KEY][2]],5.)
		return
	if s.tracing:
		var t:=stage(s,TRACE)
		if j==0:
			if w.pos().distance_to(item.pos)>1.3:
				w.g.note("Подойди вплотную к щиту.",5.)
				return
			item.cutting=true
			change(w,TRACE,1)
		elif j==3 and t==2:report(w,TRACE,0)
		elif j==1 and t==3:report(w,TRACE,1)
		else:w.g.note(hint(s),4.)
		return
	var n:=stage(s)
	if n in [3,SAFE]:
		if j==3:report(w,KEY,int(n==3))
		else:w.g.note(hint(s),4.)
	elif j==0:
		if n<SHIELD:
			item.phase=0.
			item.strike=false
			change(w,KEY,SHIELD)
		elif item.strike:
			item.phase=0.
			item.strike=false
			w.g.sound.play("heavy")
			change(w,KEY,n+1)
		else:w.g.note("Бей, когда варан бросится к щиту.",3.)
	elif j in [1,2]:
		var d:Vector2=w.pos()-item.pos
		if (-d.y if j==1 else d.x)<slack(s):
			w.g.note("Зайди за кол с севера." if j==1 else "Зайди за кол с востока.",5.)
			return
		change(w,KEY,(n if n<SHIELD else 0)|(1<<(j-1)))
	else:w.g.note(hint(s),4.)

class Art extends "res://craft24/geometry.gd":
	func reptile(j:int)->Mesh:
		rng.seed=176+j
		var scales:=Color("728543") if j else Color("905a35")
		stone(Vector3.ZERO,Vector3(.21,.19,.46),scales,TILE,8)
		stone(Z*.48+U*.11,Vector3(.14,.12,.24),scales,TILE,7)
		rod(-Z*.31,-Z*1.02-X*.26,.125,scales,TILE,7,.02)
		for d:float in S:
			jewel(d*.113,.172,.55,.041,BRASS)
			for z:float in S:
				var elbow:=d*X*.31+Z*z*.22
				rod(Z*z*.18,elbow,.06,scales,TILE,5)
				rod(elbow,elbow-U*.18+Z*.1,.045,scales,TILE,5)
		return finish()

	func make(j:int,n:int,t:int)->Mesh:
		rng.seed=176+j
		if j==0:
			rod(Vector3.ZERO,U*1.3,.071,BEAM,WOOD,7)
			rod(U*.84-Z*.1,U*.84+Z*.06,.49,OAK,WOOD,10)
			rod(U*.84+Z*.06,U*.84+Z*.135,.18,BRASS,METAL,9)
			if t>=2:
				var end:=Vector3(-4,0,2) if t in [2,4] else -Z*4
				rod(U*.05,end+U*.05,.17,Color("267da2") if t>=4 else BEAM,WATER if t>=4 else STONE,7)
		elif j==3:
			for i in 6:
				var offset:=X*(i*.32-.8)
				rod(offset-Z*.74+U*.17,offset+Z*.74+U*.17,.16,OAK,WOOD,6)
			for d:float in S:box(0.,.38,d*.49,1.94,.11,.12,BEAM,WOOD)
			rod(-X*.73,-X*.73+U*1.95,.055,BEAM,WOOD,6)
			if n>=7:flag(-.73,1.9,0.,.77,.6,IVORY)
			else:barrel(.34,.12,.44,.72)
		else:
			rod(Vector3.ZERO,U*1.87,.087,OAK,WOOD,7)
			for i in 4:band(0.,0.,.8+i*.13,.12,.063,IVORY,CLOTH,8)
			if (n<4 and n&(1<<(j-1))) or n==8:flag(0.,1.83,0.,.49,.51,ROSE)
			if j==1 and n in [3,8]:
				var end:=Vector3(6,0,4)
				for i in 5:rod(U*(.19+i*.26),end+U*(.19+i*.26),.025,IVORY,CLOTH,4)
				for i in 17:
					var p:=end*(i/17.)
					rod(p+U*.17,p+U*1.25,.023,IVORY,CLOTH,4)
		return finish()
