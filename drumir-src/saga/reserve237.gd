extends RefCounted

const ID:=237
const REGION:=34
const KEY:=948
const TRACE:=949
const SITES:=["reserve237_source","reserve237_sink","reserve237_cache"]
const ARC:=[Vector2(-.57,0.),Vector2(-.4,-.4),Vector2(0.,-.57),Vector2(.4,-.4),Vector2(.57,0.)]
const BALANCE:=Vector2(-.5,.32)
const AFTER:=[
	"Медная дуга минует дыру в кладке. По наружной шине идёт ток к щиту.",
	"Свинцовый груз уравновесил затвор. Сила течёт обратно, от нижнего бака к стене."
]
const SIGNS:=[
	"Луч из ларца лёг на нижние ступени. Дозорные видят, куда отступать.",
	"Под крышкой четыре меры из восьми. Этого хватит на второй запуск щита."
]

static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=4) or (k==TRACE and n<=3))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0
static func room(l)->bool:
	return l.active and l.region==REGION and l.kind=="dungeon" and not l.level and not l.vault and not l.annex and l.sites.has_all(["exit","secret","chest"])

static func hint(s)->String:
	if s.tracing:
		if not room(s.g.locals) or not s.g.locals.done("chest"):return "На первом ярусе открой сундук у голубого ларца."
		return [
			"Открой голубой ларец Ноля Пятого рядом с сундуком.",
			"Слева сними отражатель, справа открой мерник.",
			"От ларца шагни к выходу. Совмести луч с белой стрелкой.",
			"Слева добавь три меры, справа слей две. В центре запечатай четыре."
		][stage(s,TRACE)]
	return [
		"В нефе начни от истока или пусти ток обратно от приёмника.",
		"Отнеси медную шину от истока к приёмнику.",
		"Отнеси груз от приёмника к истоку для обратной подачи.",
		"Обогни пробой по золотым меткам слева направо. Не срезай через центр.",
		"У истока встань на свинцовую плиту слева и удержи затвор."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not l.active or l.region!=REGION or not live(s):return ""
	if l.kind=="city":return "dungeon"
	if not room(l):return "exit"
	if s.tracing:return SITES[2] if l.done("chest") else "chest"
	return SITES[stage(s)%2]

static func positions(l)->Array[Vector2]:
	var points:Array[Vector2]=[]
	for anchor in ["down","secret","chest"]:
		for k in [anchor,"relic","exit","draft","chest2","chest","secret"]:
			if not l.sites.has(k):continue
			var found:Array[Vector2]=l.g.saga.witness.Lock148.around(l,[l.sites[k].pos],SITES,points)
			if not found.is_empty():
				points.append(found[0])
				break
	return points

static func install(l):
	if not room(l):return
	var s=l.g.saga
	var now:=live(s)
	var points:Array[Vector2]=[]
	for i in 3:
		var key:String=SITES[i]
		var k:=TRACE if i==2 else KEY
		var side:=result(s,k)
		if not now and side<0:
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			if points.is_empty():points=positions(l)
			if points.size()!=3:return
			var p:=points[i]
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			var tool:=MeshInstance3D.new()
			tool.material_override=node.material_override
			tool.cast_shadow=node.cast_shadow
			node.add_child(tool)
			l.sites[key]={"node":node,"tool":tool,"pos":p,"key":key,"state":-1}
		var a:Dictionary=l.sites[key]
		var n:=stage(s,k) if now and k==job(s) else 0
		var mark:=10*(side+1)+n
		if a.state==mark:continue
		a.state=mark
		a.ready=false
		a.age=0.
		a.stroke=0
		a.amount=0
		var toward:Vector2=a.pos.direction_to(l.sites.exit.pos)
		a.heading=toward
		a.node.mesh=Art.new().build(i,n,side,toward)
		a.tool.visible=(i==2 and n>=2) or (n>=3 and i==n%2 and i<2)
		a.tool.position=Vector3.ZERO
		a.tool.rotation=Vector3.ZERO
		if a.tool.visible:a.tool.mesh=Art.new().moving(i,n)
		if side>=0:a.title=(["Путь дозора","Ползапаса"] if i==2 else ["Обвод","Противовес"])[side]
		elif i==2:a.title=["Ларец","Выбрать","Направить","Мерник"][n]
		elif i:a.title=["Приёмник","Примерить","К истоку","Обогнуть","Приёмник"][n]
		else:a.title=["Исток","К приёмнику","Подвесить","Исток","Уравновесить"][n]

static func tick_local(l,dt:float):
	if not room(l) or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var n:=stage(s,job(s))
	if not n or (not s.tracing and n<3):return
	var key:String=SITES[2 if s.tracing else n%2]
	if not l.sites.has(key):return
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	if not s.tracing:
		if n==3:
			if a.ready:return
			if d.length()<.27 or d.length()>1.12:a.stroke=0
			if d.distance_to(ARC[a.stroke])<.265:a.stroke+=1
			a.ready=a.stroke==ARC.size()
			var p:Vector2=ARC[mini(a.stroke,ARC.size()-1)]
			a.tool.position=Vector3(p.x,.1,p.y)
			a.title="Замкнуть" if a.ready else "Обвод %d/5"%a.stroke
		else:
			a.age=clampf(a.age+dt*(1. if d.distance_to(BALANCE)<.3 else -2.),0.,1.25)
			a.ready=a.age>=1.25
			a.tool.position.y=1.33-a.age*.58
			a.title="Открыть" if a.ready else "Груз %d%%"%int(a.age*80.)
	elif n==1:a.title="Снять зеркало" if d.x<-.27 else "Открыть кран" if d.x>.27 else "Выбрать"
	elif n==2:
		a.ready=d.length()>.33 and d.length()<1.06 and d.normalized().dot(a.heading)>.91
		a.tool.rotation.y=atan2(d.x,d.y)
		a.title="Закрепить" if a.ready else "К выходу"
	else:
		a.ready=a.amount==4 and d.length()<.28
		a.tool.position.y=.67+a.amount*.082
		a.title="Запечатать" if a.ready else ("%d/8 "%a.amount)+("+3" if d.x<-.27 else "−2" if d.x>.27 else "Нужно 4")

static func advance(l,n:int):
	var s=l.g.saga
	s.witness.progress[job(s)]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=job(s)
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	if k==KEY:s.signal_event("dungeon",REGION,"0")
	else:s.signal_event("chest",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Ноль Пятый")
	l.g.save_game()
	if s.ready():s.open()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not room(l) or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var k:=TRACE if i==2 else KEY
	var side:=result(s,k)
	if side>=0:
		l.g.note(SIGNS[side] if i==2 else AFTER[side],6.)
		return
	if not live(s):return
	if k!=job(s) or (s.tracing and not l.done("chest")):
		l.g.note(hint(s),6.)
		return
	var n:=stage(s,k)
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	if not s.tracing:
		if n==0:advance(l,1+i);return
		if n%2==i:
			if n<=2:advance(l,n+2);return
			if a.ready:finish_job(l,n-3);return
	else:
		if not n:advance(l,1);return
		if n==1 and absf(d.x)>.27:advance(l,2+int(d.x>0.));return
		if n==3 and absf(d.x)>.27:
			a.amount=clampi(a.amount+(3 if d.x<0. else -2),0,8)
			tick_local(l,0.)
			l.g.note("В мернике %d из 8. Нужна половина."%a.amount,4.)
			return
		if n>=2 and a.ready:finish_job(l,n-2);return
	l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	const BLUE=Color("52caff")
	func moving(i:int,n:int)->Mesh:
		if i==0:
			box(-.5,0.,-.31,.31,.38,.28,IRON,METAL)
			box(-.5,0.,-.31,.34,.075,.31,BRASS,METAL)
		elif i==1:jewel(0.,.06,0.,.16,FIRE,LIGHT)
		elif n==2:
			rod(U*.84,U*.84+Z*.85,.05,BLUE,LIGHT)
			jewel(0.,.84,.85,.083,SNOW,LIGHT)
		else:band(0.,-.34,0.,.221,.062,BLUE,LIGHT)
		return finish()

	func build(i:int,n:int,side:int,toward:Vector2)->Mesh:
		if i==2:
			box(0.,.3,-.34,1.07,.56,.55,BEAM,WOOD)
			for d:float in S:box(d*.42,.31,-.34,.081,.59,.58,BRASS,METAL)
			if n==2 or side==0:
				var end:=Vector3(toward.x,.0,toward.y)
				rod(U*.68,U*.68+end*.87,.035,IVORY,CLOTH)
				rod(U*.68+end*.87,U*.68+end*1.11,.104,IVORY,CLOTH,6,.01)
				if side==0:rod(U*.84,U*.84+end*1.24,.07,BLUE,LIGHT)
			elif n==3 or side==1:
				band(0.,-.34,.59,.18,.83,IRON,METAL)
				for j in 9:band(0.,-.34,.67+j*.082,.2,.022,BRASS if j==4 else IVORY,METAL)
				if side==1:band(0.,-.34,.97,.215,.09,BLUE,LIGHT)
			else:jewel(0.,.7,-.34,.19,BLUE,LIGHT)
		else:
			var x:=.34 if i else .14
			band(x,-.41,.01,.31,.18,IRON,METAL)
			band(x,-.41,.19,.24,1.03 if not i else .74,BRASS if not i else BRONZE,METAL)
			for j in 3:band(x,-.41,.28+j*.22,.26,.06,BLUE if side>=0 else IRON,METAL)
			jewel(x,1.31 if not i else 1.,-.41,.16,BLUE if side>=0 else IVORY,LIGHT)
			if side==0 or (i and n==3):
				band(0.,0.,.01,.23,.04,ROSE,CLOTH)
				for j in 4:
					var a:Vector2=ARC[j]
					var b:Vector2=ARC[j+1]
					rod(Vector3(a.x,.06,a.y),Vector3(b.x,.06,b.y),.052,BLUE if side==0 else BRASS,METAL)
			if side==1 or (not i and n==4):
				box(-.5,.035,.32,.42,.06,.42,IRON,METAL)
				rod(X*.14+U*1.55-Z*.4,-X*.5+U*1.55-Z*.31,.043,BRASS,METAL)
				rod(-X*.5+U*1.55-Z*.31,-X*.5+U*.61-Z*.31,.02,IRON,METAL)
				if side==1:box(-.5,.61,-.31,.31,.38,.28,IRON,METAL)
		return finish()
