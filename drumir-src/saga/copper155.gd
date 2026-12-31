extends RefCounted

# The antlers are reversible clamps. A crossed wire strikes the alarm
# tongue. Feeding the other end through the die instead raises a maker's
# mark from the back of the snare. Only closing the far clamp commits it.
const ID:=155
const KEY:=621
const REGION:=3
const SITES:=["copper155_bell","copper155_stamp","copper155_die"]
const AFTER:=[
	"Медные язычки у портика звенят, если тронуть силок.",
	"На изнанке петли проступило клеймо двора Йаванны."
]
const OPEN:=1
const FIRST:=2
const WOUND:=4

static func valid(n:int)->bool:return n>=0 and n<=5
static func live(s)->bool:
	return s.active and s.current()==ID and s.tracing and not s.receipt and not s.ready() and not s.witness.history.has(KEY)
static func stage(s)->int:return s.witness.progress.get(KEY,0)
static func _here(l)->bool:return l.active and l.kind=="city" and l.region==REGION and l.sites.has("landmark")

static func hint(s)->String:
	match stage(s):
		0:return "У портика приложи медную петлю к гербу."
		1:return "Начни у звона для тревоги или у пресса для клейма."
		2:return "Заведи петлю за зубец формы. У звона можно отцепить."
		3:return "Обогни зубец формы изнанкой. Пресс отпустит петлю."
		4:return "Натяни у пресса. Чтобы снять виток, тронь форму."
	return "Обожми у звона. Чтобы снять виток, тронь форму."

static func route(l)->String:
	if not _here(l) or not live(l.g.saga):return ""
	var n:=stage(l.g.saga)
	if not n:return "landmark"
	if n==OPEN:return SITES[int(l.g.saga.witness.history.get(616)==[REGION,"city",1])]
	if n<WOUND:return SITES[2]
	return SITES[1-(n&1)]

static func _save(l,n:int):
	var s=l.g.saga
	s.witness.progress[KEY]=n
	install(l)
	l.g.note(hint(s),5.)
	l.g.trail.speech.say(l.g.trail,hint(s),"Багира")
	l.g.save_game()

static func begin(l)->bool:
	if not _here(l) or not live(l.g.saga) or not l.near("landmark"):return false
	_save(l,OPEN)
	return true

static func _title(i:int,n:int,side:int)->String:
	if side==0:return ["Звон у тропы","Струна силка","Веха дозора"][i]
	if side==1:return ["Медная стружка","Клеймо двора","Оттиск герба"][i]
	if i==2:return "Снять виток" if n>=WOUND else "Обогнуть зубец"
	if n==OPEN:return ["Звон · тревога","Пресс · клеймо"][i]
	if i==(n&1):return "Отцепить петлю"
	if n<WOUND:return "Сменить зажим"
	return "Натянуть струну" if i else "Обжать клеймо"

static func install(l):
	if not _here(l):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[REGION,"city",-1])[2]
	var n:=stage(s)
	if side<0 and (not n or not live(s)):
		for key in SITES:
			if not l.sites.has(key):continue
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	var taken:Array[Vector2]=[]
	for i in 3:
		var key:String=SITES[i]
		if not l.sites.has(key):
			var pos:Vector2=s.witness.Palms80.place(l,l.sites.landmark.pos,[2,0,3][i],taken,SITES)
			var part:=MeshInstance3D.new()
			part.name=key
			part.material_override=l.streets._material._material
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			part.position=Vector3(pos.x,0.,pos.y)
			l.root.add_child(part)
			l.sites[key]={"key":key,"node":part,"pos":pos,"mark":-1}
		var item:Dictionary=l.sites[key]
		taken.append(item.pos)
		var mark:=n if side<0 else 6+side
		if item.mark==mark:continue
		item.title=_title(i,n,side)
		item.mark=mark
		var wire:=Vector2.ZERO
		if i==2 and n>=WOUND and side<0:wire=taken[n&1]-taken[2]
		item.node.mesh=Art.new().build(i,n,side,wire)

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not _here(l) or not l.near(key) or not l.sites.has(key):return
	var s=l.g.saga
	if s.witness.history.has(KEY):
		l.g.note(AFTER[s.witness.history[KEY][2]],6.)
		return
	var n:=stage(s)
	if not live(s) or not n:return
	if i==2:
		if n==OPEN:
			l.g.note("Петля скользит. Сначала зажми один конец.",5.)
			return
		_save(l,n-2 if n>=WOUND else n+2)
	elif n>=FIRST and i==(n&1):_save(l,OPEN)
	elif n<WOUND:_save(l,FIRST+i)
	else:
		var side:=n&1
		s.witness.history[KEY]=[REGION,"city",side]
		s.witness.progress.erase(KEY)
		s.signal_event("landmark",REGION,"")
		install(l)
		l.g.note(AFTER[side],6.)
		l.g.trail.speech.say(l.g.trail,AFTER[side],"Багира")
		l.g.save_game()
		if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	const CU:=Color("e68c48")
	func loop(center:Vector3,r:float):
		var prior:=center+X*r
		for j in range(1,13):
			var a:=j*TAU/12.
			var p:=center+(X*cos(a)+U*sin(a))*r
			rod(prior,p,.033,CU,METAL,5)
			prior=p

	func build(i:int,n:int,side:int,wire:Vector2)->Mesh:
		rng.seed=1550+i
		ashlar(U*.14,Vector3(.46,.15,.37),.05,STONE_GREY,STONE)
		rod(U*.26,U*1.25,.115,BEAM,WOOD,8)
		rod(U*1.2-X*.41,U*1.2+X*.41,.066,OAK,WOOD,6)
		if side==0:
			for j in range(-1,2):
				var p:=U*1.2+X*j*.27
				rod(p,p-U*(.44+.08*j),.046,BRASS,METAL,7,.09)
			box(0.,1.49,0.,.44,.41,.045,ROSE,CLOTH)
			loop(1.48*U+.05*Z,.13)
		elif side==1:
			box(0.,1.14,0.,.73,.81,.13,IRON,METAL)
			loop(U*1.16+Z*.087,.29)
			for x:float in S:
				rod(U*.94+Z*.09,U*1.33+Z*.09+X*.15*x,.042,BRASS,METAL,6)
			jewel(0.,1.23,.12,.075,IVORY)
		else:
			if i==0:
				for x:float in S:rod(U*1.18+X*.26*x,U*.73+X*.26*x,.04,BRASS,METAL,6,.11)
			elif i==1:
				box(0.,.6,0.,.71,.12,.37,IRON,METAL)
				band(0.,0.,.84,.23,.34,BRONZE,METAL,8)
			else:
				rod(U*.41,U*.82,.36,IRON,METAL,9,.24)
				rod(U*.75,U*1.42,.12,BRASS,METAL,6,.052)
			if i<2 and n>=FIRST and i==(n&1):loop(U*1.11+Z*.17,.255)
			if not wire.is_zero_approx():
				var end:=Vector3(wire.x,1.23,wire.y)
				var bend:=end.lerp(U*1.23,.5)-U*.21
				rod(U*1.23,bend,.027,CU,METAL,5)
				rod(bend,end,.027,CU,METAL,5)
				loop(U*1.23+Z*.12,.21)
		return finish()
