extends RefCounted

# Separate from the lever (776) and the drain below it (777). An old
# decision in 187 supplies the helpers, never the completion itself.
const KEY:=778
const SITES:=["promise194_fork","promise194_hook"]
const AFTER:=[
	"Братья держат края рукавицами. Между ними уже прошла первая ладья Зены.",
	"Багор кормчего лёг поперёк рамы. Он держит выход над водой даже без рычага."
]

static func live(s)->bool:
	return s.active and s.current()==194 and s.oath and not s.tracing and not s.receipt and not s.ready() and s.promise(194)>=0 and not s.witness.history.has(KEY)

static func stage(s)->int:return s.witness.progress.get(KEY,0)

static func hint(s)->String:
	if s.promise(194)==1:
		return ["В таверне забери багор у старого кормчего.","Вернись на площадь. Заведи багор в ближнюю скобу у развилки.","Дождись, когда качающаяся рама окажется над багром. Подхвати её."][stage(s)]
	return ["Найди на площади обоих братьев. Они узнали варежку и готовы удержать створ.",
		"Первый взял левую рукавицу. Найди второго брата на площади.",
		"Второй занял правый край. Передай первому левую рукавицу.",
		"Братья держат раму. Не отходи от развилки, пока они растягивают створ. Затем закрепи его."][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=25:return ""
	if s.promise(194)==1 and not stage(s):
		return SITES[1] if l.kind=="inn" else ("inn" if l.kind=="city" else "exit")
	if l.kind!="city":return "exit"
	if s.promise(194)==1:return SITES[0]
	return ["citizen1","citizen2","citizen1",SITES[0]][stage(s)]

static func install(l):
	if not l.active or l.region!=25 or l.kind not in ["city","inn"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var record=s.witness.history.get(KEY)
	var i:=int(l.kind=="inn")
	var key:String=SITES[i]
	var side:int=record[2] if record!=null else s.promise(194)
	if (record==null and not live(s)) or (i and side!=1):
		if l.sites.has(key):
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	if not l.sites.has(key):
		var p:Vector2=Vector2(2.1,3.5) if i else s.witness.Ribbon190.place(l,3)
		if not p.is_finite():return
		var node:=MeshInstance3D.new()
		node.name=key
		node.position=Vector3(p.x,0.,p.y)
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		var cross:=MeshInstance3D.new()
		cross.material_override=node.material_override
		cross.cast_shadow=node.cast_shadow
		cross.mesh=Art.new().bar()
		node.add_child(cross)
		l.sites[key]={"node":node,"pos":p,"key":key,"cross":cross,"state":-1}
		if i:
			var man:Node3D=l.streets._actor("citizen",p+Vector2(.69,-.4),.5)
			man.reparent(node)
	var a:Dictionary=l.sites[key]
	var n:=stage(s)
	var mark:=n+10*side+20*int(record!=null)
	if a.state==mark:return
	a.state=mark
	a.phase=0.
	a.aligned=false
	a.node.mesh=Art.new().build(i,side,record!=null)
	a.title="Кормчий" if i else "Развилка створов"
	a.cross.position.y=1.16
	a.cross.visible=(not n and record==null) if i else (record!=null or n>1)

static func tick(l,dt:float):
	var s=l.g.saga
	if not live(s) or l.g.page!="" or not l.sites.has(SITES[0]):return
	var side:int=s.promise(194)
	if stage(s)!=(2 if side else 3):return
	var a:Dictionary=l.sites[SITES[0]]
	if side:
		a.phase=fmod(a.phase+dt,3.)
		a.cross.rotation.z=.84*cos(TAU*a.phase/3.)
		a.aligned=absf(a.cross.rotation.z)<.29
		a.title="Подхватить!" if a.aligned else "Ждать раму"
	else:
		a.phase=minf(a.phase+dt,1.7) if l.near(SITES[0]) else 0.
		a.cross.scale.x=.3+.7*a.phase/1.7
		a.aligned=a.phase>=1.7
		a.title="Закрепить!" if a.aligned else "Держать вместе"

static func update(l,n:int):
	var s=l.g.saga
	s.witness.progress[KEY]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func intercept(l,key:String)->bool:
	var s=l.g.saga
	if not live(s) or s.promise(194)!=0 or l.kind!="city" or key not in ["citizen1","citizen2"] or not l.near(key):return false
	var flag:=1 if key=="citizen1" else 2
	update(l,stage(s)|flag)
	return true

static func use(l,key:String):
	var s=l.g.saga
	if not l.near(key) or l.g.hp<=0.:return
	if s.witness.history.has(KEY):
		l.g.note(AFTER[s.witness.history[KEY][2]],6.)
		return
	if not live(s):return
	var side:int=s.promise(194)
	if key!=route(l):
		l.g.note(hint(s),5.)
		return
	if side and stage(s)<2:
		update(l,stage(s)+1)
		return
	if not l.sites[key].aligned:
		l.g.note(hint(s),5.)
		return
	s.witness.progress.erase(KEY)
	s.witness.history[KEY]=[25,"city",side]
	l.sites[key].cross.rotation.z=0.
	install(l)
	s.signal_event("room" if side else "meet",25,"inn" if side else s.speaker())
	l.g.note(AFTER[side],6.)
	l.g.trail.speech.say(l.g.trail,AFTER[side],"Зена")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func bar()->Mesh:
		rod(-.82*X,.82*X,.064,OAK,WOOD)
		rod(.82*X,.82*X+.24*U,.059,BRASS,METAL)
		rod(.82*X+.24*U,.64*X+.15*U,.04,BRASS,METAL)
		return finish()

	func build(i:int,side:int,done:bool)->Mesh:
		for d:float in S:
			var x:=d*(.72 if done or i else .48)
			box(x,.57,0.,.11,1.14,.16,BEAM,WOOD)
			box(x,1.,0.,.19,.11,.21,BRASS,METAL)
			if not i:
				jewel(x,1.36,0.,.13,WATER_BLUE)
				if not side:box(x,.88,.18,.18,.24,.13,ROSE,CLOTH)
		box(0.,.11,0.,1.82,.21,.44,OAK,WOOD)
		return finish()
