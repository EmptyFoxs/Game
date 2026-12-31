extends RefCounted

# A wave muffles the bell. The player can sound a warning at two
# separate ebbs or calibrate a measuring line across the same swell.
const ID:=169
const REGION:=7
const KEY:=677
const SITES:=["bell169_cast","bell169_yoke","bell169_gauge"]
const AFTER:=[
	"С берега ответили двумя ударами. Плот подхватят у отмели.",
	"На шнуре две метки. Дозорные знают, когда пора отпускать затворы."
]
const HINTS:=[
	"На двух отливах ударь в колокол, чтобы берег принял плот. Или возьми шнур у входа, чтобы настроить затворы.",
	"Первый удар ушёл к берегу. Дождись подъёма воды.",
	"На отливе ударь ещё раз. Когда поплавок внизу, звон слышен на берегу.",
	"Протяни шнур к водомеру у сундука. Отметь оба уровня воды в любом порядке.",
	"Верхний узел готов. Дождись отлива и завяжи нижний.",
	"Нижний узел готов. Дождись прилива и завяжи верхний.",
	"Отнеси шнур к коромыслу у входа. Там перенеси метки на шкалу затворов."
]
const HALF:=3.5

static func valid(n:int)->bool:return n>=0 and n<HINTS.size()
static func stage(s)->int:return s.witness.progress.get(KEY,0)

static func live(s)->bool:
	return s.active and s.current()==ID and s.tracing and not s.receipt and not s.oath and not s.scout and not s.ready() and not s.witness.history.has(KEY)

static func in_room(l)->bool:
	return l.active and l.region==REGION and l.kind=="dungeon" and l.level==0 and not l.vault and not l.annex and l.sites.has_all(["secret","chest","exit"])

static func hint(s)->String:
	if not in_room(s.g.locals) or not s.g.locals.done("secret"):return "Спустись под Фронтир. На первом ярусе открой решётку тайника рычагом."
	return HINTS[stage(s)]

static func route(l)->String:
	if not in_room(l) or not live(l.g.saga):return ""
	if not l.done("secret"):return "secret"
	if not l.sites.has_all(SITES):return ""
	var n:=stage(l.g.saga)
	return SITES[0 if n<3 else (1 if n==6 else 2)]

static func positions(l)->Array[Vector2]:
	# The replay layouts move both the lever and the chest. Keep all
	# three footprints clear of traps, exits and the other installations.
	var anchor:=[l.sites.secret.pos,l.data.start,l.sites.chest.pos]
	for a in [anchor[0],l.sites.exit.pos,anchor[2]]:
		for b in [anchor[1],l.sites.exit.pos,anchor[0]]:
			for c in [anchor[2],anchor[1],anchor[0]]:
				if a==b or a==c or b==c:continue
				var points:Array[Vector2]=l.g.saga.witness.Lock148.around(l,[a,b,c],SITES)
				if points.size()==3:return points
	return []

static func high(l)->bool:return l.sites[SITES[0]].elapsed>=HALF

static func names(l,n:int):
	var crest:=high(l)
	if not l.done("secret"):
		for i in 3:l.sites[SITES[i]].title=["Колокол","Коромысло","Водомер"][i]
		return
	var bell:="Колокол"
	if n<3:bell="Колокол · жди" if crest or n==1 else "Колокол · бей!"
	l.sites[SITES[0]].title=bell
	l.sites[SITES[1]].title="Сверить шкалу" if n==6 else ("Вернуть шнур" if n>=3 else "Взять шнур")
	l.sites[SITES[2]].title="Водомер"
	if n in [3,4,5]:
		var upper:="Жди отлива" if n==4 else "Верхний узел"
		var lower:="Жди прилива" if n==5 else "Нижний узел"
		l.sites[SITES[2]].title=upper if crest else lower

static func install(l):
	if not in_room(l):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[REGION,"dungeon",-1])[2]
	if not live(s) and side<0:
		for key in SITES:
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
		return
	if not l.sites.has_all(SITES):
		var points:=positions(l)
		if points.size()!=3:return
		for i in 3:
			var key:String=SITES[i]
			var node:=MeshInstance3D.new()
			node.name=key
			node.material_override=l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.position=Vector3(points[i].x,0.,points[i].y)
			l.root.add_child(node)
			l.sites[key]={"key":key,"node":node,"pos":points[i],"state":-1,"elapsed":0.}
			if i!=1:
				var bob:=MeshInstance3D.new()
				bob.mesh=Art.new().float_mesh()
				bob.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				bob.material_override=node.material_override
				bob.position=Vector3(0.,.72,.45)
				node.add_child(bob)
				l.sites[key].bob=bob
	var n:=stage(s)
	var state:=n+8*(side+1)
	for i in 3:
		var d:Dictionary=l.sites[SITES[i]]
		if d.state==state:continue
		d.state=state
		d.node.mesh=Art.new().build(i,n,side)
		if i!=1:d.bob.visible=side<0
		if side>=0:d.title=["Сигнальный колокол","Коромысло","Водомер"][i]
	if side<0:
		l.sites[SITES[0]].opened=l.done("secret")
		names(l,n)

