extends RefCounted

# 195 left the line at the door (1–2) or patched the wing (3–4).
# Only the anchor/raised pennant are durable. A partial turn round the
# mooring post and the height of a moving wing belong to the current visit.
const ID:=204
const REGION:=7
const KEY:=818
const SITES:=["oath204_quay","oath204_line","oath204_flag"]
const AFTER:=[
	"Красная верёвка натянута. Последние семьи в темноте дошли до причала.",
	"Люди на борту. На шов крыла снова села чайка."
]
const TURN:=[Vector2.LEFT,Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]

static func valid(k:int,n:int)->bool:return k==KEY and n>=0 and n<=4
static func stage(s,k:int=KEY)->int:
	var n:int=s.witness.progress.get(k,0)
	if n and (not valid(k,n) or int(n>2)!=s.promise(ID)):return 0
	return n
static func result(s,k:int=KEY)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func applies(s)->bool:return s.current()==ID and s.oath and not s.tracing and not s.scout and s.promise(ID)>=0
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s)<0

static func hint(s)->String:
	if not stage(s) and s.promise(ID)==1:return "На площади подними вымпел. Зена узнает его с починенной ладьи."
	return ["В доме у крайней двери забери конец красной верёвки.",
		"Выйди к причалу. Набрось верёвку на столб.",
		"Иди за кольцом вокруг столба. Завяжи узел.",
		"Зена видит вымпел. Позови её к стене у причала.",
		"Махни рукой, когда шов крыла опустится ниже балки."][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not l.active or not live(s) or l.region!=REGION:return ""
	if not stage(s) and not s.promise(ID):
		return SITES[1] if l.kind=="house" else ("house" if l.kind=="city" else "exit")
	if l.kind!="city":return "exit"
	return SITES[0] if stage(s) else SITES[2]

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["city","house"] or not l.sites.has("exit"):return
	var s=l.g.saga
	if s.oath and s.current()==ID and l.kind=="city":s.witness.Pier204.install_local(l)
	var done:=result(s)>=0
	var side:=result(s) if done else int(s.promise(ID))
	var n:=stage(s)
	for i in ([1] if l.kind=="house" else [0,2]):
		var key:String=SITES[i]
		if (not done and not live(s)) or (i and i!=side+1):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=Vector2(-2.44,3.63) if i==1 else s.witness.Ribbon190.place(l,4 if not i else 5)
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.position=Vector3(p.x,0.,p.y)
			node.name=key
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
			if i==0:
				var part:=MeshInstance3D.new()
				part.material_override=node.material_override
				part.cast_shadow=node.cast_shadow
				node.add_child(part)
				l.sites[key].part=part
				var actor:Node3D=l.streets._actor("citizen",p+Vector2(.56,-.31),-.4)
				actor.reparent(node)
				l.sites[key].actor=actor
		var a:Dictionary=l.sites[key]
		var mark:=n+10*side+20*int(done)
		if a.state==mark:continue
		a.state=mark
		a.node.mesh=Art.new().build(i,side,n,done)
		if i==1:
			a.title="Взять верёвку" if not n and not done else "Узел у двери"
		elif i==2:
			a.title="Поднять вымпел" if not n and not done else "Вымпел Зены"
		else:
			a.actor.visible=done
			a.actor.position=Vector3(.84,.4,-.76) if side else Vector3(.72,0.,-.36)
			a.part.visible=(side and (done or n==4)) or n==2
			a.part.mesh=Art.new().moving(side)
			a.part.position=Vector3(-.55,.94 if done else 2.4,-1.3) if side else Vector3(-1.,.13,0.)
			a.phase=0.
			a.step=0
			a.open=false
			a.title=["Причал","Набросить петлю","Обойти столб","Позвать Зену","Ждать крыло"][n]
			if done:a.title="Ладья у стены" if side else "Крепкий узел"

static func tick(l,dt:float):
	if not l.active or l.region!=REGION or l.kind!="city" or l.g.hp<=0. or l.g.page!="" or not l.sites.has(SITES[0]):return
	var s=l.g.saga
	if not live(s):return
	var a:Dictionary=l.sites[SITES[0]]
	if stage(s)==2:
		var d:Vector2=l._pos()-a.pos
		if d.length()<.41 or d.length()>1.68:a.step=0
		if a.step<TURN.size() and d.distance_to(TURN[a.step])<.4:a.step+=1
		a.open=a.step==TURN.size() and d.distance_to(TURN.back())<.4
		var next:Vector2=TURN[mini(a.step,TURN.size()-1)]
		a.part.position=Vector3(next.x,.13,next.y)
		a.title="Завязать узел" if a.open else "Обойти · %d/5"%a.step
	elif stage(s)==4:
		a.phase=fmod(a.phase+dt,3.6)
		a.part.position.y=1.59+.81*cos(TAU*a.phase/3.6)
		a.open=a.part.position.y<1.21
		a.title="Махнуть!" if a.open else "Ждать крыло"

static func use(l,key:String):
	if not l.active or l.region!=REGION or not l.near(key) or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if result(s)>=0:
		l.g.note(AFTER[result(s)],6.)
		return
	if not live(s):return
	var side:int=s.promise(ID)
	var n:=stage(s)
	if key!=route(l) or (n in [2,4] and not l.sites[key].open):
		l.g.note(hint(s),6.)
		return
	if n not in [2,4]:
		s.witness.progress[KEY]=n+1 if n else 1+2*side
		install(l)
		l.g.note(hint(s),6.)
		l.g.save_game()
		return
	s.witness.progress.erase(KEY)
	s.witness.history[KEY]=[REGION,"city",side]
	install(l)
	s.signal_event("landmark" if side else "room",REGION,"" if side else "house")
	l.g.note(AFTER[side],6.)
	l.g.trail.speech.say(l.g.trail,AFTER[side],"Зена")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func moving(side:int)->Mesh:
		if not side:
			ring(0.,0.,0.,.19,.02,.38,BRASS,LIGHT,16)
			ring(0.,0.,.02,.38,0.,.19,BRASS,LIGHT,16)
		else:
			for j in 7:
				var x:float=(j-3)*.29
				box(x,.06*absf(x),-.35,.3,.09,.94-.34*absf(x),IVORY,CLOTH)
				rod(Vector3(x-.12,.1,-.52),Vector3(x+.12,.1,-.29),.036,ROSE,CLOTH)
			rod(Vector3(-1.,.11,-.38),Vector3(1.,.11,-.38),.046,ROSE,CLOTH)
		return finish()

	func build(i:int,side:int,n:int,done:bool)->Mesh:
		if i==1:
			frame.origin=Vector3(-.78,0.,.2)
			for d:float in S:box(.53*d,.91,0.,.14,1.82,.18,BEAM,WOOD)
			box(0.,1.79,0.,1.36,.15,.24,OAK,WOOD)
			for j in (2 if done or n else 7):band(-.53,0.,.49+j*.08,.16,.066,ROSE,CLOTH)
			rod(Vector3(-.53,.6,.12),Vector3(.53,.22 if not n and not done else .67,.12),.051,ROSE,CLOTH)
		elif i==2:
			band(0.,0.,0.,.085,2.3,OAK,WOOD)
			flag(.49,2.23 if done or n else 1.,0.,1.,.64,ROSE)
			jewel(0.,2.38,0.,.13,BRASS,METAL)
		elif side:
			frame.origin=Vector3(-.55,0.,-1.3)
			for d:float in S:
				box(d*1.16,.87,-.4,.26,1.74,.5,BEAM,WOOD)
			box(0.,1.43,-.09,2.6,.11,.15,BRASS,METAL)
			if done:
				stone(U*.19+X*.55+Z*.46,Vector3(1.26,.26,.46),OAK,WOOD,12)
				for d:float in S:rod(Vector3(-.54,1.09,-.38),Vector3(-.54+.24*d,1.25,-.38),.055,IVORY,CLOTH)
		else:
			band(0.,0.,0.,.21,1.11,BEAM,WOOD)
			band(0.,0.,.96,.28,.12,BRASS,METAL)
			if n==2 or done:
				rod(-X*1.36+U*.52,U*.66,.069,ROSE,CLOTH)
				for j in (4 if done else 1):band(0.,0.,.62+.073*j,.25,.071,ROSE,CLOTH)
				if not done:
					for d:Vector2 in TURN.slice(0,4):jewel(d.x,.06,d.y,.13,BRASS,METAL)
		return finish()
