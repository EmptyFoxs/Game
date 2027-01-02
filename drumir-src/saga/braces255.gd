extends RefCounted

const ID:=255
const REGION:=34
const KEY:=1020
const TRACE:=1021
const SITES:=["braces255_arch","braces255_plumb"]
const CROSS:=[Vector2(-.42,-.42),Vector2(.42,.42),Vector2(.42,-.42),Vector2(-.42,.42)]
const RAIL:=[Vector2.LEFT*.56,Vector2.DOWN*.56,Vector2.RIGHT*.56]
const SLOPE:=[Vector2(-.42,-.42),Vector2.ZERO,Vector2(.42,.42)]
const AFTER:=[
	"Две стойки приняли вес свода. У подножия пролёта остался каменный порог. Теперь через него переносят раненых.",
	"Стена держится на двух скрещённых цепях. Камень лёг в гнездо над бойницей. Дозор снова видит ворота."
]
const SIGNS:=[
	"Красный канат огибает лестницу. Когда груз качнулся, рабочие уже ждали за оградой.",
	"На доске остался косой след мела. Строители перенесли опору на ширину ладони, и отвес прошёл мимо ступени."
]
static func valid(k:int,n:int)->bool:return k in [KEY,TRACE] and n in range(6)
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0
static func room(l)->int:
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return -1
	if l.kind=="dungeon" and not l.level and not l.annex and not l.vault and l.sites.has("chest"):return job(l.g.saga)
	return -1

static func hint(s)->String:
	if s.tracing:
		var l=s.g.locals
		if room(l)<0 or not l.done("chest"):return "На первом ярусе Цитадели достань отвес из сундука строителя."
		return [
			"У лестницы осмотри застывший отвес.",
			"Слева возьми канат для ограды. Справа возьми мел для промера.",
			"Обнеси лестницу канатом. От левого колышка проведи его через нижний к правому.",
			"Стой справа со шкалой. Отметь край взмаха, когда груз поравняется с красной риской.",
			"Передвинь ограду вверх от ступеней. Задержись у верхнего узла, чтобы затянуть канат.",
			"Отметь уклон мелом. Проведи черту из верхнего левого угла через центр в правый нижний."
		][stage(s,TRACE)]
	return [
		"Под Цитаделью на первом ярусе найди пролом под зависшим камнем.",
		"Слева подопри свод над проходом. Справа стяни цепями стену над бойницей.",
		"По очереди задержись у обеих стоек слева и справа. Заклини их, когда обе встанут.",
		"Заведи цепи крестом. Из левого верхнего угла иди в правый нижний, затем вверх и к левому нижнему.",
		"Держи рукоять снизу, пока блок не опустится к порогу. Отцепи стропы.",
		"Сверху потяни за цепь. Когда блок опустится в гнездо над бойницей, защёлкни стопор."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if room(l)<0:return "dungeon" if l.kind=="city" else "exit"
	if s.tracing and not l.done("chest"):return "chest"
	return SITES[int(s.tracing)]

# Reserve the same two positions even when only one lead is pinned.
static func place(l,k:int)->Vector2:
	var places:Array=[]
	for anchors in [["down","exit","draft","secret","chest2","chest"],["chest","chest2","secret","down","draft","exit"]]:
		var previous:=places.size()
		for anchor in anchors:
			if not l.sites.has(anchor):continue
			var picks:Array=l.g.saga.witness.Lock148.around(l,[l.sites[anchor].pos],SITES,places)
			if picks.is_empty():continue
			places.append(picks[0])
			break
		if places.size()==previous:return Vector2.INF
		if k==KEY:return places[0]
	return places[1]

static func install(l):
	if room(l)<0:return
	var s=l.g.saga
	for k in [KEY,TRACE]:
		var key:String=SITES[int(k==TRACE)]
		var side:=result(s,k)
		if side<0 and (not live(s) or k!=job(s)):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:=place(l,k)
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1,"poles":[]}
		var a:Dictionary=l.sites[key]
		var n:=stage(s,k)
		var stamp:=n+10*(1+side)
		if a.state==stamp:continue
		a.state=stamp
		a.age=0.
		a.ready=false
		a.step=0
		a.node.mesh=Art.new().build(k==TRACE,n,side)
		for child in a.node.get_children():child.queue_free()
		a.poles.clear()
		a.erase("tool")
		if side>=0:
			a.title=(["Ограда","Уклон"] if k==TRACE else ["Порог","Бойница"])[side]
			continue
		a.title="Отвес" if k==TRACE else "Пролом"
		var evac=s.witness.Evac238
		a.tool=evac.part(a.node,Art.new().tool(k==TRACE))
		a.tool.position=Vector3(.0,1.82,-.26)
		if k==TRACE:a.tool.rotation.z=.69
		elif n==2:
			var mesh:=Art.new().pole()
			for i in 2:
				var pole=evac.part(a.node,mesh)
				pole.position.x=.56*(2*i-1)
				a.poles.append(pole)
		tick_local(l,.0)

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.kind!="dungeon" or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var key:String=SITES[int(s.tracing)]
	if not l.sites.has(key):return
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	var n:=stage(s,job(s))
	if n==1:
		var edge:=int(signf(d.x)) if absf(d.x)>.31 and d.length()<1. else 0
		a.title=(["Канат","К краю","Мел"] if s.tracing else ["Стойки","К краю","Цепи"])[1+edge]
	elif n>=2:
		if s.tracing:survey(a,n,d,dt)
		else:lower(a,n,d,dt)