static func tick(l,dt:float):
	if not in_room(l) or not l.sites.has_all(SITES) or not l.done("secret"):return
	var s=l.g.saga
	if not live(s):return
	var bell:Dictionary=l.sites[SITES[0]]
	var prev:=high(l)
	bell.elapsed=fmod(bell.elapsed+dt,2.*HALF)
	# Move both floats together. Button text mirrors their height for
	# players without sound or with a distant camera.
	var y:=.72-.40*cos((bell.elapsed/HALF-.5)*PI)
	bell.bob.position.y=y
	l.sites[SITES[2]].bob.position.y=y
	if prev==high(l) and bell.opened:return
	bell.opened=true
	if high(l) and stage(s)==1:
		s.witness.progress[KEY]=2
		l.g.save_game()
	names(l,stage(s))

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not in_room(l) or not l.near(key) or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	var history:Dictionary=s.witness.history
	if not live(s):
		if history.has(KEY):l.g.note(AFTER[history[KEY][2]],6.)
		return
	if not l.done("secret"):
		l.g.note(hint(s),5.)
		return
	var n:=stage(s)
	var side:=-1
	var crest:=high(l)
	var msg:=""
	if i==0 and n<3:
		var audible:=not crest and n!=1
		if "sound" in l.g and l.g.sound!=null:
			l.g.sound.play("chime" if audible else "heavy")
			l.g.ring(l.sites[key].pos,1.5 if audible else .64,Color("f4da95") if audible else Color("6497ae"),.6)
		if crest:msg="Вода глушит звон. Дождись, пока поплавок опустится."
		elif n==0:n=1
		elif n==2:side=0
	elif i==1:
		if n==6:side=1
		elif n>=3:n=0
		else:n=3
	elif i==2:
		if n==3:n=4 if crest else 5
		elif (n==4 and not crest) or (n==5 and crest):n=6
		elif n<3:msg="Чтобы измерить ход воды, возьми шнур у входа."
	var changed:=side>=0 or n!=stage(s)
	if side>=0:
		s.witness.progress.erase(KEY)
		history[KEY]=[REGION,"dungeon",side]
		s.signal_event("secret",REGION,"")
	elif n:s.witness.progress[KEY]=n
	else:s.witness.progress.erase(KEY)
	if changed:install(l)
	if msg.is_empty():msg=hint(s) if side<0 else AFTER[side]
	l.g.note(msg,6.)
	l.g.trail.speech.say(l.g.trail,msg,"Оркус")
	if changed:l.g.save_game()
	if side>=0 and s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func float_mesh()->Mesh:
		band(0.,0.,0.,.165,.13,IVORY,CLOTH,8)
		band(0.,0.,.1,.16,.07,FIRE,LIGHT,8)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=1690+i
		if not i:
			for d:float in S:
				box(.64*d,.88,0.,.15,1.76,.38,OAK,WOOD)
				box(.64*d,.17,0.,.39,.34,.62,STONE_GREY,STONE)
			box(0.,1.76,0.,1.55,.2,.29,OAK,WOOD)
			rod(U*.48,U*1.77,.078,BRASS,METAL,8)
			ring(0.,0.,.77,.48,1.04,.31,BRONZE,METAL,12)
			ring(0.,0.,1.04,.31,1.54,.19,BRONZE,METAL,12)
			band(0.,0.,.78,.49,.085,BRASS,METAL,12)
			for j in (2 if side==0 else int(n in [1,2])):
				box(-.64,1.1+j*.22,.21,.19,.11,.09,IVORY,CLOTH)
		elif i==1:
			for d:float in S:box(.48*d,.56,0.,.14,1.1,.28,OAK,WOOD)
			box(0.,1.08,0.,1.38,.16,.29,OAK,WOOD)
			if n<3:
				for j in 5:
					var p:=U*1.08+X*(j-2)*.09
					rod(p,p+X*.08,.22,IVORY,CLOTH,8)
			if side==1:
				for h in [.34,.8]:box(0.,h,.15,1.08,.09,.09,BRASS,METAL)
			return finish()
		else:
			box(0.,.81,0.,.41,1.62,.23,OAK,WOOD)
			for j in 7:box(-.08,.32+.14*j,.14,.19,.05,.05,IVORY,CLOTH)
			if n in [4,6] or side==1:box(0.,1.16,.14,.54,.09,.09,BRASS,METAL)
			if n in [5,6] or side==1:box(0.,.32,.14,.54,.09,.09,BRASS,METAL)
		band(0.,.45,.09,.36,.16,WATER_BLUE,WATER,10)
		rod(Z*.45,Z*.45+U*1.45,.027,IRON,METAL,6)
		return finish()
