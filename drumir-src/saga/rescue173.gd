extends RefCounted

# The submerged gatekeeper has two hands on blades and a third on a
# crystal. Either job can be done first. The grille only unlocks the tools.
const ID:=173
const REGION:=21
const KEY:=692
const TRACE:=693
const SITES:=["rescue173_pool","rescue173_bellows","rescue173_glass"]
const AFTER:=[
	"Серафим на берегу. Канат ещё дрожит.",
	"Серафим всплыл на бурдюке. У воды сохнут перья."
]
const SIGNS:=[
	"Клин отвёл меч. Канат больше не цепляется.",
	"Луч кристалла осветил путь для бурдюка."
]

static func valid(k:int,n:int)->bool:
	return (k==KEY and n in [0,1,2,3,4]) or (k==TRACE and n>=0 and n<=7)

static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func job(s)->int:return TRACE if s.tracing else KEY
static func live(s)->bool:
	return s.active and s.current()==ID and not s.receipt and not s.oath and not s.scout and not s.ready() and not s.witness.history.has(job(s))

static func in_room(l)->bool:
	return l.active and l.region==REGION and l.kind=="dungeon" and l.level==0 and not l.vault and not l.annex and l.sites.has_all(["secret","chest","exit"])

static func reach(s)->float:
	return 2.7 if s.witness.history.get(TRACE)==[REGION,"dungeon",0] else 3.6

static func gap(s)->int:
	return 3 if s.witness.history.get(688)==[REGION,"dungeon",1] else 2

static func safe(s,air:float)->bool:
	var broad:bool=s.witness.history.get(TRACE)==[REGION,"dungeon",1]
	return air>=(1. if broad else 2.) and air<=(4.5 if broad else 3.5)

static func hint(s)->String:
	if s.tracing:
		if not in_room(s.g.locals) or not s.g.locals.done("secret"):
			return "Открой рычагом решётку на первом ярусе."
		var t:=stage(s,TRACE)
		if not t:return "У мехов возьми клин или поверни зеркало на восток."
		if t==5:return "Луч смотрит на восток. Подними кристалл у воды."
		if t==gap(s):return "Ширина подходит. Вставь клин у воды."
		if t<=3:return "Зазор в %d пальца. Клин на %d. Смена у мехов."%[gap(s),t]
		return "Луч на %s. Разверни на восток и иди к воде."%["север","восток","юг","запад"][t-4]
	match stage(s):
		1:return "Отойди от воды на %.1f м к зеркалу. Натяни канат."%reach(s)
		2:return "Канат натянут. Вытащи Серафима у воды."
		3:return "На мехах дождись «Запереть» и нажми."
		4:return "Воздуха хватит. Подведи бурдюк под крылья у воды."
	return "Под причалом возьми канат у воды или надуй бурдюк."

static func route(l)->String:
	if not in_room(l) or not live(l.g.saga):return ""
	var s=l.g.saga
	if s.tracing and not l.done("secret"):return "secret"
	if not l.sites.has_all(SITES):return ""
	if s.tracing:
		var t:=stage(s,TRACE)
		if t==gap(s) or t==5:return SITES[0]
		return SITES[2 if t>=4 else 1]
	return SITES[[0,2,0,1,0][stage(s)]]

static func positions(l)->Array[Vector2]:
	# The replay layouts move both the lever and the chest. Keep all
	# three footprints clear of traps, exits and the other installations.
	var anchor:=[l.sites.secret.pos,l.data.start,l.sites.chest.pos]
	for a in [anchor[0],l.sites.exit.pos,anchor[2]]:
		for b in [anchor[1],l.sites.exit.pos,anchor[0]]:
			for c in [anchor[2],anchor[1],anchor[0]]:
				if a==b or a==c or b==c:continue
				var points:Array[Vector2]=l.g.saga.witness.Lock148.around(l,[a,b,c],SITES)
				if points.size()!=3:continue
				# A walk to the reflector must pull the line taut even
				# when the player stops at interaction distance.
				for i in 3:
					var j:=(i+1)%3
					if points[i].distance_to(points[j])<6.:continue
					var ordered:Array[Vector2]=[points[i],points[(i+2)%3],points[j]]
					return ordered
	return []

