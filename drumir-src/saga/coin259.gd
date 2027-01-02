extends RefCounted

const ID:=259
const REGION:=0
const KEY:=1036
const TRACE:=1037
const SITES:=["coin259_gate","coin259_slot"]
const AFTER:=[
	"На колесе остались три насечки. Дурин с Лаитом, ты с Элкилом и наконец Авось вышли у окна Миры. Там лежит конверт со вторым жетоном.",
	"Медяк Бранки держит защёлку. Все пятеро вышли гуськом. Авось поднял у окна Миры конверт. На нём знак второго жетона."
]
const SIGNS:=[
	"Воск застыл на шнуре. Оттиск глубже на толщину второй монеты. Дурин теперь знает, как сделать запасной ключ.",
	"Магнит вытянул из прорези обломок с насечкой. Под решёткой виден ещё один паз. Здесь ждали второго путника."
]
static func valid(k:int,n:int)->bool:return k in [KEY,TRACE] and n in range(6)
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0
static func room(l)->int:
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return -1
	if l.kind=="dungeon" and not l.level and not l.annex and not l.vault and l.sites.has("secret"):return job(l.g.saga)
	return -1

static func hint(s)->String:
	if s.tracing:
		var l=s.g.locals
		if room(l)<0 or not l.done("secret"):return "Подними решётку на первом ярусе под Ясным городом и осмотри запасной паз."
		return [
			"У решётки проверь вторую прорезь.",
			"Возьми воск слева для слепка или магнит справа, чтобы извлечь осколок из щели.",
			"Грей воск над жаровней снизу. Сними, пока золотая капля не стекла. Если упала, дождись следующей.",
			"Подведи магнит к обломку слева и тяни его вдоль паза вправо. Не отрывай магнит от щели.",
			"От центра вдави воск вверх в паз и жди, пока он побелеет. Сними слепок.",
			"Держи магнит внизу, пока осколок не отлипнет. Вернись в центр и осмотри находку."
		][stage(s,TRACE)]
	return [
		"На первом ярусе под Ясным городом вставь медяк Бранки в дверцу перехода.",
		"Слева настрой колесо на пять путников. Справа можно подпереть защёлку медяком и пройти гуськом.",
		"Вращай колесо по часовой стрелке. Начни сверху. За каждый полный оборот проходят двое. Настрой на всю пятёрку.",
		"Прокати медяк из левого желоба через центр в верхнее гнездо под защёлкой.",
		"Встань в центре. На каждом подъёме дверцы пропусти пару, а в конце Авось. Жди, пока дверца откроется полностью.",
		"Тяни ручку справа и держи, пока все пятеро не пройдут. Закрепи защёлку."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if room(l)<0:return "dungeon" if l.kind=="city" else "exit"
	if s.tracing and not l.done("secret"):return "secret"
	return SITES[int(s.tracing)]

# Reserve the same two positions even when only one lead is pinned.
static func place(l,k:int)->Vector2:
	var places:Array=[]
	for anchors in [["down","exit","draft","secret","chest2","chest"],["secret","chest2","chest","down","draft","exit"]]:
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
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1,"tokens":[]}
		var a:Dictionary=l.sites[key]
		var n:=stage(s,k)
		var stamp:=n+10*(1+side)
		if a.state==stamp:continue
		a.state=stamp
		a.age=0.
		a.turns=0
		a.ready=false
		a.step=0
		a.node.mesh=Art.new().build(k==TRACE,n,side)
		for child in a.node.get_children():child.queue_free()
		a.tokens.clear()
		a.erase("tool")
		if side>=0:
			a.title=(["Слепок","Насечка"] if k==TRACE else ["Колесо","Медяк"])[side]
			continue
		a.title="Паз" if k==TRACE else "Дверца"
		var evac=s.witness.Evac238
		a.tool=evac.part(a.node,Art.new().tool(k==TRACE))
		a.tool.position=Vector3(.0,.48,.0)
		if k==KEY and n>=4:
			var mesh:=Art.new().token()
			for i in 5:
				var token=evac.part(a.node,mesh)
				token.position=Vector3(.22*(i-2),.22,.52)
				a.tokens.append(token)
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
		a.title=(["Воск","К краю","Магнит"] if s.tracing else ["Колесо","К краю","Упереть"])[1+edge]
	elif n>=2:
		if s.tracing:survey(a,n,d,dt)
		else:gate(a,n,d,dt)

static func survey(a:Dictionary,n:int,d:Vector2,dt:float):
	match n:
		2:
			var heat:=d.distance_to(Vector2.DOWN*.56)<.27
			a.age=fmod(a.age+dt,2.) if heat else .0
			a.tool.position=Vector3(.0,1.34-.46*a.age,.56)
			a.ready=a.age>.88 and a.age<1.55
			a.title="Снять" if a.ready else "Грей" if heat else "Вниз"
		3:
			var x:float=a.tool.position.x if a.step else -.56
			if d.distance_to(Vector2(x,.0))<.42:
				x=move_toward(x,clampf(d.x,-.56,.56),dt*2.6)
				a.step=1
			else:
				x=-.56
				a.step=0
			a.tool.position.x=x
			a.ready=x>.36
			a.title="Извлечь" if a.ready else "Вправо" if a.step else "Влево"
		4:
			if d.length()<.26:a.step=1
			var cold:bool=d.distance_to(Vector2.UP*.56)<.27 and a.step==1
			a.age=minf(1.,a.age+dt) if cold else .0
			a.tool.position.z=-.56*a.age
			a.tool.scale=Vector3(1.+a.age,1.-.73*a.age,1.)
			a.ready=a.age>=1.
			a.title="Слепок" if a.ready else "Остуди" if cold else "Вверх" if a.step else "В центр"
		5:
			if d.distance_to(Vector2.DOWN*.56)<.27:a.age=minf(1.,a.age+dt)
			a.tool.position.y=.48-.29*a.age
			a.ready=a.age>=1. and d.length()<.26
			a.title="Осмотреть" if a.ready else "В центр" if a.age>=1. else "Вниз"

