extends RefCounted

const ID:=190
const REGION:=35
const KEY:=760
const TRACE:=761
const SITES:=["ribbon190_white","ribbon190_coal","ribbon190_blue","ribbon190_red","ribbon190_spindle","ribbon190_horns"]
const COLORS:=[Color("faf3cd"),Color("262231"),Color("339af8"),Color("fb4832")]
const LABELS:=["Белая","Угольная","Синяя","Красная"]
const AFTER:=[
	"Зена различила все четыре знака. Возницы по одному свернули к убежищу. Мира ждёт в конце строя.",
	"Ворот выбрал слабину. Все четыре сцепки пошли вместе, и крытая повозка Миры миновала арку."
]
const SIGNS:=[
	"На левом роге двойной узел Миры. Её синий вымпел возницы узнают сами.",
	"Натянутый конец ведёт внутрь ворот. Лилим придержит трос на последней четверти оборота."
]
# 0..3 are complete couplings, 4..8 count quarter-turns of the windlass.
const TURN:=[Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP,Vector2.RIGHT]
const RADIUS:=1.48

static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=8) or (k==TRACE and n<=3))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:
	return applies(s) and s.active and not s.receipt and not s.ready() and result(s,TRACE if s.tracing else KEY)<0

static func hint(s)->String:
	if s.tracing:
		return ["Осмотри рога Лилим и сравни узел с лентой Миры. Или потяни за красный конец у задней повозки.",
			"Один узел снаружи, два внутри. Найди двойной на ленте Миры перед красной повозкой.",
			"Верни Лилим ленту с двойным узлом. Закрепи её на левом роге.",
			"У рогов Лилим отойди на золотой обруч. Удержи натяжение до блеска и завяжи конец."][stage(s,TRACE)]
	return ["Сцепи повозки по подсказкам Миры. Первая белая. Или поведи весь обоз за рукоять ворота.",
		"К белой сцепке подойдёт только лента цвета угля. Остальные пока не трогай.",
		"Красная замыкает строй. Перед ней пустишь повозку с лентой Миры.",
		"Сцепи последнюю повозку с красным вымпелом.",
		"Встань у золотой рукояти. Веди её вокруг ворота по часовой стрелке. Можно вернуться к белой повозке.",
		"Обойди ворот до следующей золотой метки по часовой стрелке.",
		"Полпути. Дойди до третьей метки, не срезая через ось.",
		"Последняя четверть. Вернись к первой метке вдоль обода.",
		"Оборот закончен. Отпусти ворот, чтобы выпустить обоз."][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION or not l.active:return ""
	if l.kind!="city":return "exit"
	if s.tracing:return SITES[[5,2,5,5][stage(s,TRACE)]]
	return SITES[mini(stage(s),4)]

static func place(l,i:int)->Vector2:
	var anchor:Vector2=[Vector2(-8.,4.),Vector2(-7.,-5.),Vector2(7.,-5.),Vector2(8.,4.),Vector2(1.,6.),Vector2(1.,-7.)][i]
	var best:=Vector2.INF
	var score:=INF
	for r:float in [3.,6.,9.,12.,15.,18.,21.,24.]:
		for j in 32:
			var p:Vector2=l.data.start+Vector2.from_angle(TAU*j/32.)*r
			if p.distance_squared_to(anchor)>=score or not l.valid(p,2.28 if i>=4 else .85):continue
			var clear:=true
			for key in l.sites:
				if key.begins_with("citizen") or key.begins_with("guard") or key.begins_with("neighbor_") or key=="merchant1":continue
				if p.distance_to(l.sites[key].pos)<(3.18 if i>=4 or key in [SITES[4],SITES[5]] else 2.4):
					clear=false
					break
			if clear and not l.nav.plan(l.data.start,p).is_empty():
				best=p
				score=p.distance_squared_to(anchor)
	return best

static func install(l):
	if not l.active or l.region!=REGION or l.kind!="city" or not l.sites.has("exit"):return
	var s=l.g.saga
	var side:=result(s,KEY)
	var clue:=result(s,TRACE)
	var n:=stage(s)
	var t:=stage(s,TRACE)
	for i in [4,5,0,1,2,3]:
		var key:String=SITES[i]
		if not (s.current()==ID and s.active) and (clue if i==5 else side)<0:
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:=place(l,i)
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.material_override=l.streets._material._material
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":[]}
			if i>=4:
				var tip:=MeshInstance3D.new()
				tip.mesh=Art.new().tip(i)
				tip.material_override=node.material_override
				tip.cast_shadow=node.cast_shadow
				node.add_child(tip)
				l.sites[key].tip=tip
		var item:Dictionary=l.sites[key]
		var state:=[n,t,side,clue,s.tracing and s.current()==ID]
		if item.state==state:continue
		item.state=state
		item.lit=false
		item.age=0.
		item.node.mesh=Art.new().build(i,n,t,side,clue)
		if i<4:
			item.title=LABELS[i]+(" · в строю" if side>=0 or (i<n and n<4) else " лента")
			if state[4] and i==3:item.title="Тянуть конец"
			if state[4] and i==2 and t==1:item.title="Сверить узлы"
		elif i==4:
			item.title="Ворот" if side>=0 else ("Отпустить" if n==8 else ("К рукояти" if n>=4 else "Взять ворот"))
			item.tip.visible=n>=4 and side<0
			item.tip.rotation.y=-(n-4)*PI*.5
		else:
			item.title="Рога Лилим" if clue>=0 else ["Сравнить узлы","Рога Лилим","Завязать узел","Натянуть"][t]
			item.tip.visible=t==3
			item.tip.position.y=.68

static func change(l,n:int,text:=""):
	var s=l.g.saga
	s.witness.progress[TRACE if s.tracing else KEY]=n
	install(l)
	l.g.note(hint(s) if text.is_empty() else text,6.)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=TRACE if s.tracing else KEY
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,"city",side]
	if s.tracing:s.signal_event("meet",REGION,s.speaker())
	else:s.signal_event("city",REGION,"")
	install(l)
	var text:String=SIGNS[side] if k==TRACE else AFTER[side]
	l.g.note(text,6.)
	l.g.trail.speech.say(l.g.trail,text,"Лилим")
	l.g.save_game()
	if s.ready():s.open()