static func titles(s)->Array:
	if not live(s):return ["Берег у прохода","Мехи водолаза","Зеркало"]
	if s.tracing:
		var t:=stage(s,TRACE)
		return ["Вставить клин" if t<=3 else "Поднять кристалл","Сменить клин" if t in [1,2,3] else "Взять клин","Повернуть зеркало"]
	var n:=stage(s)
	return [["Накинуть петлю","Проверить трос","Тянуть канат","Накинуть петлю","Подвести бурдюк"][n],"Качать мехи" if n!=4 else "Стравить воздух","Зеркало"]

static func install(l):
	if not in_room(l):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[REGION,"dungeon",-1])[2]
	var wedge:int=s.witness.history.get(TRACE,[REGION,"dungeon",-1])[2]
	if not live(s) and side<0 and wedge<0:
		for name in SITES:
			if l.sites.has(name):
				if l.target==name:l.stop()
				l.sites[name].node.queue_free()
				l.sites.erase(name)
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
			l.sites[key]={"key":key,"node":node,"pos":points[i],"state":-1,"air":0.,"last":Vector2.INF}
	var n:=stage(s)
	var t:=stage(s,TRACE)
	var state:=n+16*t+128*(side+1)+512*(wedge+1)+2048*int(s.tracing)+4096*int(live(s))
	var labels:=titles(s)
	for i in 3:
		var item:Dictionary=l.sites[SITES[i]]
		if item.state==state:continue
		item.state=state
		item.title=labels[i]
		item.node.mesh=Art.new().build(i,n,t,side,wedge)