static func thread(a:Dictionary,d:Vector2,points:Array,words:Array):
	if d.length()>1.15:a.step=0
	if a.step<points.size() and d.distance_to(points[a.step])<.27:a.step+=1
	a.ready=a.step==points.size() and d.distance_to(points.back())<.29
	a.title=words[a.step] if a.step<words.size()-1 or a.ready else words[-2]

static func survey(a:Dictionary,n:int,d:Vector2,dt:float):
	match n:
		2:thread(a,d,RAIL,["Влево","Вниз","Вправо","Завязать"])
		3:
			a.age+=dt
			a.tool.rotation.z=.73*sin(a.age*2.25)
			var gauge:=d.distance_to(Vector2.RIGHT*.56)<.29
			a.ready=gauge and a.tool.rotation.z>.59
			a.title="Отметить" if a.ready else "Жди груза" if gauge else "Вправо"
		4:
			var over:=d.distance_to(Vector2.UP*.56)<.29
			a.age=clampf(a.age+dt*(1. if over else -2.),.0,1.)
			a.tool.rotation.z=.69*(1.-a.age)
			a.ready=over and a.age>=.98
			a.title="Затянуть" if a.ready else "Держи" if over else "Вверх"
		5:
			thread(a,d,SLOPE,["Влево вверх","В центр","Вниз вправо","Сверить"])
			a.tool.rotation.z=clampf(d.x*1.4,-.66,.66)

static func lower(a:Dictionary,n:int,d:Vector2,dt:float):
	match n:
		2:
			for i in 2:
				var pole=a.poles[i]
				var over:=d.distance_to(Vector2.RIGHT*.56*(2*i-1))<.29
				if over and not (a.step&(1<<i)):
					a.age+=dt
					if a.age>=.43:
						a.step|=1<<i
						a.age=.0
				pole.rotation.z=(1.-(1. if a.step&(1<<i) else minf(1.,a.age/.43) if over else .0))*(1-2*i)*.95
			if d.length()<.24:a.age=.0
			a.ready=a.step==3 and d.length()<1.
			a.title=["Подними","Вправо","Влево","Заклинить"][a.step]
		3:
			thread(a,d,CROSS,["Влево вверх","Вниз вправо","Вверх","Вниз влево","Стянуть"])
			a.tool.rotation.z=sin(PI*.5*a.step)*.17
		4,5:
			var over:=d.distance_to((Vector2.DOWN if n==4 else Vector2.UP)*.56)<.29
			a.age=clampf(a.age+dt*(1. if over else -1.5),.0,1.23)
			a.tool.position.y=lerpf(1.82,.24 if n==4 else 1.16,a.age/1.23)
			a.ready=over and a.age>=1.22
			a.title=("Отцепить" if n==4 else "Стопор") if a.ready else "Спуск %d%%"%int(a.age*81.) if over else "Вниз" if n==4 else "Вверх"