static func tick(l,dt:float):
	if not l.active or l.kind!="city" or l.region!=REGION or l.g.page!="" or l.g.hp<=0.:return
	var s=l.g.saga
	if not live(s):return
	if s.tracing:
		if stage(s,TRACE)!=3 or not l.sites.has(SITES[5]):return
		var horns:Dictionary=l.sites[SITES[5]]
		var radius:float=l._pos().distance_to(horns.pos)
		horns.age=minf(horns.age+dt,.75) if absf(radius-RADIUS)<.39 else 0.
		horns.tip.position.y=.65+horns.age*1.55
		horns.lit=horns.age>=.75
		horns.title="Закрепить" if horns.lit else "Натянуть"
		return
	var n:=stage(s)
	if n<4 or n>=8 or not l.sites.has(SITES[4]):return
	var crank:Dictionary=l.sites[SITES[4]]
	var step:Vector2=l._pos()-crank.pos
	# Grip at the last saved notch. No turns by waiting or cutting across the axle.
	if absf(step.length()-RADIUS)>.58:
		crank.lit=false
		crank.tip.rotation.y=-(n-4)*PI*.5
		return
	var angle:float=TURN[n-4].angle_to(step)
	if absf(angle)<.35:crank.lit=true
	if not crank.lit:return
	if angle<-.44 or angle>1.94:
		crank.lit=false
		return
	crank.tip.rotation.y=-(n-4)*PI*.5-maxf(angle,0.)
	if angle>=1.29:
		l.g.sound.play("heavy")
		change(l,8 if n==6 and result(s,TRACE)==1 else n+1)

