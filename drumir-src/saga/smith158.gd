extends RefCounted

# One billet, two orders. The gauge is read at the far end of the bench.
# Values 1..7 belonged to the old generic heat meter.
const ID:=158
const KEY:=633
const REGION:=10
const SITES:=["smith158_silver","smith158_vice","smith158_bath","smith158_screw","smith158_lens"]
const SPOTS:=[Vector2(-2.9,2.63),Vector2(-2.18,-1.49),Vector2(3.06,1.2),Vector2(2.58,-3.1),Vector2(-2.04,-4.1)]
const AFTER:=["Шины у лекаря. В бою можно поднять раненого.","Дальномер на стене. Баллиста бьёт по двум целям."]
const STOCK:=8
const BENT:=9
const HARD:=10
const SIGHT:=11

static func stage(s)->int:return s.witness.progress.get(KEY,0)
static func mark(s)->int:return 1 if s.witness.history.get(628)==[10,"dungeon",1] else 2

static func live(s)->bool:
	return s.active and s.current()==ID and s.tracing and not s.receipt and not s.ready() and not s.witness.history.has(KEY)

static func here(l)->bool:return l.active and l.kind=="forge" and l.region==REGION and l.sites.has("forge")

static func hint(s)->String:
	var n:=stage(s)
	match n:
		0:return "Возьми серебро. Выбирай тиски или дальномер."
		STOCK:return "Для шин согни полосы. Для прицела крути винт."
		BENT:return "Остуди обе дуги в корыте у правой стены."
		HARD:return "Вернись к тискам и скрепи шины ремнями."
	if n-SIGHT==mark(s):return "Риски совпали. Закрепи линзу у левой стены."
	return "Винт на %d. Совмести с риской %d или верни металл."%[n-SIGHT,mark(s)]

static func route(l)->String:
	if not here(l) or not live(l.g.saga) or not l.sites.has_all(SITES):return ""
	var n:=stage(l.g.saga)
	if n>=SIGHT:return SITES[4 if n-SIGHT==mark(l.g.saga) else 3]
	return SITES[{0:0,STOCK:1,BENT:2,HARD:1}[n]]

static func title(i:int,n:int,side:int)->String:
	if side>=0:return ["Пустой лоток","Запасные шины" if not side else "Тиски","Корыто","Винт","Прицел" if side else "Оправа"][i]
	return ["Взять серебро" if not n else "Вернуть металл","Стянуть шины" if n==HARD else "Гнуть полосы","Закалить дуги","Винт · "+str(n-SIGHT) if n>=SIGHT else "Собрать прицел","Закрепить линзу"][i]

static func install(l):
	if not here(l):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[REGION,"forge",-1])[2]
	var n:=stage(s)
	for i in SITES.size():
		var key:String=SITES[i]
		if side<0 and not live(s):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var part:=MeshInstance3D.new()
			part.name=key
			part.material_override=l.streets._material._material
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			part.position=Vector3(SPOTS[i].x,0.,SPOTS[i].y)
			l.root.add_child(part)
			l.sites[key]={"key":key,"node":part,"pos":SPOTS[i],"state":-1}
		var item:Dictionary=l.sites[key]
		var state:=n+16*(side+1)
		if item.state==state:continue
		item.state=state
		item.title=title(i,n,side)
		item.node.mesh=Art.new().build(i,n,side,mark(s))

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not here(l) or not l.sites.has(key) or not l.near(key):return
	var s=l.g.saga
	if s.witness.history.has(KEY):
		l.g.note(AFTER[s.witness.history[KEY][2]],5.)
		return
	if not live(s):return
	var n:=stage(s)
	var side:=-1
	match i:
		0:n=STOCK if not n else 0
		1:
			if n==HARD:side=0
			elif n==STOCK:n=BENT
		2:
			if n==BENT:n=HARD
		3:
			if n==STOCK:n=SIGHT
			elif n>=SIGHT:n=SIGHT+(n-SIGHT+1)%3
		4:
			if n==SIGHT+mark(s):side=1
	if side>=0:
		s.witness.progress.erase(KEY)
		s.witness.history[KEY]=[REGION,"forge",side]
		s.signal_event("room",REGION,"forge")
	elif n:s.witness.progress[KEY]=n
	else:s.witness.progress.erase(KEY)
	install(l)
	var msg:String=AFTER[side] if side>=0 else hint(s)
	if n==BENT and i==3:msg="Для прицела верни металл в лоток и возьми снова."
	l.g.note(msg,5.)
	l.g.trail.speech.say(l.g.trail,msg,"Ауле")
	l.g.save_game()
	if side>=0 and s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func build(i:int,n:int,side:int,goal:int)->Mesh:
		rng.seed=1580+i
		var steel:=Color("aedafa")
		if i==2:
			band(0.,0.,.32,.47,.62,OAK,WOOD,12)
			band(0.,0.,.61,.48,.09,IRON,METAL,12)
			band(0.,0.,.65,.41,.04,WATER_BLUE,WATER,12)
			if n==10:
				for j in 4:jewel(.12*cos(j*2.),.72+.09*j,.21*sin(j*2.),.05,SNOW,GLASS)
			return finish()
		box(0.,.34,0.,.68,.68,.56,BEAM,WOOD)
		box(0.,.7,0.,1.04,.13,.67,OAK,WOOD)
		match i:
			0:
				for d:float in S:box(0.,.81,.3*d,1.,.12,.08,BRASS,METAL)
				if n==0 and side<0:
					for j in 3:box(.25*j-.25,.87,0.,.2,.19,.47,steel,METAL)
			1:
				for d:float in S:box(.31*d,.9,0.,.14,.27,.52,IRON,METAL)
				rod(X*-.55+U*.9,X*.55+U*.9,.045,BRASS,METAL,8)
				if n in [9,10] or side==0:
					for d:float in S:
						var p:=Vector3(-.48,1.18,.16*d)
						for j in 6:
							var q:=Vector3(-.48+.16*(j+1),1.18+.14*sin(PI*(j+1)/6.),.16*d)
							rod(p,q,.068,FIRE if n==9 else steel,LIGHT if n==9 else METAL)
							p=q
						if side==0:box(.27*d,1.29,0.,.09,.16,.55,ROSE,CLOTH)
			3:
				rod(U*1.1-X*.51,U*1.1+X*.51,.08,BRASS,METAL,8)
				for j in 3:
					box(.3*(j-1),.89,0.,.06,.32,.2,FIRE if j==goal else IVORY,METAL)
				if n>=11 or side==1:
					var pos:=.3*((goal if side==1 else n-11)-1)
					box(pos,1.2,0.,.1,.41,.16,steel,METAL)
				rod(X*.5+U*.95,X*.5+U*1.37,.04,IRON,METAL,6)
			4:
				band(0.,0.,.96,.11,.42,BRASS,METAL,8)
				var base:=U*1.23
				var axis:=Vector3(.32,0.,.45)
				rod(base-axis,base+axis,.17,BRONZE,METAL,10)
				rod(base+axis,base+axis*1.15,.21,BRASS,METAL,10)
				jewel(.39,1.23,.54,.16,steel if side==1 else DARK,GLASS)
		return finish()