# Only a physical crossing away from the pool pulls the rope. Arriving
# from the town at the far end of the room cannot lift the gatekeeper.
static func tick(l,dt:float):
	if not in_room(l) or not l.sites.has_all(SITES):return
	var s=l.g.saga
	if not live(s) or s.tracing or l.g.hp<=0.:return
	var pool:Dictionary=l.sites[SITES[0]]
	var pump:Dictionary=l.sites[SITES[1]]
	var pos:Vector2=l._pos()
	var last:Vector2=pool.last
	pool.last=pos
	if stage(s)==1:
		if last.distance_to(pos)>.65 or last.distance_to(pool.pos)>=reach(s) or pos.distance_to(pool.pos)<reach(s):return
		s.witness.progress[KEY]=2
		install(l)
		l.g.note(hint(s),5.)
		l.g.save_game()
	elif stage(s)==3 and l.near(SITES[1]) and not l.danger():
		pump.air=fmod(pump.air+dt,5.)
		pump.title=("Запереть" if safe(s,pump.air) else "Жди")+" · %d%%"%int(pump.air*20.)
		pump.node.scale.y=.8+.1*pump.air

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not in_room(l) or not l.near(key) or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	var book:Dictionary=s.witness.history
	if not live(s):
		if book.has(TRACE) and (i!=0 or not book.has(KEY)):l.g.note(SIGNS[book[TRACE][2]],6.)
		elif book.has(KEY):l.g.note(AFTER[book[KEY][2]],6.)
		return
	var k:=job(s)
	if k==TRACE and not l.done("secret"):
		l.g.note(hint(s),5.)
		return
	var pool:Dictionary=l.sites[SITES[0]]
	var pump:Dictionary=l.sites[SITES[1]]
	var n:=stage(s,k)
	var side:=-1
	var msg:=""
	if k==TRACE:
		if i==1:n=n%3+1 if n<=3 else 1
		elif i==2:n=4 if n<4 or n==7 else n+1
		elif n==gap(s):side=0
		elif n==5:side=1
		elif n in [1,2,3]:
			msg="Клин проскользнул. Возьми шире." if n<gap(s) else "Клин не входит. Возьми потоньше."
		elif n>=4:msg="Луч ушёл в стену. Поверни зеркало на восток."
	elif i==0:
		if n==2:side=0
		elif n==4:side=1
		else:
			n=1
			pool.last=l._pos()
	elif i==1:
		if n==4:n=0
		elif n==3:
			if safe(s,pump.air):n=4
			else:msg="Воздух ушёл. Дождись надписи «Запереть» и нажми."
		else:n=3
		pump.air=0.
	if n!=3 and k==KEY:pump.node.scale.y=1.
	if side>=0:
		s.witness.progress.erase(k)
		book[k]=[REGION,"dungeon",side]
		s.signal_event("secret" if k==TRACE else "dungeon",REGION,"" if k==TRACE else "0")
	elif n:s.witness.progress[k]=n
	else:s.witness.progress.erase(k)
	install(l)
	if msg.is_empty():msg=hint(s) if side<0 else (SIGNS[side] if k==TRACE else AFTER[side])
	l.g.note(msg,6.)
	l.g.trail.speech.say(l.g.trail,msg,"Серафим")
	l.g.save_game()
	if side>=0 and s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func build(i:int,n:int,t:int,side:int,wedge:int)->Mesh:
		rng.seed=1730+i
		if not i:
			band(0.,0.,.1,.86,.18,STONE_GREY,STONE,16)
			band(0.,0.,.2,.77,.08,WATER_BLUE,WATER,16)
			var lift:=.97 if side>=0 else (.64 if n==2 else .35)
			# A lion mask and a fan of ivory flight feathers break the
			# silhouette against the water from the normal overhead camera.
			stone(U*(lift-.14),Vector3(.24,.29,.18),BRONZE,METAL,9)
			stone(U*(lift+.08),Vector3(.27,.23,.22),BRASS,METAL,10)
			stone(U*(lift+.05)+Z*.19,Vector3(.13,.09,.098),IVORY,CLOTH,7)
			stone(U*(lift+.096)+Z*.26,Vector3(.06,.036,.04),SOOT,STONE,6)
			for d:float in S:
				rod(Vector3(.18*d,lift+.16,0.),Vector3(.22*d,lift+.37,.03),.095,BRASS,METAL,6,.029)
				stone(Vector3(.103*d,lift+.147,.187),Vector3(.05,.035,.029),DARK,STONE,6)
				var p:=X*.23*d+U*lift
				rod(p-U*.18,U*(lift-.12)+Z*.23,.072,BRONZE,METAL,7)
				for j in 5:
					var root:=p+X*.03*d*j-U*.055*j
					var plume:=root+Vector3((.54-.04*j)*d,.48-.109*j,-.33+.16*j)
					stem([root,root.lerp(plume,.45)+U*.044,plume],[.067,.092,.006],IVORY if j%2 else SNOW,CLOTH,7)
				rod(p-U*.16,p-X*.11*d,.096,BRASS,METAL,6)
				var tip:=X*.56*d+Z*.6+U*.28
				if wedge==0 and d>0:tip+=U*.59
				rod(p,tip,.063,SNOW,METAL,5,.014)
			if n in [1,2] or side==0:
				for d:float in S:rod(X*.32*d+U*lift,Z*.79+U*.31,.035,OAK,CLOTH,6)
			if side==1:stone(Z*.29+U*.49,Vector3(.51,.28,.28),BRONZE,CLOTH,8)
			if wedge==0:rod(Z*.64+U*.25,Z*.5+U*.66+X*.45,.12,BRASS,METAL,5,.02)
			var crystal:=Vector3(0.,lift-.05,.4)
			rod(U*(lift-.24),crystal,.065,BRONZE,METAL,6)
			stone(crystal,Vector3(.081,.114,.081),SNOW if wedge==1 else WATER_BLUE,LIGHT,6)
			if wedge==1:rod(crystal,U*.3+X*.78,.055,SNOW,LIGHT,5)
		elif i==1:
			box(0.,.18,0.,1.08,.34,.66,BEAM,WOOD)
			for j in 4:band(0.,0.,.4+j*.14,.44-j*.036,.11,BRONZE if j%2 else OAK,CLOTH,9)
			rod(-X*.58+U*.93,X*.58+U*.93,.071,BRASS,METAL,7)
			if t in [1,2,3]:rod(-X*.43+Z*.4+U*.41,X*.42+Z*.4+U*.41,.066*t,IVORY,WOOD,5,.022)
		else:
			band(0.,0.,.15,.5,.3,STONE_GREY,STONE,9)
			band(0.,0.,.65,.12,.79,BRASS,METAL,8)
			var dir:=Vector3.FORWARD.rotated(U,-PI*.5*(1 if wedge==1 else maxi(0,t-4)))
			rod(U*1.14-dir*.11,U*1.14,.49,BRONZE,METAL,12)
			rod(U*1.14,U*1.14+dir*.025,.42,SNOW if wedge==1 else WATER_BLUE,GLASS,12)
			if t>=4 or wedge==1:rod(U*1.14,U*1.14+dir*.76,.05,IVORY,LIGHT,6)
		return finish()
