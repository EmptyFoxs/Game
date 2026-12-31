extends RefCounted

# Two connected channels share six measures. A pinned distributor isolates
# the wheel from the shutters and makes the order of opening matter.
const ID:=157
const KEY:=628
const REGION:=10
const SITES:=["sluice157_west","sluice157_east","sluice157_drain","sluice157_wheel"]
const AFTER:=[
	"Вода ушла в каньон. Проход под печами открыт.",
	"Оба сада напоены. Под печами остался сухой ход."
]

static func valid(n:int)->bool:return n>=0 and n<=7

static func stage(s)->int:
	var n:int=s.witness.progress.get(KEY,0)
	return n if valid(n) else 0

static func live(s)->bool:
	return s.active and s.current()==ID and not s.tracing and not s.oath and not s.scout and not s.receipt and not s.ready() and not s.witness.history.has(KEY)

static func in_room(l)->bool:
	return l.active and l.kind=="dungeon" and l.region==REGION and l.level==0 and not l.vault and not l.annex

static func target(s)->int:
	return 2 if s.witness.history.get(624)==[3,"dungeon",1] else 4

static func west(n:int,goal:int)->int:
	return 3 if not n else (goal if n>=6 else n)

static func hint(s)->String:
	var n:=stage(s)
	if n==6:return "Колесо — в каньон. Западный затвор — в сады."
	if n==7:return "Верхний сад полит. Открой восточный затвор ниже по склону."
	var goal:=target(s)
	var w:=west(n,goal)
	if w==goal:return "Уровень у рисок. Закрепи заслонку на водоотводе."
	var source:="Проводник" if goal==2 else "План Стаса"
	return "%s · %d/%d. Сейчас %d/%d. Открой %s затвор."%[source,goal,6-goal,w,6-w,"западный" if w<goal else "восточный"]

static func route(l)->String:
	if not in_room(l) or not l.sites.has_all(SITES) or not live(l.g.saga):return ""
	var s=l.g.saga
	var n:=stage(s)
	if n==6:return SITES[3]
	if n==7:return SITES[1]
	var w:=west(n,target(s))
	if w==target(s):return SITES[2]
	return SITES[int(w>target(s))]

static func title(i:int,n:int,side:int,goal:int)->String:
	if side==0:return ["Сухой рукав","Сухой рукав","Открытый ход","Струя в каньон"][i]
	if side==1:return ["Верхний сад","Нижний сад","Открытый ход","Тихое колесо"][i]
	if n==7:return ["Сад полит","Полить нижний сад","Разводка","Тихое колесо"][i]
	if n==6:return ["Полить сады","Нижний сад","Разводка","Сброс в каньон"][i]
	var w:=west(n,goal)
	return ["Запад · %d из %d"%[w,goal],"Восток · %d из %d"%[6-w,6-goal],"Зажать заслонку","Колесо"][i]

static func positions(l)->Array[Vector2]:
	var anchors:=[l.sites.chest.pos,l.sites.secret.pos,l.data.start,l.sites.exit.pos]
	for i in 4:
		var points:Array[Vector2]=l.g.saga.witness.Lock148.around(l,anchors)
		if points.size()==4:return points
		anchors.append(anchors.pop_front())
	return []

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
	var n:=stage(s)
	if not l.sites.has_all(SITES):
		var points:=positions(l)
		if points.size()!=4:return
		for i in 4:
			var key:String=SITES[i]
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(points[i].x,0.,points[i].y)
			node.material_override=l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"key":key,"node":node,"pos":points[i],"state":-1}
	for i in 4:
		var item:Dictionary=l.sites[SITES[i]]
		var mark:=n|(target(s)<<8)|((side+1)<<5)
		if item.state==mark:continue
		item.title=title(i,n,side,target(s))
		item.node.mesh=Art.new().build(i,n,side,target(s))
		item.state=mark

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not in_room(l) or not l.sites.has(key) or not l.near(key):return
	var s=l.g.saga
	if s.witness.history.has(KEY):
		l.g.note(AFTER[s.witness.history[KEY][2]],5.)
		return
	if not live(s):return
	var n:=stage(s)
	if (n==6 and i==3) or (n==7 and i==1):
		var side:=int(i==1)
		s.witness.history[KEY]=[REGION,"dungeon",side]
		s.witness.progress.erase(KEY)
		s.signal_event("secret",REGION,key)
		install(l)
		l.g.note(AFTER[side],6.)
		l.g.trail.speech.say(l.g.trail,AFTER[side],"Ауле")
		l.g.save_game()
		if s.ready():s.open()
		return
	if n<6:
		var w:=west(n,target(s))
		if i<2:n=clampi(w+1-2*i,1,5)
		elif i==2 and w==target(s):n=6
	elif n==6 and i==0:n=7
	if n!=stage(s):
		s.witness.progress[KEY]=n
		install(l)
		l.g.save_game()
	l.g.note(hint(s),7.)
	l.g.trail.speech.say(l.g.trail,hint(s),"Ауле")

class Art extends "res://craft24/geometry.gd":
	const FLOW_COLOR:=Color("37baca")
	const CLAY:=Color("aa603f")
	func build(i:int,n:int,side:int,goal:int)->Mesh:
		rng.seed=1570+i
		if i<2:
			var w:=3 if not n else (goal if n>=6 else n)
			var level:=w if i==0 else 6-w
			if side==0:level=0
			if side==1 or (i==0 and n==7):level=1
			ashlar(U*.09,Vector3(.55,.09,.46),.04,CLAY,STONE)
			for x in S:
				ashlar(Vector3(.49*x,.55,0),Vector3(.07,.48,.45),.03,CLAY,STONE)
			ashlar(Vector3(0,.56,-.4),Vector3(.45,.46,.06),.02,OAK,WOOD)
			if level:ashlar(U*(.18+.07*level),Vector3(.414,.07*level,.33),.018,FLOW_COLOR,METAL)
			var mark:=goal if i==0 else 6-goal
			for j in range(1,6):
				rod(Vector3(.36,.18+.14*j,.46),Vector3(.56,.18+.14*j,.46),.032 if j==mark else .014,BRASS if j==mark else OAK,METAL,5)
			if side==1 or (i==0 and n==7):
				for x in S:
					rod(Vector3(.17*x,.3,.1),Vector3(.36*x,.92,.1),.07,Color("94bd4a"),CLOTH,5)
		elif i==2:
			for x in S:ashlar(Vector3(x*.43,.56,0),Vector3(.12,.56,.25),.035,CLAY,STONE)
			ashlar(U*1.15,Vector3(.61,.075,.27),.03,CLAY,STONE)
			ashlar(U*(1.15 if n>=6 or side>=0 else .43),Vector3(.33,.39,.075),.02,OAK,WOOD)
			rod(Vector3(0,.73,.21),Vector3(.47 if n>=6 or side>=0 else -.47,1.12,.25),.055,BRASS,METAL,7)
		else:
			ashlar(U*.38,Vector3(.14,.38,.18),.04,OAK,WOOD)
			rod(U*.81-Z*.34,U*.81+Z*.31,.088,BRASS,METAL,8)
			for j in 10:
				var a:=j*TAU/10.
				var centre:=U*.81+Z*.25
				var end:=centre+Vector3(cos(a),sin(a),0.)*.65
				rod(centre,end,.033,OAK,WOOD,5)
				rod(end,end-Z*.41,.084,BRASS,METAL,6)
			if side==0:rod(Vector3(-.62,1.49,0),Vector3(-.62,.05,.31),.12,FLOW_COLOR,METAL,7)
		return finish()
