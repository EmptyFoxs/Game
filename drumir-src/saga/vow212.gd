extends RefCounted

const ID:=212
const REGION:=18
const KEY:=850
const SITES:=["vow212_mirror","vow212_name","vow212_keeper"]
const ROOMS:=["house","castle"]
const AFTER:=[
	"В чаше две тени. Вторая — та, чьё имя назвал визард.",
	"За створом причал. Тень уже отвязала лодку."
]

# Name: 1 cup, 2 filled. Pier: 3 key, 4 unlocked. Ripples and the
# sliding handle reset when leaving, but the cup and lock stay put.
static func valid(k:int,n:int)->bool:return k==KEY and n>=0 and n<=4
static func stage(s,k:int=KEY)->int:
	var n:int=s.witness.progress.get(k,0)
	if n and (not valid(k,n) or int(n>2)!=s.promise(ID)):return 0
	return n
static func result(s,k:int=KEY)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func applies(s)->bool:return s.current()==ID and s.oath and not s.tracing and not s.scout and s.promise(ID)>=0
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s)<0

static func hint(s)->String:
	if not stage(s):
		return "В замке назови сторожу номер створа." if s.promise(ID) else "У двери в доме назови имя женщины."
	return ["Отнеси чашу к роднику на площади.","Замри у воды. Стихнет рябь — загляни в чашу.",
		"На площади отопри зеркальный створ.","Веди ручку слева направо до упора. Закрепи."][stage(s)-1]

