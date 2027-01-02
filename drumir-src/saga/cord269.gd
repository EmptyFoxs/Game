extends RefCounted

const ID:=269
const REGION:=0
const KEY:=1078
const ROOMS:=["house","inn"]
const SITES:=["cord269_loop","cord269_book"]
const PEOPLE:=["Мать Миры","Дежурная"]
const AFTER:=[
	"Второй шнурок стянул петельки на раме. Мать Миры слышит родные голоса в окне.",
	"Дежурная вписала в журнал время первого вызова. По этой записи теперь можно открыть дорогу каждому, кто не вернулся."
]
const CROSS:=[Vector2(-.48,-.39),Vector2(.48,.39),Vector2(.48,-.39),Vector2(-.48,.39)]
const DIRECTIONS:=["Слева ↑","Справа ↓","Справа ↑","Слева ↓"]

static func valid(k:int,n:int)->bool:return k==KEY and n in range(5)
static func stage(s,k:int=KEY)->int:
	var n:int=s.witness.progress.get(k,0)
	return n if valid(k,n) and (not n or int(n>2)==s.promise(ID)) else 0
static func result(s,k:int=KEY)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func applies(s)->bool:return s.current()==ID and s.oath and not s.tracing and not s.scout and s.promise(ID)>=0
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s)<0
static func destination(s)->String:return "Таверна · Журнал" if s.promise(ID) else "Дом · Шнурок"
static func hint(s)->String:
	var n:=stage(s)
	if not n:return "У дежурной в таверне остался журнал первых вызовов." if s.promise(ID) else "Попроси второй шнурок у матери Миры в доме у реки."
	return [
		"Зашнуруй раму крестом. Сверху слева иди вправо вниз, затем вверх и влево вниз.",
		"Потяни за свободный конец снизу. Когда узел затянется, подними петлю к верхнему крючку.",
		"Держи лист слева у окна. Когда луч пересечёт подлинную запись, сними оттиск.",
		"Сдвигай копию вверх или вниз. Совмести две строки и поставь печать справа."
	][n-1]

static func route(l)->String:
	if not l.active or l.region!=REGION or not live(l.g.saga):return ""
	var side:int=l.g.saga.promise(ID)
	if l.kind=="city":return ROOMS[side]
	return SITES[side] if l.kind==ROOMS[side] else "exit"

static func install(l):
	if not l.active or l.region!=REGION or not l.sites.has("exit") or l.kind not in ROOMS:return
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
		var p:Vector2=s.witness.Vow253.place(l)
		if not p.is_finite():return
		var node:=MeshInstance3D.new()
		node.name=key
		node.position=Vector3(p.x,0.,p.y)
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
	var a:Dictionary=l.sites[key]
	var n:=stage(s)
	var stamp:=10 if done else n
	if a.state==stamp:return
	a.state=stamp
	a.age=.43 if n==4 else .0
	a.ready=false
	a.step=0
	a.node.mesh=Art.new().build(side,done,n)
	for child in a.node.get_children():child.queue_free()
	a.erase("tool")
	a.marks=[]
	if done:
		a.title="Журнал" if side else "Две петли"
		return
	l.g.castbook.spawn(a.node,PEOPLE[side],Vector2(.84,-.55))
	a.title=PEOPLE[side]
	if n:
		a.tool=s.witness.Evac238.part(a.node,Art.new().tool(n))
		if n==1:
			for j in 3:
				var mark=s.witness.Evac238.part(a.node,Art.new().thread(j))
				mark.visible=false
				a.marks.append(mark)
	tick_local(l,.0)

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.kind not in ROOMS or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var key:String=SITES[ROOMS.find(l.kind)]
	if not l.sites.has(key) or not stage(s):return
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	var top:=d.distance_to(Vector2.UP*.59)<.26
	var low:=d.distance_to(Vector2.DOWN*.59)<.26
	match stage(s):
		1:
			if d.length()>1.1:a.step=0
			if a.step<4 and d.distance_to(CROSS[a.step])<.265:a.step+=1
			for j in 3:a.marks[j].visible=a.step>j+1
			var p:Vector2=CROSS[mini(3,a.step)]
			a.tool.position=Vector3(p.x,1.13-p.y,-.29)
			a.ready=a.step==4 and d.distance_to(CROSS[3])<.27
			a.title="Завязать" if a.ready else DIRECTIONS[mini(3,a.step)]
		2:
			if d.length()>1.04 or absf(d.x)>.37:a.step=0
			if not a.step:
				a.age=minf(.89,a.age+dt) if low else .0
				if a.age>.87:a.step=1
			a.tool.position=Vector3(.0,1.13-clampf(d.y,-.52,.52) if a.step else .61,-.29)
			a.ready=a.step and top
			a.title="Повесить" if a.ready else "Вверх" if a.step else "Тяни" if low else "Вниз"
		3:
			a.age+=dt
			var left:=d.distance_to(Vector2.LEFT*.58)<.27
			var light:=.47*sin(a.age*2.4)
			a.tool.position=Vector3(-.31,1.13+light,-.26)
			a.ready=left and absf(light)<.16
			a.title="Скопировать" if a.ready else "Жди" if left else "Влево"
		4:
			a.age=clampf(a.age+dt*.52*(int(top)-int(low)),-.47,.47)
			a.tool.position=Vector3(.31,1.13+a.age,-.26)
			a.ready=absf(a.age)<.125 and d.distance_to(Vector2.RIGHT*.58)<.27
			a.title="Печать" if a.ready else "Вправо" if absf(a.age)<.125 else "Вниз" if a.age>0 else "Вверх"