static func gate(a:Dictionary,n:int,d:Vector2,dt:float):
	if n==2:
		var way:=[Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]
		if d.distance_to(way[a.step%4]*.56)<.27:
			a.step+=1
			if a.step==5:
				a.step=1
				a.turns=(a.turns+1)%5
		a.tool.rotation.y=-PI*.5*a.step
		a.ready=a.turns==3 and a.step==1 and d.distance_to(Vector2.UP*.56)<.28
		a.title="Взвести" if a.ready else "%d · %s"%[a.turns,["Вверх","Вправо","Вниз","Влево"][a.step%4]]
	elif n==3:
		var groove:=[Vector2.LEFT*.56,Vector2.ZERO,Vector2.UP*.56]
		if a.step<3 and d.distance_to(groove[a.step])<.26:
			a.tool.position=Vector3(d.x,.48,d.y)
			a.step+=1
		a.ready=a.step==3 and d.distance_to(groove[2])<.29
		a.title="Подпереть" if a.ready else ["Влево","В центр","Вверх","Вверх"][a.step]
	elif n>=4:
		if n==4:
			a.age+=dt
			var lift:=sin(a.age*2.8)
			a.tool.position.y=1.+lift*.6
			if lift<.0:a.turns=0
			a.ready=lift>.61 and not a.turns and d.length()<.27
			a.title=("Пара" if a.step<4 else "Авось") if a.ready else "Жди" if d.length()<.27 else "В центр"
		else:
			var pull:=d.distance_to(Vector2.RIGHT*.56)<.28
			a.age=clampf(a.age+dt*(1. if pull else -2.),.0,2.2)
			a.tool.position.y=.4+minf(a.age,1.2)
			a.step=clampi(int((a.age-.6)*3.3),0,5)
			a.ready=pull and a.step==5
			a.title="Закрепить" if a.ready else "%d/5"%a.step if pull else "Вправо"
		for i in 5:a.tokens[i].position.z=-.62 if i<a.step else .52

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
	if (k==TRACE and not l.done("secret")) or (n==1 and (absf(d.x)<=.31 or d.length()>=1.)) or (n>=2 and not a.ready):
		l.g.note(hint(s),6.)
		return
	if n<=3:
		s.witness.progress[k]=1 if not n else 2+int(d.x>0.) if n==1 else n+2
		install(l)
		l.g.note(hint(s),6.)
		l.g.save_game()
		return
	if k==KEY and n==4 and a.step<4:
		a.step+=2
		a.turns=1
		a.ready=false
		l.g.note("Дурин и Лаит прошли." if a.step==2 else "Вы с Элкилом прошли. Остался Авось.")
		return
	side=n%2
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	s.signal_event("secret" if k==TRACE else "dungeon",REGION,"" if k==TRACE else "0")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Дурин")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func tool(trace:bool)->Mesh:
		band(.0,.0,.0,.19 if trace else .29,.079,BRASS,METAL,12)
		box(.0,.084,-.11,.05,.04,.19,ROSE,CLOTH)
		return finish()

	func token()->Mesh:
		band(.0,.0,.0,.079,.13,WATER_BLUE,GLASS)
		jewel(.0,.19,.0,.076,IVORY,LIGHT)
		return finish()

	func build(trace:bool,n:int,side:int)->Mesh:
		box(.0,.075,.0,1.63,.15,1.51,STONE_GREY,STONE)
		if trace:
			box(.0,.26,.0,1.45,.20,.34,BRONZE,METAL)
			box(.0,.37,.0,1.34,.03,.12,SOOT,STONE)
			if n==2:band(.0,.56,.15,.21,.11,FIRE,LIGHT)
			if side==0 or n==4:box(.0,.19,-.56,.65,.09,.23,IVORY,CLOTH)
			if side==1:rod(X*.48+U*.39,X*.64+U*.39,.085,IRON,METAL)
		else:
			for d:float in S:box(.77*d,.93,.0,.17,1.85,.31,BEAM,WOOD)
			box(.0,1.89,.0,1.75,.17,.34,BRASS,METAL)
			if side==0 or n==2:
				for i in 4:
					var p:=Vector2.from_angle(i*PI*.5)*.56
					band(p.x,p.y,.15,.118,.059,BRONZE,METAL)
				if side==0:
					for i in 3:box(.21*(i-1),1.89,.18,.08,.14,.028,IVORY,LIGHT)
			if side==1 or n==5:rod(X*.66+U*1.47,X*.66+U*1.73,.14,BRASS,METAL)
			if side>=0:
				for i in 5:jewel(.23*(i-2),.25,-.59,.079,WATER_BLUE,LIGHT)
		return finish()
