extends RefCounted

# The car brake and the climbing hooks share one cable. The counterweight
# pays a notch back on a loaded drum, but releases the hooks on a free line.
const ID:=159
const KEY:=637
const REGION:=32
const SITES:=["winch159_brake","winch159_drum","winch159_stone","winch159_hooks"]
const AFTER:=["Люлька снова ходит. Носильщики приняли трос.","Крюки рухнули в овраг. Снизу на стену не забраться."]
const BRAKE:=1
const CAUGHT:=5
const PRIMED:=6

static func valid(n:int)->bool:return n>=0 and n<=PRIMED
static func stage(s)->int:return s.witness.progress.get(KEY,0)
static func mark(s)->int:return 2 if s.witness.history.get(633)==[10,"forge",1] else 3

static func live(s)->bool:
	return s.active and s.current()==ID and s.tracing and not s.receipt and not s.ready() and not s.witness.history.has(KEY)

static func in_room(l)->bool:
	return l.active and l.kind=="dungeon" and l.region==REGION and l.level==0 and not l.vault and not l.annex

static func hint(s)->String:
	var n:=stage(s)
	if n==CAUGHT:return "Крюки зажаты. Выбей чеку из противовеса."
	if n==PRIMED:return "Трос натянут. Срежь захваты у крюков."
	if n==0:
		if in_room(s.g.locals) and s.g.locals.done("secret"):return "Зажми тормоз люльки или перехвати крюки."
		return "Подними решётку для люльки или перехвати крюки у входа."
	if in_room(s.g.locals) and not s.g.locals.done("secret"):return "Тормоз зажат. Подними решётку или ослабь трос для крюков."
	if n-BRAKE==mark(s):return "Люлька у настила. Отпусти тормоз."
	if n-BRAKE>mark(s):return "Выше метки. Опусти противовес на зубец."
	return "Тормоз держит. Подтяни барабан до метки %d. Сейчас %d."%[mark(s),n-BRAKE]

static func route(l)->String:
	if not in_room(l) or not l.sites.has_all(SITES) or not live(l.g.saga):return ""
	var s=l.g.saga
	var n:=stage(s)
	if n==0:return SITES[0] if l.done("secret") else "secret"
	if n==CAUGHT:return SITES[2]
	if n==PRIMED:return SITES[3]
	if not l.done("secret"):return "secret"
	if n-BRAKE==mark(s):return SITES[0]
	return SITES[1 if n-BRAKE<mark(s) else 2]

static func title(i:int,n:int,side:int,goal:int)->String:
	if side>=0:return ["Люлька у настила" if not side else "Пустая люлька","Стопор","Противовес","Срезанный трос" if side else "Свёрнутые крюки"][i]
	if i==0:
		if not n:return "Зажать тормоз"
		if n-BRAKE==goal:return "Отпустить тормоз"
		return "Ослабить трос"
	if i==1:return "Барабан %d из %d"%[n-BRAKE if n in range(1,5) else 0,goal]
	if i==2:return "Выбить чеку" if n==CAUGHT else "Противовес"
	if n==PRIMED:return "Срезать захваты"
	return "Отцепить крюки" if n==CAUGHT else "Перехватить крюки"

