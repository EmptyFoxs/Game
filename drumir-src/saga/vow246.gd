extends RefCounted

# The keeper appointed in the nave lends either a helmet or the night patrol.
const ID:=246
const REGION:=35
const KEY:=986
const ROOMS:=["castle","inn"]
const SITES:=["vow246_visor","vow246_patrol"]
const AFTER:=[
	"Караульный закрепил рубин под забралом. Среди голосов смены слышен хруст ветки и писк Гамми.",
	"Дозорные пропустили третий шаг. В тишине из камня донёсся скрип пряжки. Гамми зацепился за терновник."
]
static func valid(k:int,n:int)->bool:return k==KEY and n in range(5)
static func stage(s,k:int=KEY)->int:
	var n:int=s.witness.progress.get(k,0)
	return n if valid(k,n) and (not n or int(n>2)==s.promise(ID)) else 0
static func result(s,k:int=KEY)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func applies(s)->bool:return s.current()==ID and s.oath and not s.tracing and not s.scout and s.promise(ID)>=0
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s)<0
static func destination(s)->String:
	return "Трактир · Ночной обход" if s.promise(ID) else "Замок · Караульная"

static func hint(s)->String:
	if not stage(s):return "В трактире подойди к барабану ночной смены." if s.promise(ID) else "В караульной замка поднеси рубин к шлему."
	return [
		"Отойди от шлема на полшага. Когда кольца совпадут, прижми камень.",
		"Звук идёт сквозь забрало. Подойди вплотную и подними его, пока кольца сомкнуты.",
		"Дождись двух ударов барабана. Подними руку на третьем взмахе.",
		"Шаги стихли. Отступи от барабана, дай дозору замереть и прислушайся."
	][stage(s)-1]

static func route(l)->String:
	if not l.active or l.region!=REGION or not live(l.g.saga):return ""
	var side:int=l.g.saga.promise(ID)
	if l.kind=="city":return ROOMS[side]
	return SITES[side] if l.kind==ROOMS[side] else "exit"

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ROOMS or not l.sites.has("exit"):return
	var s=l.g.saga
	var side:=ROOMS.find(l.kind)
	var key:String=SITES[side]
	var done:=result(s)==side
	if not done and (not live(s) or s.promise(ID)!=side):
		if l.sites.has(key):
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	if not l.sites.has(key):
		var p:Vector2=s.witness.spot(l)
		var node:=MeshInstance3D.new()
		node.name=key
		node.position=Vector3(p.x,0.,p.y)
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		var part:=MeshInstance3D.new()
		part.material_override=node.material_override
		part.cast_shadow=node.cast_shadow
		node.add_child(part)
		part.mesh=Art.new().tool(side)
		l.sites[key]={"key":key,"pos":p,"node":node,"part":part,"state":-1}
	var a:Dictionary=l.sites[key]
	var n:=stage(s)
	var stamp:=5 if done else n
	if stamp==a.state:return
	a.state=stamp
	a.node.mesh=Art.new().build(side,done)
	a.title=("Тишина" if side else "Шёпот") if done else ("Обход" if side else "Шлем")
	a.ready=false
	a.age=0.
	a.beat=-1
	a.part.visible=not done and n>0
	a.part.position=Vector3(0.,1.12,0.)
	a.part.rotation=Vector3.ZERO
	a.part.scale=Vector3.ONE

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var key:=route(l)
	var n:=stage(s)
	if not n or key not in SITES or not l.sites.has(key):return
	var a:Dictionary=l.sites[key]
	var distance:float=l._pos().distance_to(a.pos)
	if n==3:
		a.age=fmod(a.age+dt,3.6) if distance<1.25 else 0.
		var beat:=int(a.age/.9)
		if a.beat!=beat and beat in [0,1] and distance<1.25:l.g.sound.play("heavy")
		a.beat=beat
		a.part.rotation.z=.68*absf(sin(a.age*PI/.9))
		a.ready=beat==2
		a.title=["Раз","Два","Стой!","Снова"][beat]
	else:
		var aligned:=absf(distance-.61)<.145 if n==1 else distance<.27 if n==2 else distance>.83 and distance<1.32
		a.age=a.age+dt if aligned else 0.
		a.ready=a.age>(.92 if n==4 else .58)
		if n==4:
			a.part.rotation.z=lerpf(a.part.rotation.z,1.24 if aligned else 0.,minf(1.,dt*5.))
			a.title="Слушать" if a.ready else "Тише…" if aligned else "Отступи" if distance<.83 else "Ближе"
		else:
			var radius:=1.+minf(1.,absf(distance-(.61 if n==1 else 0.)))*1.5
			a.part.scale=Vector3.ONE*(1. if aligned else radius)
			a.title=("Прижать" if n==1 else "Поднять") if a.ready else "Замри" if aligned else "Отойди" if n==1 and distance<.61 else "Ближе"

static func use(l,key:String):
	if not l.active or l.region!=REGION or not l.near(key) or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if result(s)>=0:
		l.g.note(AFTER[result(s)],6.)
		return
	if not live(s) or key!=route(l):return
	var side:int=s.promise(ID)
	var n:=stage(s)
	if n and not l.sites[key].ready:
		l.g.note(hint(s),5.)
		return
	if n not in [2,4]:
		s.witness.progress[KEY]=n+1 if n else 1+2*side
		install(l)
		l.g.note(hint(s),6.)
	else:
		s.witness.progress.erase(KEY)
		s.witness.history[KEY]=[REGION,ROOMS[side],side]
		install(l)
		s.signal_event("room",REGION,ROOMS[side])
		l.g.note(AFTER[side],6.)
		l.g.trail.speech.say(l.g.trail,AFTER[side],"Дурин")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func tool(side:int)->Mesh:
		if side:
			rod(-X*.39,X*.38,.039,BRONZE,METAL)
			jewel(.39,0.,0.,.091,IVORY,CLOTH)
		else:band(0.,0.,0.,.37,.024,ROSE,LIGHT)
		return finish()

	func build(side:int,done:bool)->Mesh:
		for d:float in S:
			rod(X*.29*d,U*.76-X*.28*d,.053,BRONZE,METAL)
		if side:
			band(0.,0.,.71,.42,.46,Color("91432d"),CLOTH)
			for y:float in [.49,.94]:band(0.,0.,y,.46,.055,BRASS,METAL)
			band(0.,0.,.98,.41,.032,IVORY,CLOTH)
			for j in 8:
				var a:=TAU*j/8.
				rod(polar(0.,.5,0.,.44,a),polar(0.,.96,0.,.44,a+.37),.023,BRASS,METAL)
		else:
			band(0.,0.,.81,.34,.41,IRON,METAL)
			band(0.,0.,1.01,.29,.15,BRONZE,METAL)
			band(0.,0.,1.09,.37,.026,BRASS,METAL)
			for i in range(-2,3):box(i*.085,.82+float(done)*.21,.33,.044,.29,.048,BRASS,METAL)
		if done:jewel(0.,1.18,0.,.146,ROSE,LIGHT)
		return finish()
