extends RefCounted

const ID:=222
const REGION:=34
const KEY:=890
const SITES:=["vow222_desk","vow222_door","vow222_shadow"]
const ROOMS:=["house","cellar"]
const AFTER:=[
	"Пропуск с печатью. Тень сама откроет дверь.",
	"Свёрток вскрыт. Тень в списке курьеров."
]
# Persist only the call, the first footprint and the item. The timing
# window and the physical position of the shadow start fresh on return.
const MARKS:=[Vector2(-.85,.33),Vector2(.85,.33)]

static func valid(k:int,n:int)->bool:return k==KEY and n>=0 and n<=5
static func stage(s,k:int=KEY)->int:
	var n:int=s.witness.progress.get(k,0)
	if n and (not valid(k,n) or int(n>2)!=s.promise(ID)):return 0
	return n
static func result(s,k:int=KEY)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func applies(s)->bool:return s.current()==ID and s.oath and not s.tracing and not s.scout and s.promise(ID)>=0
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s)<0

static func hint(s)->String:
	if not stage(s):return "В подвале отыщи Тень." if s.promise(ID) else "В доме прислушайся у служебной двери."
	return ["Пропусти семь ударов. Стучи на восьмой!",
		"Заверь пропуск у посыльных на площади.",
		"Встань слева на светлый круг. Дождись Тени и позови её.",
		"Перейди на правый круг. Вместе с Тенью подними свёрток.",
		"Передай свёрток посыльным на площади."][stage(s)-1]

static func route(l)->String:
	var s=l.g.saga
	if not l.active or not live(s) or l.region!=REGION:return ""
	if stage(s) in [2,5]:return SITES[0] if l.kind=="city" else "exit"
	var side:int=s.promise(ID)
	if l.kind==ROOMS[side]:return SITES[side+1]
	return ROOMS[side] if l.kind=="city" else "exit"

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["city","house","cellar"] or not l.sites.has("exit"):return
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
		var p:Vector2=s.witness.Ribbon190.place(l,5) if not i else (Vector2(-2.4,3.52) if i==1 else Vector2(0.,1.1))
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
		if not i:
			var actor:Node3D=l.streets._actor("citizen",p+Vector2(-.94,-.52),.86)
			actor.reparent(node)
		l.sites[key]={"node":node,"key":key,"pos":p,"state":-1,"part":part}
	var a:Dictionary=l.sites[key]
	var mark:=n+6*side+12*int(done)
	if a.state==mark:return
	a.state=mark
	a.node.mesh=Art.new().build(i,side,done,n)
	a.part.visible=i==1 and n==1 or i==2 and n in [3,4]
	a.open=false
	a.waited=0.
	a.beat=-1
	if a.part.visible:
		a.part.mesh=Art.new().moving(side)
		a.part.position=Vector3(.85 if n==4 else 0.,0.,-.52) if side else Vector3(-.7,1.57,-.47)
	if not i:
		a.title=("Список" if side else "Пропуск") if done else ("Передать" if n in [2,5] else "Посыльные")
	elif i==1:a.title="У двери" if done or n else "Слушать"
	else:a.title="Следы" if done or n else "Окликнуть"

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.hp<=0. or l.g.page!="" or l.danger():return
	var s=l.g.saga
	var n:=stage(s)
	if n not in [1,3,4] or not live(s):return
	var key:String=SITES[1 if n==1 else 2]
	if not l.sites.has(key):return
	var a:Dictionary=l.sites[key]
	if n==1:
		if not l.near(key):
			a.beat=-1
			a.waited=0.
			a.open=false
			a.title="Слушать"
			return
		a.waited=fmod(a.waited+dt,4.8)
		var beat:=mini(7,int(a.waited/.45))
		a.open=beat==7
		if beat!=a.beat:
			a.beat=beat
			if not a.open:l.g.sound.play("hit")
			a.title="Стучи!" if a.open else "Знак %d/7"%(beat+1)
		a.part.position.x=-.7+.2*beat
		a.part.position.y=1.57+.19*absf(sin(a.waited*PI/.45)) if not a.open else 1.57
	else:
		var offset:Vector2=l._pos()-a.pos
		a.part.position.x=move_toward(a.part.position.x,clampf(-offset.x,-.85,.85),dt*1.7)
		var aligned:=offset.distance_to(MARKS[n-3])<.4 and absf(a.part.position.x+MARKS[n-3].x)<.38
		a.waited=a.waited+dt if aligned else 0.
		a.open=a.waited>=.34
		a.title=("Позвать" if n==3 else "Поднять") if a.open else ("Влево" if n==3 else "Вправо")

