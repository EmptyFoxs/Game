extends RefCounted

# Free the adamant pin at the slab. A partial wash survives an empty flask.
# The dry route needs real separation between the tongs and their handle.
const ID:=161
const KEY:=644
const REGION:=10
const SITES:=["pin161_dais","pin161_well","pin161_tongs"]
const AFTER:=[
	"Вода смыла налёт. Макария вернула пружину на ось. Павший узнал заколку и разжал пальцы.",
	"Клещи подняли петлю вместе с осколком. Макария скрепила заколку проволокой. Павший узнал её и остановился."
]
const WATER:=1
const HALF:=2
const REFILL:=3
const TOOL:=4
const PULL:=5
const LOOSE:=6
const CLEAN:=7

static func valid(n:int)->bool:return n>=0 and n<=CLEAN
static func stage(s)->int:return s.witness.progress.get(KEY,0)
static func live(s)->bool:
	return s.active and s.current()==ID and not s.receipt and not s.tracing and not s.oath and not s.scout and not s.ready() and not s.witness.history.has(KEY)
static func in_room(l)->bool:
	return l.active and l.kind=="dungeon" and l.region==REGION and l.level==0 and not l.annex and not l.vault

static func full(s)->bool:
	return s.witness.history.get(640)==[32,"city",0] or s.witness.history.get(645)==[10,"dungeon",0]
static func purchase(s)->bool:
	return s.witness.history.get(640)==[32,"city",1]
static func reach(s)->float:
	return 2.5 if purchase(s) else 3.65

static func hint(s)->String:
	match stage(s):
		WATER,REFILL:return "Вода набрана. Промой петлю у расколотой плиты."
		HALF:return "Зелёный налёт остался. Наполни флягу в колодце ещё раз."
		TOOL:return "Зацепи клещами петлю в трещине плиты."
		PULL:return "Отойди от плиты на %s м. Тяни по прямой, не задевай стены."%("2,5" if purchase(s) else "3,65")
		LOOSE:return "Петля вышла из камня. Забери заколку с плиты."
		CLEAN:return "Видна ось. На краю плиты защёлкни пружину."
	if full(s):return "Одной промывки хватит. Набери воды или возьми клещи."
	if purchase(s):return "Страховка от люльки сократит рывок. Возьми клещи или набери воды."
	return "Промой петлю водой из колодца или вытяни её клещами на тросе."

static func route(l)->String:
	if not in_room(l) or not l.sites.has_all(SITES) or not live(l.g.saga):return ""
	var s=l.g.saga
	match stage(s):
		0:return SITES[2] if purchase(s) else SITES[1]
		HALF:return SITES[1]
		PULL:
			var p:Vector2=l.sites[SITES[0]].pos
			for i in [2,1]:
				var q:Vector2=l.sites[SITES[i]].pos
				if p.distance_to(q)>reach(s)+1. and l.clear_path(p,q,.2):return SITES[i]
			return SITES[2]
	return SITES[0]

static func positions(l)->Array[Vector2]:
	# Reserve the four investigation stations even when the player
	# chooses to take the pin before following the optional lead.
	var reserved:Array[Vector2]=[]
	if not l.sites.has_all(l.g.saga.witness.Acid.SITES):
		reserved=l.g.saga.witness.Acid.positions(l)
	var anchors:=[l.sites.exit.pos,l.data.start,l.sites.secret.pos,l.sites.chest2.pos,l.sites.chest.pos]
	for a in anchors:
		for b in anchors:
			if b==a:continue
			for c in anchors:
				if c==a or c==b:continue
				var points:Array[Vector2]=l.g.saga.witness.Lock148.around(l,[a,b,c],[],reserved)
				if points.size()==3:return points
	return []

static func title(i:int,n:int,side:int,s)->String:
	if side>=0:return ["Чистая ось" if not side else "Осколок плиты","Колодец","Клещи"][i]
	if i==1:return "Взять кувшин" if full(s) else "Набрать флягу"
	if i==2:return "Клещи с блоком" if purchase(s) else "Клещи на тросе"
	match n:
		WATER,REFILL:return "Промыть петлю"
		TOOL:return "Зацепить петлю"
		PULL:return "Снять клещи"
		LOOSE:return "Забрать заколку"
		CLEAN:return "Вернуть пружину"
	return "Заколка в камне"

static func install(l):
	if not in_room(l):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[REGION,"dungeon",-1])[2]
	if side<0 and not live(s):
		for key in SITES:
			if not l.sites.has(key):continue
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
			node.position=Vector3(points[i].x,0.,points[i].y)
			node.material_override=l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"key":key,"node":node,"pos":points[i],"state":-1}
	var n:=stage(s)
	var stamp:=n+8*(side+1)+32*int(full(s))+64*int(purchase(s))
	for i in 3:
		var item:Dictionary=l.sites[SITES[i]]
		if item.state==stamp:continue
		item.title=title(i,n,side,s)
		item.node.mesh=Art.new().build(i,n,side,purchase(s))
		item.state=stamp
	var base:MeshInstance3D=l.sites[SITES[0]].node
	var line:=base.get_node_or_null("Pull") as MeshInstance3D
	if line:line.visible=n==PULL
	if n==PULL and line==null:
		line=MeshInstance3D.new()
		line.name="Pull"
		line.mesh=Art.new().cord()
		line.material_override=base.material_override
		line.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		line.hide()
		base.add_child(line)