static func use(l,key:String):
	if not l.active or l.region!=REGION or l.kind not in ROOMS or key!=SITES[ROOMS.find(l.kind)] or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var side:=SITES.find(key)
	if result(s)==side:
		l.g.note(AFTER[side],6.)
		return
	if not live(s) or side!=s.promise(ID):return
	var n:=stage(s)
	tick_local(l,.0)
	if n and not l.sites[key].ready:
		l.g.note(hint(s),6.)
		return
	if not n or n%2:
		s.witness.progress[KEY]=n+1 if n else 1+2*side
		install(l)
		l.g.note(hint(s),6.)
	else:
		s.witness.progress.erase(KEY)
		s.witness.history[KEY]=[REGION,l.kind,side]
		s.signal_event("room",REGION,l.kind)
		install(l)
		l.g.note(AFTER[side],6.)
		l.g.trail.speech.say(l.g.trail,AFTER[side],PEOPLE[side])
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func stitch(j:int):
		var p:Vector2=CROSS[j]
		var q:Vector2=CROSS[j+1]
		rod(Vector3(p.x,1.13-p.y,-.33),Vector3(q.x,1.13-q.y,-.33),.038,WATER_BLUE,CLOTH)

	func thread(j:int)->Mesh:
		stitch(j)
		return finish()

	func tool(n:int)->Mesh:
		if n<3:jewel(.0,.0,.0,.099,FIRE,LIGHT)
		else:box(.0,.0,.0,.52,.064,.045,FIRE if n==3 else ROSE,LIGHT)
		return finish()

	func build(side:int,done:bool,n:int)->Mesh:
		for d:float in S:box(.66*d,.93,-.48,.096,1.86,.11,BEAM,WOOD)
		box(.0,.47,-.48,1.38,.095,.19,OAK,WOOD)
		box(.0,1.82,-.48,1.38,.095,.19,OAK,WOOD)
		if side:
			for d:float in S:
				box(.31*d,1.13,-.45,.59,1.16,.067,IVORY,CLOTH)
				for j in 7:box(.31*d,.68+.15*j,-.39,.43,.027,.03,BRONZE,WOOD)
			box(-.31,1.13,-.35,.5,.052,.038,ROSE,CLOTH)
			if done:
				box(.31,1.13,-.35,.5,.052,.038,ROSE,CLOTH)
				jewel(.49,.88,-.33,.12,FIRE,LIGHT)
		else:
			box(.0,1.13,-.48,1.24,1.22,.042,DARK,GLASS)
			for p:Vector2 in CROSS:jewel(p.x,1.13-p.y,-.35,.071,BRASS,METAL)
			if n==2 or done:
				for j in 3:stitch(j)
			if done:
				rod(-.48*X+.74*U-.33*Z,1.69*U-.3*Z,.037,WATER_BLUE,CLOTH)
				jewel(.0,1.69,-.3,.11,SNOW,LIGHT)
		return finish()