static func route(l)->String:
	var s=l.g.saga
	if not l.active or not live(s) or l.region!=REGION:return ""
	if stage(s):return SITES[0] if l.kind=="city" else "exit"
	var side:int=s.promise(ID)
	if l.kind==ROOMS[side]:return SITES[side+1]
	return ROOMS[side] if l.kind=="city" else "exit"

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["city","house","castle"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var done:=result(s)>=0
	var side:=result(s) if done else int(s.promise(ID))
	var n:=stage(s)
	var i:=ROOMS.find(l.kind)+1
	var key:String=SITES[i]
	if (not done and not live(s)) or (i and i!=side+1):
		if l.sites.has(key):
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	if not l.sites.has(key):
		var p:Vector2=s.witness.Ribbon190.place(l,5) if not i else Vector2(-2.4,3.52 if i==1 else 1.)
		if not p.is_finite():return
		var node:=MeshInstance3D.new()
		node.position=Vector3(p.x,0.,p.y)
		node.name=key
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		var part:=MeshInstance3D.new()
		part.material_override=node.material_override
		part.cast_shadow=node.cast_shadow
		node.add_child(part)
		if i:
			var actor:Node3D=l.streets._actor("guard" if side else "citizen",p+Vector2(-.87,-.46),.86)
			actor.reparent(node)
		l.sites[key]={"node":node,"key":key,"pos":p,"state":-1,"part":part}
	var a:Dictionary=l.sites[key]
	var mark:=n+5*side+10*int(done)
	if a.state==mark:return
	a.state=mark
	a.node.mesh=Art.new().build(i,side,done,n)
	a.part.visible=not i and not done and n in [2,4]
	a.open=false
	a.grip=false
	a.waited=0.
	a.anchor=l._pos()
	if i:
		a.title=("Сторож" if side else "У двери") if n or done else ("Назвать створ" if side else "Сказать имя")
	elif done:a.title="Причал" if side else "Две тени"
	elif not n:a.title="Заперт" if side else "Родник"
	elif n in [1,3]:a.title="Отомкнуть" if side else "Наполнить чашу"
	else:
		a.part.mesh=Art.new().moving(side)
		a.part.position=Vector3(-.74,.86,-.51) if side else Vector3(0.,.92,-.51)
		a.title="Встань слева" if side else "Замри у воды"

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.hp<=0. or l.g.page!="" or not l.sites.has(SITES[0]):return
	var s=l.g.saga
	if not live(s) or stage(s) not in [2,4]:return
	var a:Dictionary=l.sites[SITES[0]]
	var offset:Vector2=l._pos()-a.pos
	if stage(s)==4:
		if absf(offset.y)>.68 or absf(offset.x)>1.15:
			a.grip=false
		elif offset.x<-.48:a.grip=true
		a.part.position.x=clampf(offset.x,-.74,.74) if a.grip else -.74
		a.open=a.grip and offset.x>.48
		a.title="Закрепить" if a.open else ("Тяни вправо" if a.grip else "Встань слева")
	else:
		if offset.length()>1.12 or l._pos().distance_to(a.anchor)>.09:
			a.anchor=l._pos()
			a.waited=0.
		else:a.waited=minf(1.4,a.waited+dt)
		a.part.scale=Vector3.ONE*(1.-.65*a.waited)
		a.open=a.waited>=1.4
		a.title="Заглянуть" if a.open else "Замри у воды"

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
		l.g.note(hint(s),7.)
		return
	if n not in [2,4]:
		if not n:
			l.g.trail.speech.say(l.g.trail,"Номер верный. Вот ключ, но створ заедает." if side else "Я всё жду его. Вот чаша, принеси воды.","Сторож" if side else "Женщина")
		s.witness.progress[KEY]=n+1 if n else 1+2*side
		install(l)
		l.g.note(hint(s),7.)
		l.g.save_game()
		return
	s.witness.progress.erase(KEY)
	s.witness.history[KEY]=[REGION,"city",side]
	install(l)
	s.signal_event("room",REGION,ROOMS[side])
	l.g.note(AFTER[side],6.)
	l.g.trail.speech.say(l.g.trail,AFTER[side],"Лаит")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func moving(side:int)->Mesh:
		if side:
			box(0.,0.,-.12,1.36,1.48,.11,OAK,WOOD)
			for h:float in [-.56,.56]:box(0.,h,0.,1.41,.094,.12,BEAM,WOOD)
			rod(Vector3(.42,-.22,.04),Vector3(.42,.22,.04),.063,BRASS,LIGHT)
		else:
			for r:float in [.27,.49]:ring(0.,0.,0.,r,0.,r+.036,SNOW,LIGHT,20)
		return finish()

	func build(i:int,side:int,done:bool,n:int)->Mesh:
		if i:
			box(.23,.38,-.31,.83,.76,.59,BEAM,WOOD)
			box(.23,.8,-.31,.9,.09,.67,OAK,WOOD)
			if not done and not n:
				if side:
					rod(Vector3(.07,.91,-.31),Vector3(.5,.91,-.31),.05,BRASS,METAL)
					ring(.07,-.31,.92,.08,.92,.14,BRASS,LIGHT)
				else:ring(.23,-.31,.86,.13,1.08,.31,BRASS,METAL)
		elif side:
			for d:float in S:
				box(1.48*d,.84,-.85,.14,1.68,.21,BEAM,WOOD)
				box(0.,.84+.78*d,-.85,3.,.16,.23,BRASS,METAL)
			box(0.,.84,-.93,2.91,1.47,.12,WATER_BLUE,GLASS)
			box(.74,.84,-.85,1.39,1.47,.09,IRON,METAL)
			if not done and n!=4:
				box(-.74,.84,-.7,1.39,1.47,.14,OAK,WOOD)
				jewel(-.19,.84,-.55,.12,BRASS,LIGHT)
			if done:
				box(.74,.84,-.7,1.39,1.47,.14,OAK,WOOD)
				rod(Vector3(-1.25,.49,-.71),Vector3(-.27,.49,-.71),.11,BEAM,WOOD)
				rod(Vector3(-.88,.5,-.71),Vector3(-.88,1.22,-.71),.03,IVORY,CLOTH)
				box(-.64,.94,-.71,.41,.55,.04,SNOW,CLOTH)
		else:
			band(0.,-.51,0.,.38,.61,STONE_GREY,STONE)
			ring(0.,-.51,.57,.32,.89,.73,BRASS if n==2 or done else IVORY,METAL,20)
			band(0.,-.51,.85,.65,.04,WATER_BLUE,WATER,20)
			if done:
				for d:float in S:
					jewel(.2*d,1.,-.54,.1,SOOT,CLOTH)
					rod(Vector3(.2*d,.91,-.44),Vector3(.2*d,.91,-.15),.1,DARK,CLOTH)
		return finish()