static func install(l):
	if not in_room(l):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[REGION,"dungeon",-1])[2]
	if side<0 and not live(s):
		for k in SITES:
			if not l.sites.has(k):continue
			if l.target==k:l.stop()
			l.sites[k].node.queue_free()
			l.sites.erase(k)
		return
	if not l.sites.has_all(SITES):
		var anchors:=[l.sites.secret.pos,l.sites.chest.pos,l.sites.exit.pos,l.data.start]
		var points:Array[Vector2]=s.witness.Lock148.around(l,anchors)
		if points.size()!=4:
			anchors[1]=l.sites.chest2.pos
			points=s.witness.Lock148.around(l,anchors)
		if points.size()!=4:return
		for i in 4:
			var k:String=SITES[i]
			var node:=MeshInstance3D.new()
			node.name=k
			node.position=Vector3(points[i].x,0.,points[i].y)
			node.material_override=l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[k]={"key":k,"node":node,"pos":points[i],"state":-1}
	var n:=stage(s)
	var goal:=mark(s)
	var stamp:=n+8*(side+1)+goal*32
	for i in 4:
		var item:Dictionary=l.sites[SITES[i]]
		if item.state==stamp:continue
		item.title=title(i,n,side,goal)
		item.node.mesh=Art.new().build(i,n,side,goal)
		item.state=stamp

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not in_room(l) or not l.sites.has(key) or not l.near(key) or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if s.witness.history.has(KEY):
		l.g.note(AFTER[s.witness.history[KEY][2]],5.)
		return
	if not live(s):return
	var n:=stage(s)
	var side:=-1
	match i:
		0:
			if n==0:
				if l.done("secret"):n=BRAKE
			elif n-BRAKE==mark(s) and l.done("secret"):side=0
			else:n=0
		1:
			if n in [1,2,3] and l.done("secret"):n+=1
		2:
			if n==CAUGHT:n=PRIMED
			elif n in [2,3,4]:n-=1
		3:
			if n==PRIMED:side=1
			elif n==CAUGHT:n=0
			elif n==0:n=CAUGHT
	if side>=0:
		s.witness.progress.erase(KEY)
		s.witness.history[KEY]=[REGION,"dungeon",side]
		s.signal_event("secret",REGION,key)
	elif n:s.witness.progress[KEY]=n
	else:s.witness.progress.erase(KEY)
	install(l)
	var msg:String=AFTER[side] if side>=0 else hint(s)
	l.g.note(msg,6.)
	l.g.trail.speech.say(l.g.trail,msg,"Младкор")
	l.g.save_game()
	if side>=0 and s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func build(i:int,n:int,side:int,goal:int)->Mesh:
		rng.seed=1590+i
		var steps:=goal if side==0 else (n-1 if n in range(1,5) else 0)
		if i==0:
			for x in S:ashlar(Vector3(x*.56,.86,0),Vector3(.08,.86,.12),.02,BEAM,WOOD)
			ashlar(U*1.7,Vector3(.72,.1,.13),.025,OAK,WOOD)
			var height:=.17+.31*steps
			ashlar(U*height,Vector3(.47,.07,.35),.02,OAK,WOOD)
			for x in S:
				for z in S:rod(Vector3(.43*x,height,.3*z),Vector3(.32*x,1.62,0),.032,BRASS,METAL,5)
			if side==0:ashlar(U*(height+.2),Vector3(.27,.14,.18),.02,PINE,CLOTH)
			rod(Vector3(.61,.6,.13),Vector3(.61,1.04,.22 if n in range(1,5) else .6),.06,ROSE,METAL,6)
		elif i==1:
			for x in S:ashlar(Vector3(.42*x,.44,0),Vector3(.07,.44,.25),.02,OAK,WOOD)
			rod(U*.8-X*.62,U*.8+X*.62,.22,IRON,METAL,10)
			for j in goal:
				var p:=U*.8+X*(.22*(j-.9))
				rod(p-.08*X,p+.08*X,.27,BRASS if j<steps else BEAM,WOOD,10)
			var q:=U*.8+X*.63
			var arm:=q+Vector3(0,cos(steps*1.5),sin(steps*1.5))*.52
			rod(q,arm,.045,BRASS,METAL,6)
			rod(arm,arm+.25*X,.06,ROSE,WOOD,6)
		elif i==2:
			var lift:=.0 if side==1 or n==6 else .77-.21*steps
			ashlar(Z*(-.38)+U*.84,Vector3(.12,.84,.12),.02,BEAM,WOOD)
			rod(Z*(-.38)+U*1.58,U*1.58,.09,IRON,METAL,6)
			rod(U*1.58,U*(lift+.56),.038,BRASS,METAL,6)
			ashlar(U*(lift+.31),Vector3(.34,.3,.26),.06,STONE_GREY,STONE)
			if n!=6 and side!=1:rod(Vector3(-.45,lift+.31,.13),Vector3(.52,lift+.31,.13),.056,ROSE,METAL,6)
		else:
			ashlar(U*.22,Vector3(.6,.18,.28),.04,BEAM,WOOD)
			for x in S:
				var hook:=Vector3(.27*x,.43,.12)
				if side==1:
					rod(hook,hook+Vector3(.12*x,.21,.06),.04,BRASS,WOOD,5)
					continue
				var bend:=hook+U*(.18 if side==0 else .46)
				rod(bend,bend+U*.68,.036,BRASS,WOOD,5)
				rod(bend,hook,.067,IRON,METAL,6)
				rod(hook,hook+X*.21*x,.064,IRON,METAL,6)
				rod(hook+X*.21*x,hook+X*.22*x+U*.2,.065,BRASS,METAL,6,.01)
			if n>=5:rod(Vector3(-.58,.59,0),Vector3(.58,.59,0),.071,ROSE if n==6 else BRASS,METAL,6)
		return finish()