static func use(l,key:String):
	if not l.active or l.region!=REGION or not l.near(key) or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if result(s)>=0:
		l.g.note(AFTER[result(s)],6.)
		return
	if not live(s):return
	var side:int=s.promise(ID)
	var n:=stage(s)
	if key!=route(l) or (n in [1,3,4] and not l.sites[key].open):
		if n==1 and key==SITES[1]:
			l.sites[key].waited=0.
			l.sites[key].beat=-1
		l.g.note(hint(s),7.)
		return
	if n not in [2,5]:
		if n==1:l.g.sound.play("heavy")
		if n==1 or n==4:
			l.g.trail.speech.say(l.g.trail,"Вместе донесём." if side else "Узнала твой стук. Держи пропуск.","Тень")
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
	l.g.trail.speech.say(l.g.trail,AFTER[side],"Посыльный")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func shade(x:float,z:float):
		ring(x,z,.08,.34,1.03,.17,SOOT,CLOTH)
		ring(x,z,.86,.33,1.08,.18,DARK,CLOTH)
		ring(x,z,1.,.23,1.32,.26,SOOT,CLOTH)
		ring(x,z,1.32,.26,1.53,0.,SOOT,CLOTH)
		jewel(x,.93,z+.29,.065,BRASS,METAL)
		for d:float in S:
			jewel(x+.08*d,1.23,z+.23,.038,SNOW,LIGHT)
			rod(Vector3(x+.19*d,.94,z),Vector3(x+.29*d,.56,z+.16),.1,DARK,CLOTH,7,.13)
			jewel(x+.29*d,.54,z+.16,.075,SOOT,CLOTH)

	func moving(side:int)->Mesh:
		if side:shade(0.,0.)
		else:jewel(0.,0.,0.,.13,SNOW,LIGHT)
		return finish()

	func build(i:int,side:int,done:bool,n:int)->Mesh:
		if i==1:
			box(0.,.92,-.83,1.7,1.84,.15,BEAM,WOOD)
			for d:float in S:
				box(d*.91,.99,-.83,.16,1.98,.24,OAK,WOOD)
				box(d*.91,.08,-.82,.31,.16,.74,IRON,METAL)
			box(0.,1.94,-.83,2.15,.14,.33,OAK,WOOD)
			trim(.49,.93,-.73,.32,.58,BRASS)
			for y:float in [.23,1.57]:box(0.,y,-.72,1.75,.15,.11,IRON,METAL)
			for j in 8:jewel(-.7+.2*j,1.57,-.6,.08,BRASS,METAL)
			if done or n==2:shade(-.5,-.24)
		elif i==2:
			for j in 2:
				var p:Vector2=MARKS[j]
				band(p.x,p.y,.025,.37,.04,BRASS,METAL)
				band(p.x,p.y,.065,.31,.015,SNOW if n==3+j else IRON,LIGHT)
			if not done and n<5:
				if not n:shade(0.,-.66)
				box(0.,.24,-.25,.51,.4,.41,OAK,WOOD)
				box(0.,.24,-.25,.08,.43,.44,BRASS,METAL)
		else:
			box(.2,.41,-.44,1.23,.82,.68,BEAM,WOOD)
			box(.2,.86,-.44,1.34,.09,.79,OAK,WOOD)
			if done:
				box(.2,.93,-.41,.57,.04,.66,IVORY,CLOTH)
				if side:shade(1.27,-.55)
				else:band(.32,-.27,.96,.1,.06,ROSE,CLOTH)
		return finish()
