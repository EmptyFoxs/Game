extends RefCounted

const KEY:=612
const SITES:=["paw153_beast","paw153_screen","paw153_rack"]
const AFTER:=[
	"Багира осталась с Саблезубом. На стойке висит метка ловчего. Дозор ищет того, кто её поставил.",
	"Саблезуб прошёл мимо тихих копий. На пыли видны следы тяжёлых лап. Багира ушла за ним к развалинам."
]
const SCREEN:=2
const TAG:=4
const FELT:=8

static func live(s)->bool:
	return s.active and s.current()==153 and not s.tracing and not s.oath and not s.receipt and not s.ready()

static func valid(n:int)->bool:return n in [0,1,3,5,7,9,11]
static func stage(s)->int:return s.witness.progress.get(KEY,0)

static func hint(s)->String:
	var n:=stage(s)
	if n&TAG:return "Отнеси костяную метку к стойке. Дозор пойдёт по следу ловчего."
	if n&SCREEN:return "За пологом сними метку с Саблезуба. Чтобы выпустить зверя, сверни полог."
	if n&FELT:return "Копья больше не звенят. Подойди к зверю и выпусти его на тропу."
	return "Подними полог, чтобы осмотреть зверя, или оберни копья войлоком, чтобы дать ему уйти."

static func route(l)->String:
	if not l.active or l.region!=2 or l.kind!="city":return ""
	var s=l.g.saga
	var n:=stage(s)
	if not live(s) or not n:return ""
	if n&TAG:return SITES[2]
	return SITES[0] if n&(SCREEN|FELT) else SITES[1]

static func begin(l):
	var s=l.g.saga
	if not live(s):return
	if not stage(s):s.witness.progress[KEY]=1
	l.g.panel("")
	install(l)
	l.g.save_game()
	s.open()

static func _title(i:int,n:int,side:int)->String:
	if side==0:return ["Саблезуб отдыхает","Полог Багиры","Метка ловчего"][i]
	if side==1:return ["Следы лап","Открытая тропа","Тихие копья"][i]
	if i==1:return "Свернуть полог" if n&SCREEN else "Поднять полог"
	if i==2:
		if n&TAG:return "Передать метку"
		return "Снять войлок" if n&FELT else "Обмотать копья"
	if n&TAG:return "Рана очищена"
	if n&SCREEN:return "Снять метку"
	return "Выпустить зверя" if n&FELT else "Саблезуб"

static func install(l):
	if not l.active or l.region!=2 or l.kind!="city" or not l.sites.has("landmark"):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[2,"city",-1])[2]
	var n:=stage(s) if side<0 else 16+side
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
			var point:Vector2=s.witness.Palms80.place(l,l.sites.landmark.pos,(i+1)%4,anchors,SITES)
			var part:=MeshInstance3D.new()
			part.name=k
			part.material_override=l.streets._material._material
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			part.position=Vector3(point.x,0.,point.y)
			l.root.add_child(part)
			l.sites[k]={"key":k,"node":part,"pos":point,"mark":-1}
			if i==0 and side!=1:l.g.castbook.spawn(part,"Саблезуб",Vector2.ZERO)
		var item:Dictionary=l.sites[k]
		anchors.append(item.pos)
		if item.mark==n:continue
		item.mark=n
		if i==0 and side==1:
			for actor in item.node.get_children():actor.queue_free()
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
	var side:=-1
	if i==1:n^=SCREEN
	elif i==2:
		if n&TAG:side=0
		else:n^=FELT
	elif n&SCREEN:n=1|SCREEN|TAG
	elif n&FELT:side=1
	else:
		l.g.note("Саблезуб рычит. "+hint(s),6.)
		return
	if side>=0:
		s.witness.history[KEY]=[2,"city",side]
		s.witness.progress.erase(KEY)
		s.signal_event("meet",2,"Багира")
		install(l)
		l.g.trail.speech.say(l.g.trail,AFTER[side],"Багира")
		l.g.save_game()
		if s.ready():s.open()
		return
	s.witness.progress[KEY]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

class Art extends "res://craft24/geometry.gd":
	func build(i:int,n:int)->Mesh:
		rng.seed=1530+i
		if i==0:
			for j in 4:
				var p:=Vector3(.24 if j%2 else -.24,.022,j*.39-.55)
				if n!=17:
					box(p.x,.038,p.z,.85,.06,.39,PINE,CLOTH)
				else:
					rod(p,p+.013*U,.116,BEAM,WOOD,7)
					for toe in 3:
						var a:=p+Vector3(.085*(toe-1),0,.14)
						rod(a,a+.012*U,.041,BEAM,WOOD,6)
		elif i==1:
			for x:float in S:box(.78*x,.83,0,.085,1.66,.08,BEAM,WOOD)
			box(0,1.59,0,1.8,.08,.1,OAK,WOOD)
			var height:=1.38 if n==16 or n&SCREEN else .19
			for j in 9:
				box(-.68+.17*j,1.54-height*.5,.046*(j%2),.18,height,.058,BRONZE if j%4==0 else PINE,CLOTH)
		else:
			for x:float in S:box(.65*x,.43,0,.12,.86,.14,BEAM,WOOD)
			box(0,.76,0,1.55,.11,.11,OAK,WOOD)
			if n==16:box(0,.6,.1,.23,.35,.08,IVORY,CLOTH)
			else:
				for j in 4:
					var a:=Vector3(-.45+.3*j,0,.12)
					rod(a,a+1.4*U,.043,OAK,WOOD,6)
					rod(a+1.4*U,a+1.74*U,.096,IRON,METAL,6,.002)
					if n&FELT or n==17:rod(a+1.3*U,a+1.78*U,.115,IVORY,CLOTH,8)
		return finish()