static func tick(l):
	var s=l.g.saga
	if stage(s)!=PULL or not in_room(l) or not live(s) or l.g.hp<=0.:return
	var slab:Dictionary=l.sites[SITES[0]]
	var p:Vector2=l._pos()
	var d:Vector2=p-slab.pos
	var line:MeshInstance3D=slab.node.get_node("Pull")
	# Re-entering the floor far away cannot pull the pin for the player.
	if d.length()>reach(s)+.8 or not l.clear_path(slab.pos,p,.01):
		s.witness.progress[KEY]=TOOL
		install(l)
		l.g.note("Трос соскочил. Зацепи петлю ещё раз.",4.)
		l.g.save_game()
	elif d.length()>=reach(s):
		s.witness.progress[KEY]=LOOSE
		install(l)
		l.g.note(hint(s),5.)
		l.g.save_game()
	else:
		line.visible=d.length_squared()>.01
		if line.visible:
			var facing:=Basis.looking_at(Vector3(d.x,0.,d.y),Vector3.UP)
			line.transform=Transform3D(facing.scaled_local(Vector3(1.,1.,d.length())),Vector3.UP*.92)

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not in_room(l) or not l.near(key) or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if s.witness.history.has(KEY):
		l.g.note(AFTER[s.witness.history[KEY][2]],6.)
		return
	if not live(s):return
	var n:=stage(s)
	var side:=-1
	if i==0:
		match n:
			WATER:n=CLEAN if full(s) else HALF
			REFILL:n=CLEAN
			TOOL:n=PULL
			PULL:n=TOOL
			LOOSE:side=1
			CLEAN:side=0
	elif n not in [LOOSE,CLEAN,PULL]:
		if i==2:n=TOOL
		elif n in [HALF,REFILL]:n=REFILL
		else:n=WATER
	if side>=0:
		s.witness.progress.erase(KEY)
		s.witness.history[KEY]=[REGION,"dungeon",side]
		s.signal_event("dungeon",REGION,"0")
	elif n:s.witness.progress[KEY]=n
	install(l)
	var msg:String=AFTER[side] if side>=0 else hint(s)
	l.g.note(msg,6.)
	l.g.trail.speech.say(l.g.trail,msg,"Макария")
	l.g.save_game()
	if side>=0 and s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	const CLAY:=Color("ae5635")
	const ACID:=Color("a2c846")
	func cord()->Mesh:
		rod(Vector3.ZERO,-Z,.032,BRASS,CLOTH,6)
		return finish()
	func jaws(at:Vector3):
		for x:float in S:
			rod(at+Vector3(.14*x,-.26,0.),at,.052,IRON,METAL,6)
			rod(at,at+Vector3(-.18*x,.52,0.),.058,BRASS,METAL,6)
		rod(at-.1*Z,at+.1*Z,.083,BRONZE,METAL,7)
	func build(i:int,n:int,side:int,pulley:bool)->Mesh:
		rng.seed=1610+i
		if i==0:
			for x:float in S:
				var at:=Vector3(x*(.48 if side==1 or n==LOOSE else .31),.26,0.)
				stone(at,Vector3(.36,.33,.47),CLAY,STONE,8)
			if n in [WATER,REFILL,TOOL,PULL,HALF,0] and side<0:
				stone(U*.56,Vector3(.16 if n==HALF else .37,.042,.24),ACID,METAL,8)
			if side<0:
				var point:=U*(.89 if n==LOOSE else .65)
				rod(point-.31*X,point+.34*X,.047,IVORY,METAL,6,.009)
				for j in 8:
					var a:=j*TAU/8.
					var b:=a+TAU/8.
					var arc:=point-.24*X+.16*U
					rod(arc+Vector3(cos(a),sin(a),0.)*.16,arc+Vector3(cos(b),sin(b),0.)*.16,.042,BRASS,METAL,6)
				stone(point+Vector3(-.24,.16,0),Vector3(.087,.113,.081),WATER_BLUE,GLASS,7)
			if n==PULL:jaws(U*.9)
			if side==1:jaws(U*.44+X*.3)
			if side==0:rod(U*.61-X*.42,U*.61+X*.42,.042,BRASS,METAL,7)
		elif i==1:
			rod(U*.03,U*.53,.53,CLAY,STONE,10)
			rod(U*.54,U*.59,.44,WATER_BLUE,METAL,10)
			for x:float in S:ashlar(Vector3(.51*x,.84,0.),Vector3(.06,.84,.09),.02,OAK,WOOD)
			rod(U*1.54-X*.65,U*1.54+X*.65,.073,BEAM,WOOD,8)
			rod(U*1.54,U*.94,.032,IVORY,CLOTH,5)
			if n not in [WATER,REFILL]:rod(U*.71,U*.94,.16,BRASS,METAL,9,.2)
		else:
			ashlar(U*.34,Vector3(.47,.3,.32),.06,BEAM,WOOD)
			for x:float in S:rod(.31*X*x+U*.61,U*1.51,.055,OAK,WOOD,6)
			if pulley:rod(U*1.5-Z*.12,U*1.5+Z*.12,.159,BRASS,METAL,8)
			if n not in [TOOL,PULL,LOOSE] and side!=1:jaws(U*.91+Z*.17)
		return finish()
