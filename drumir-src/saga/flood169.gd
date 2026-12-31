extends RefCounted

const ID:=169
const REGION:=7
const KEY:=676
const SITES:=["flood169_west","flood169_east","flood169_raft","flood169_pier"]
const OFFSETS:=[Vector2(-6,-22),Vector2(8,-22),Vector2(-10,-15.5),Vector2(4,-15.5)]
const AFTER:=[
	"Вода ушла в овраг. Жители вернулись домой.",
	"Семьи на причале. Улица ещё под водой."
]
# One raised sluice stores tenths of a second left on the counterweight.
# The alternative is untimed. Each notch of the tow line is half a metre.
const SPAN:=60
const RAFT:=128
const LANDED:=156
const DRY:=157
const WET:=158

static func valid(n:int)->bool:return (n>=0 and n<=SPAN*2) or (n>=RAFT and n<=LANDED)
static func stage(s)->int:return s.witness.progress.get(KEY,0)
static func applies(s)->bool:return s.current()==ID and not s.tracing and not s.oath and not s.scout
static func live(s)->bool:
	return applies(s) and s.active and not s.receipt and not s.ready() and not s.witness.history.has(KEY)

static func window(s)->int:
	var n:=40
	if s.witness.history.get(672)==[16,"castle",1]:n+=10
	if s.witness.history.get(677)==[7,"dungeon",1]:n+=10
	return n

static func reach(s)->float:
	var r:=1.
	if s.witness.history.get(673)==[16,"cellar",0]:r+=.5
	if s.witness.history.get(677)==[7,"dungeon",0]:r+=.5
	return r

static func hint(s)->String:
	var n:=stage(s)
	if n==LANDED:return "Плот у настила. Закрепи канат на восточном причале."
	if n>=RAFT:return "Толкай плот на восток. Отстал — вернись к плоту."
	if n>0:return "Успей поднять %s затвор!"%("восточный" if n<=SPAN else "западный")
	return "На севере подними оба затвора или отвяжи плот слева."

static func target(w)->Vector2:
	var n:=stage(w.g.saga)
	var c:Vector2=w.center(REGION)
	if n>=RAFT:
		var boat:Vector2=c+OFFSETS[2]+Vector2((n-RAFT)*.5,0.)
		return c+OFFSETS[3] if n==LANDED or w.pos().distance_to(boat)<2. else boat
	return c+OFFSETS[1 if n>0 and n<=SPAN else 0]

static func install(w,k:Vector2i,c:Vector2):
	for j in SITES.size():
		w.spawn_site(k,{"key":SITES[j],"kind":"flood169","title":"Гул под мостовой","pos":c+OFFSETS[j],"job":j})

static func visible(s,_item:Dictionary)->bool:return live(s) or s.witness.history.has(KEY)

static func _part(w,holder:Node3D,label:String)->MeshInstance3D:
	var part:=MeshInstance3D.new()
	part.name=label
	part.material_override=w.places._material
	part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(part)
	return part

static func create(w,item:Dictionary,holder:Node3D):
	_part(w,holder,"Channel")
	if item.job==2:
		item.boat=_part(w,holder,"Raft")
		item.boat.mesh=Art.new().raft()
	if item.job<2:
		item.weight=_part(w,holder,"Weight")
		item.weight.mesh=Art.new().weight()

static func refresh(s,item:Dictionary):
	var n:int=DRY+s.witness.history[KEY][2] if s.witness.history.has(KEY) else stage(s)
	var j:int=item.job
	var raised:=n==DRY or (n>j*SPAN and n<=(j+1)*SPAN)
	if j<2:item.weight.position.y=1.35 if n==DRY else (float(n-j*SPAN)/SPAN if raised else 0.)
	if j==2:
		# Spawn the actual residents only when this chapter becomes visible.
		if not item.has("residents"):
			var family:=Node3D.new()
			family.name="Residents"
			item.node.add_child(family)
			for d in [-1.,1.]:
				var person=s.g.wild.Npc.new()
				family.add_child(person)
				person.setup("merchant" if d<0. else "citizen")
				person.position=Vector3(0.,0.,d*.47)
				person.rotation.y=PI*.5
				person.walking(false)
			item.residents=family
		item.boat.visible=n!=DRY
		item.boat.position.x=clampf((n-RAFT)*.5,0.,14.)
		item.residents.rotation.y=0. if n<DRY else PI
		item.residents.position=Vector3(item.boat.position.x+.45,.33,0.) if n<DRY else Vector3(15.63,.31,0.)
	var state:=n if n>=DRY else (1 if raised else (RAFT if n>=RAFT else 0))
	if item.get("water",-1)==state:return
	item.water=state
	if n==DRY:item.title=["Западный сброс","Восточный сброс","Сухое русло","Сухой причал"][j]
	elif n==WET:item.title=["Затвор","Затвор","Разлив","Спасённые семьи"][j]
	elif j<2:item.title="Опустить затвор" if raised else "Поднять затвор"
	elif j==2:item.title="Вернуть плот" if n>=RAFT else "Отвязать плот"
	else:item.title="Закрепить канат"
	item.node.get_node("Channel").mesh=Art.new().model(j,n,raised)

static func _change(w,n:int,line:String):
	var s=w.g.saga
	if n:s.witness.progress[KEY]=n
	else:s.witness.progress.erase(KEY)
	if w.objs.has(SITES[0]):w.objs[SITES[0]].clock=w.travel_time
	w.refresh()
	w.g.note(line,5.)
	w.g.save_game()

