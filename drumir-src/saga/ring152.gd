extends RefCounted

# The first move is a reversible order. Once a barricade has been built
# or the scorpion trained, the corresponding flank is committed.
const KEY:=608
const SITES:=["ring152_gate","ring152_wall","ring152_king"]
const FLANK:=["у ворот","у стены"]
const AFTER:=[
	"Брусья сомкнули проход в воротах. Василиски ушли под стену, прямо под болты скорпиона. У ворот теперь дежурит один знаменосец.",
	"Из щитов сложили заслон под стеной. Караул с высоты накрыл ворота перекрёстным огнём. Через арку снова идут обозы."
]

static func live(s)->bool:
	return s.active and s.current()==152 and not s.tracing and not s.oath and not s.receipt and not s.ready()

static func valid(n:int)->bool:return n in [0,1,2,3,6,7,10,11]

static func stage(s)->int:return s.witness.progress.get(KEY,0)

static func hint(s)->String:
	var n:=stage(s)
	if not n:return "В Костяной крепости осмотри макет на площади. Лаит ищет способ сузить фронт."
	if n==1:return "Сними караул у ворот или у стены. Там встанет заслон. Второй проход прикроет скорпион."
	var where:String=FLANK[n&1]
	if n&4:return "Заслон готов. Наведи скорпион у короля на оставшийся проход."
	if n&8:return "Скорпион наведён. Замкни заслон "+where+"."
	return "Поставь заслон "+where+" и наведи скорпион у короля. Пока можно сменить фланг."

static func route(l)->String:
	if not l.active or l.region!=2 or l.kind!="city":return ""
	var s=l.g.saga
	if not live(s):return ""
	var n:=stage(s)
	if not n:return "landmark"
	if n==1:return SITES[int(s.witness.history.get(604)==[2,"city",1])]
	return SITES[2 if n&4 else n&1]

static func begin(l)->bool:
	if not l.active or l.region!=2 or l.kind!="city" or not l.near("landmark"):return false
	var s=l.g.saga
	if not live(s):return false
	if not stage(s):
		s.witness.progress[KEY]=1
		install(l)
		l.g.save_game()
	l.g.note(hint(s),7.)
	l.g.trail.speech.say(l.g.trail,hint(s),"Лаит")
	return true

static func _title(i:int,n:int,side:int)->String:
	if i==2:
		if side>=0 or n&8:return "Скорпион · к стене" if not n&1 else "Скорпион · к воротам"
		return "Навести скорпион"
	if n<2:return "Снять караул "+FLANK[i]
	if i!=(n&1):return ("Караул " if n&12 else "Снять караул ")+FLANK[i]
	return ("Заслон " if n&4 else "Замкнуть заслон ")+FLANK[i]

static func install(l):
	if not l.active or l.region!=2 or l.kind!="city" or not l.sites.has("landmark"):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[2,"city",-1])[2]
	var n:=stage(s) if side<0 else 14+side
	if side<0 and (not live(s) or not n):
		for k in SITES:
			if not l.sites.has(k):continue
			if l.target==k:l.stop()
			l.sites[k].node.queue_free()
			l.sites.erase(k)
		return
	var anchors:Array[Vector2]=[]
	for i in 3:
		var k:String=SITES[i]
		if not l.sites.has(k):
			var center:Vector2=l.sites.landmark.pos
			if i==0 and l.sites.has("exit"):center=l.sites.exit.pos
			var point:Vector2=s.witness.Palms80.place(l,center,(i+1)%4,anchors,SITES)
			var part:=MeshInstance3D.new()
			part.name=k
			part.material_override=l.streets._material._material
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			part.position=Vector3(point.x,0.,point.y)
			l.root.add_child(part)
			l.sites[k]={"key":k,"node":part,"pos":point,"mark":-1}
		var item:Dictionary=l.sites[k]
		anchors.append(item.pos)
		if item.mark==n:continue
		item.mark=n
		item.title=_title(i,n,side)
		item.node.mesh=Art.new().build(i,n)

static func use(l,k:String):
	var i:=SITES.find(k)
	if i<0 or not l.active or l.region!=2 or l.kind!="city" or not l.near(k):return
	var s=l.g.saga
	if s.witness.history.has(KEY):
		l.g.note(AFTER[s.witness.history[KEY][2]],6.)
		return
	var n:=stage(s)
	if not live(s) or not n:return
	if i==2:
		if n==1:
			l.g.note("Сначала реши, какой из проходов закрыть.",5.)
			return
		n|=8
	elif n==1 or i!=(n&1):
		if n&12:
			l.g.note("Здесь останется караул. "+hint(s),6.)
			return
		n=2+i
	else:n|=4
	if (n&12)==12:
		var side:=n&1
		s.witness.history[KEY]=[2,"city",side]
		s.witness.progress.erase(KEY)
		s.signal_event("landmark",2,"")
		install(l)
		l.g.trail.speech.say(l.g.trail,AFTER[side],"Лаит")
		l.g.save_game()
		if s.ready():s.open()
		return
	s.witness.progress[KEY]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

class Art extends "res://craft24/geometry.gd":
	func build(i:int,n:int)->Mesh:
		rng.seed=1520+i
		if i==2:
			for x:float in S:
				var axle:=Vector3(x*.42,.34,0)
				rod(axle-.07*X,axle+.07*X,.34,BEAM,WOOD,12)
				rod(axle-.1*X,axle+.1*X,.095,BRASS,METAL,8)
			rod(.3*U,.91*U,.18,BRONZE,METAL,8)
			var old:=start(.94*U)
			var yaw:=(-.94 if n&1 else .94) if n&8 else 0.
			frame=frame.rotated_local(U,yaw)
			box(0,0,0,.25,.18,1.42,BEAM,WOOD)
			for x:float in S:
				var tip:=Vector3(.85*x,.05,.06)
				rod(.44*Z,tip,.07,BRONZE,METAL,6)
				rod(tip,-.52*Z,.017,IVORY,CLOTH,4)
			if n&8:
				rod(-.6*Z+.13*U,.76*Z+.13*U,.035,OAK,WOOD,6)
				rod(.76*Z+.13*U,1.01*Z+.13*U,.094,IRON,METAL,6,.004)
			frame=old
		else:
			var moved:=n>=2 and (n&1)==i
			var closed:=moved and bool(n&4)
			for x:float in S:
				ashlar(Vector3(.68*x,.19,0),Vector3(.18,.2,.25),.05,STONE_GREY,STONE)
				box(.68*x,.81,0,.105,1.5,.11,BEAM,WOOD)
			if i==0:box(0,1.59,0,1.6,.13,.19,OAK,WOOD)
			if closed:
				for j in 7:
					var x:=.183*(j-3)
					var h:=.98+.08*(j%3)
					box(x,h*.5,0,.17,h,.11,OAK if i==0 else IRON,WOOD if i==0 else METAL)
					rod(Vector3(x,h,0),Vector3(x,h+.22,0),.092,BRASS,METAL,5,.003)
				rod(Vector3(-.66,.24,.08),Vector3(.66,.86,.08),.053,BEAM,WOOD,5)
			elif not moved:
				for x:float in S:
					var p:=Vector3(x*.29,0,0)
					rod(p,p+1.39*U,.043,BEAM,WOOD,6)
					rod(p+1.39*U,p+1.79*U,.091,IVORY,METAL,5,.002)
					rod(p+.66*U,p+.66*U+.15*Z,.292,ROSE if i==0 else PINE,METAL,10,.22)
			else:
				for j in 3:box(0,.09+j*.15,.1,1.25,.132,.21,OAK,WOOD)
		return finish()