static func use(l,key:String):
	if room(l)<0 or key not in SITES or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var k:=KEY if key==SITES[0] else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	if (k==TRACE and not l.done("chest")) or (n==1 and (absf(d.x)<=.31 or d.length()>=1.)) or (n>=2 and not a.ready):
		l.g.note(hint(s),6.)
		return
	if n<=3:
		s.witness.progress[k]=1 if not n else 2+int(d.x>0.) if n==1 else n+2
		install(l)
		l.g.note(hint(s),6.)
		l.g.save_game()
		return
	side=n%2
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	s.signal_event("chest" if k==TRACE else "dungeon",REGION,"" if k==TRACE else "0")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Хронос")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func tool(trace:bool)->Mesh:
		if trace:
			rod(Vector3.ZERO,-U*1.03,.021,BRASS,METAL)
			jewel(.0,-1.11,.0,.142,BRONZE,METAL)
			rod(-U*1.1,-U*1.36,.104,IRON,METAL,6,.009)
		else:
			box(.0,.0,.0,1.08,.4,.43,IVORY,STONE)
			for d:float in S:box(d*.35,.0,.0,.089,.42,.44,BRASS,METAL)
		return finish()

	func pole()->Mesh:
		rod(Vector3.ZERO,U*1.54,.086,OAK,WOOD)
		rod(U*1.43,U*1.57,.11,BRONZE,METAL)
		return finish()

	func build(trace:bool,n:int,side:int)->Mesh:
		if trace:
			for i in 4:box(.0,.081+i*.16,.37-i*.26,1.01,.16,.29,BEAM,WOOD)
			for d:float in S:rod(X*.7*d-Z*.26,X*.7*d-Z*.26+U*1.83,.041,BRASS,METAL)
			rod(-X*.71-Z*.26+U*1.82,X*.71-Z*.26+U*1.82,.046,BRONZE,METAL)
			if side==0 or n in [2,4]:
				for p:Vector2 in RAIL:rod(Vector3(p.x,.0,p.y),Vector3(p.x,.84,p.y),.052,OAK,WOOD)
				if side==0 or n==4:
					for d:float in S:rod(X*d*.56+U*.74,Z*.56+U*.74,.047,ROSE,CLOTH)
			elif side==1 or n in [3,5]:
				for i in 7:box(.7,.81+i*.09,-.24,.091,.024,.13,ROSE if i==1 else IVORY,METAL)
				if side==1:rod(-X*.42+U*.72-Z*.42,X*.42+U*.18+Z*.42,.044,IVORY,LIGHT)
			if side>=0:
				rod(-Z*.26+U*1.82,-Z*.26+U*.84,.019,BRASS,METAL)
				jewel(.0,.78,-.26,.12,BRONZE,METAL)
		else:
			for d:float in S:
				for j in 5:box(d*.78,.18+j*.36,-.37,.32,.34,.42,BEAM,STONE)
				if side==0 or n==4:rod(X*d*.56,X*d*.56+U*1.55,.086,OAK,WOOD)
				if side==1 or n==5:rod(X*.74*d+U*1.69-Z*.51,-X*.74*d+U*.13-Z*.51,.06,IRON,METAL)
			if side>=0:box(.0,.24 if not side else 1.16,-.26,1.08,.4,.43,IVORY,STONE)
			if n==3:
				for p:Vector2 in CROSS:band(p.x,p.y,.0,.091,.16,BRONZE,METAL)
			if n in [4,5]:band(.0,.56 if n==4 else -.56,.0,.19,.16,BRASS,METAL)
		return finish()