static func tick(w,p:Vector2):
	var s=w.g.saga
	var n:=stage(s)
	if not n or not live(s) or w.g.page!="" or not w.objs.has(SITES[0]):return
	if n<RAFT:
		var gate:Dictionary=w.objs[SITES[0]]
		if not gate.has("clock"):gate.clock=w.travel_time
		var steps:=floori((w.travel_time-gate.clock)*10.)
		if steps<=0:return
		gate.clock+=.1*steps
		if steps>(n-1)%SPAN:
			_change(w,0,"Противовес упал. Попробуй снова или отвяжи плот.")
			return
		s.witness.progress[KEY]=n-steps
		return
	if n==LANDED:return
	var d:Vector2=p-w.center(REGION)-OFFSETS[2]
	# Walking around the flood to the pier will leave the raft behind.
	if absf(d.y)>reach(s) or d.x<(n-RAFT)*.5 or d.x>(n-RAFT)*.5+1.5:return
	s.witness.progress[KEY]=n+1
	refresh(s,w.objs[SITES[2]])
	if n+1==LANDED:
		w.g.note(hint(s),5.)
		w.g.save_game()

static func use(w,item:Dictionary):
	var s=w.g.saga
	if not w.active or w.pos().distance_to(item.pos)>w.DIST:return
	if s.witness.history.has(KEY):
		w.g.note(AFTER[s.witness.history[KEY][2]],6.)
		return
	if not live(s):return
	var n:=stage(s)
	var j:int=item.job
	if j<2:
		if n>=RAFT:
			w.g.note("Сначала верни плот на западную привязь.",5.)
			return
		if not n:
			w.g.sound.play("heavy")
			var help:=""
			if s.witness.history.get(672)==[16,"castle",1]:help+="Караул помог. "
			if s.witness.history.get(677)==[7,"dungeon",1]:help+="Отлив! "
			_change(w,j*SPAN+window(s),help+"Есть %d с. Беги на %s!"%[window(s)/10,"запад" if j else "восток"])
			return
		if (n<=SPAN)==(j==0):
			_change(w,0,"Затвор опущен.")
			return
	elif j==2:
		if n>=RAFT:_change(w,0,"Течение вернуло плот к привязи.")
		else:
			var help:=""
			if s.witness.history.get(673)==[16,"cellar",0]:help+="Слив открыт. "
			if s.witness.history.get(677)==[7,"dungeon",0]:help+="Гребут! "
			_change(w,RAFT,help+"На восток! Держись в %.1f м."%reach(s))
		return
	elif j!=3 or n!=LANDED:
		w.g.note(hint(s),5.)
		return
	var side:=int(j==3)
	s.witness.progress.erase(KEY)
	s.witness.history[KEY]=[REGION,"city",side]
	s.signal_event("kill",REGION,"flood169")
	w.refresh()
	w.g.note(AFTER[side],6.)
	w.g.trail.speech.say(w.g.trail,AFTER[side],"Оркус")
	w.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	const FLOODWATER:=Color("288eae")
	const RIPPLE:=Color("a9eef1")

	func raft()->Mesh:
		for k in range(-3,4):
			var p:=Z*k*.19+U*.22
			rod(p-X*.91,p+X*.91,.108,OAK,WOOD,7)
		for d:float in S:
			box(d*.72,.34,0.,.11,.085,1.47,BEAM,WOOD)
		return finish()

	func weight()->Mesh:
		stone(X*.95+U*.24,Vector3(.2,.24,.21),BRASS,METAL,8)
		return finish()

	func model(j:int,n:int,raised:bool)->Mesh:
		rng.seed=1690+j
		if j<2:
			for d:float in S:
				box(d*.76,1.,0.,.2,2.,.23,BEAM,WOOD)
				band(d*.76,0.,1.81,.18,.13,BRASS,METAL,8)
			box(0.,2.,0.,2.14,.15,.24,OAK,WOOD)
			rod(X*.95+U*.22,X*.95+U*2.,.027,IVORY,CLOTH,5)
			for k in 4:box(0.,.23+k*.22+(1. if raised else 0.),0.,1.36,.21,.16,OAK,WOOD)
			if raised:
				box(0.,.08,-1.24,1.41,.15,3.4,FLOODWATER,WATER)
				for i in 14:stone(Vector3(rng.randf_range(-.63,.63),.16,-rng.randf()*2.6),Vector3(.13,.06,.27),RIPPLE,STONE,6)
		else:
			for d:float in S:
				box(0.,.47,d*.97,.22,.9,.22,BEAM,WOOD)
				band(0.,d*.97,.73,.16,.12,BRASS,METAL,8)
			if j==2:
				box(7.,.076,0.,16.,.15,1.62,BEAM if n==DRY else FLOODWATER,STONE if n==DRY else WATER)
				for i in 19:
					for d:float in S:ashlar(Vector3(i*.82-.45,.09,d*.9),Vector3(.39,.1,.12),.04,IVORY,STONE)
					if n!=DRY:box(i*.8,.157,rng.randf_range(-.72,.72),rng.randf_range(.12,.47),.02,.045,RIPPLE)
			else:
				for i in 5:box(1.08+i*.29,.23,0.,.28,.14,2.15,OAK,WOOD)
				if n==WET:
					for d:float in S:rod(U*.75+Z*.97*d,U*.3+Z*.53*d,.035,IVORY,CLOTH,5)
		return finish()