static func use(l,key:String):
	if not l.active or l.region!=REGION or l.kind!="city" or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var i:=SITES.find(key)
	if i<0:return
	var s=l.g.saga
	if live(s) and s.tracing:
		var t:=stage(s,TRACE)
		if i==3:change(l,3)
		elif i==5 and t==2:finish_job(l,0)
		elif i==5 and t==3 and l.sites[key].lit:finish_job(l,1)
		elif i==5 and t!=3:change(l,1)
		elif i==2 and t==1:change(l,2)
		else:l.g.note(hint(s),5.)
	elif live(s) and i<5:
		var n:=stage(s)
		if i==4 and n==8:finish_job(l,1)
		elif i==4 and n<4:change(l,4)
		elif i==0 and n>=4:change(l,1)
		elif i==n and i==3:finish_job(l,0)
		elif i==n:change(l,3 if i==1 and result(s,TRACE)==0 else n+1)
		else:l.g.note(hint(s),5.)
	elif i==5 and result(s,TRACE)>=0:l.g.note(SIGNS[result(s,TRACE)],5.)
	elif i<5 and result(s,KEY)>=0:l.g.note(AFTER[result(s,KEY)],5.)

class Art extends "res://craft24/geometry.gd":
	func tip(i:int)->Mesh:
		if i==4:rod(U*.93,X*RADIUS+U*.93,.067,OAK,WOOD,7)
		jewel(RADIUS if i==4 else 0.,.95 if i==4 else 0.,0.,.18,FIRE,LIGHT)
		return finish()

	func rim190():
		for j in 20:
			var a:=TAU*j/20.
			var b:=a+TAU/20.
			rod(Vector3(cos(a)*RADIUS,.05,sin(a)*RADIUS),Vector3(cos(b)*RADIUS,.05,sin(b)*RADIUS),.042,BRASS,METAL,5)

	func build(i:int,n:int,t:int,side:int,clue:int)->Mesh:
		if i<4:
			var hooked:bool=side>=0 or (n<4 and n>i)
			for d:float in S:
				rod(Vector3(.07,.4,d*.47),Vector3(.07,.4,d*.57),.39,BEAM,WOOD,10)
				jewel(.07,.4,d*.58,.1,BRASS)
			box(0.,.66,0.,1.35,.27,.92,OAK,WOOD)
			box(-.15,.92,0.,.76,.31,.75,IVORY,CLOTH)
			box(.3,1.08,0.,.09,1.87,.09,BEAM,WOOD)
			flag(.3,1.96,0.,.94,.52,COLORS[i])
			if hooked:rod(X*.6+U*.49,X*1.1+U*.49,.087,BRASS,METAL,7)
			if i==2 or (i==3 and t==3):
				for k in (2 if i==2 else 1):jewel(.3,1.21+.17*k,.07,.09,FIRE)
		elif i==4:
			band(0.,0.,0.,.46,.37,IRON,METAL,10)
			band(0.,0.,.36,.23,.68,OAK,WOOD,9)
			for j in 4:band(0.,0.,.43+.12*j,.28,.076,COLORS[j],CLOTH,9)
			if n>=4 or side==1:
				rim190()
				for p:Vector2 in TURN.slice(0,4):jewel(p.x*RADIUS,.09,p.y*RADIUS,.11,IVORY if side==1 else BRASS)
		else:
			band(0.,0.,0.,.51,.91,IRON,METAL,8)
			for d:float in S:
				rod(U*.78,U*1.25+X*.49*d,.13,IVORY,METAL,8)
				rod(U*1.25+X*.49*d,U*1.72+X*.62*d,.083,IVORY,METAL,7)
				flag(.56*d,1.45,0.,.52,.51,COLORS[2 if d<0. else 3])
				if t in [1,2] or clue>=0:
					for j in (2 if d<0. else 1):jewel(.58*d,1.32-.21*j,.1,.103,BRASS)
			if t==3 or clue==1:rim190()
		return finish()
