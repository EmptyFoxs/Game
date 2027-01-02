extends RefCounted

# The ruby was entrusted in 246. The house and the forge never share a result.
const ID:=253
const REGION:=34
const KEY:=1014
const ROOMS:=["house","forge"]
const SITES:=["vow253_cradle","vow253_lens"]
const PEOPLE:=["Мира","Часовщик"]
const AFTER:=[
	"Мира умолкла на слове «дом». Капля на нити застыла, но в ней ещё качается тень. До удара по стене осталась секунда.",
	"На стекле остался скол в форме звезды. В рубине часовщика осаждающий уже замахнулся, а на стене его тень только тянется к молоту."
]
const RIM:=[Vector2.LEFT,Vector2.UP,Vector2.RIGHT,Vector2.DOWN]
const FOCUS:=Vector2(-.41,.41)

static func valid(k:int,n:int)->bool:return k==KEY and n in range(5)
static func stage(s,k:int=KEY)->int:
	var n:int=s.witness.progress.get(k,0)
	return n if valid(k,n) and (not n or int(n>2)==s.promise(ID)) else 0
static func result(s,k:int=KEY)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func applies(s)->bool:return s.current()==ID and s.oath and not s.tracing and not s.scout and s.promise(ID)>=0
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s)<0
static func destination(s)->String:
	return "Кузница · Часовщик" if s.promise(ID) else "Дом · Второй куплет"

static func hint(s)->String:
	if not stage(s):return "Часовщик ждёт в кузнице у оправы с рубином." if s.promise(ID) else "Найди Миру в доме у колыбели с маятником."
	return [
		"Качни груз в такт Мире. Задержись слева на левом взмахе, затем справа на правом и затяни нить.",
		"Встань под маятником в центре. На последнем слове Миры «дом» останови груз.",
		"Поверни оправу по часовой стрелке. Пройди четыре паза от левого через верхний и закрепи снизу.",
		"Сведи два блика. От центра шагни наискосок влево вниз и удерживай до появления скола."
	][stage(s)-1]

static func route(l)->String:
	if not l.active or l.region!=REGION or not live(l.g.saga):return ""
	var side:int=l.g.saga.promise(ID)
	if l.kind=="city":return ROOMS[side]
	return SITES[side] if l.kind==ROOMS[side] else "exit"

# Leave room for the complete dial, even when the list from 251 is still in the house.
static func place(l)->Vector2:
	for i in 240:
		var p:Vector2=l.data.start+Vector2.from_angle(TAU*i/24.)*(2.25+floori(i/24.)*.6)
		if not l.valid(p,1.01) or l.nav.plan(l.data.start,p).is_empty():continue
		var clear:=true
		for tag in l.sites:
			if p.distance_to(l.sites[tag].pos)<1.91:
				clear=false
				break
		if clear:return p
	return l.g.saga.witness.spot(l)

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ROOMS or not l.sites.has("exit"):return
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
		var p:Vector2=place(l)
		if not p.is_finite():return
		var node:=MeshInstance3D.new()
		node.name=key
		node.position=Vector3(p.x,0.,p.y)
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		var actor=l.g.castbook.spawn(node,PEOPLE[side],Vector2(.85,-.68))
		var part=s.witness.Evac238.part(node,Art.new().tool(side))
		l.sites[key]={"key":key,"pos":p,"node":node,"actor":actor,"part":part,"state":-1}
	var a:Dictionary=l.sites[key]
	var n:=stage(s)
	var stamp:=5 if done else n
	if stamp==a.state:return
	a.state=stamp
	a.node.mesh=Art.new().build(side,n,done)
	a.title=("Скол" if side else "Капля") if done else PEOPLE[side]
	a.ready=false
	a.age=0.
	a.beat=-1
	a.held=0.
	a.step=0
	a.part.visible=not done or not side
	a.part.position=Vector3(0.,1.04 if side else 1.83,0.)
	a.part.rotation=Vector3.ZERO
	if not done:tick_local(l,.0)

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.kind not in ROOMS or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var key:=route(l)
	if not l.sites.has(key) or key not in SITES:return
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	var n:=stage(s)
	if n==1 or n==2:
		a.age=fmod(a.age+dt,4.8) if d.length()<1.25 else .0
		a.beat=int(a.age/1.2)
		a.part.rotation.z=-.64*sin(a.age*PI/1.2)
		if n==1:
			if d.length()>=1.25:a.step=0
			var edge:=Vector2.RIGHT*.56*(1. if a.step else -1.)
			var on_side:=d.distance_to(edge)<.3
			var timed:bool=a.part.rotation.z*edge.x>.21
			a.held=a.held+dt if on_side and timed else .0
			if a.held>=.24 and a.step<2:
				a.step+=1
				a.held=.0
			a.ready=a.step==2 and on_side
			a.title="Затянуть" if a.ready else "Жди взмаха" if on_side else "Вправо" if a.step else "Влево"
		else:
			a.ready=d.length()<.29 and a.beat==3
			a.title="В центр" if d.length()>=.29 else ["Ждёт","тебя","твой","Дом · стоп"][a.beat]
	elif n==3:
		if d.length()>1.2:a.step=0
		if a.step<4 and d.distance_to(RIM[a.step]*.56)<.29:a.step+=1
		a.part.rotation.y=lerp_angle(a.part.rotation.y,-PI*.5*a.step,minf(1.,dt*9.))
		a.ready=a.step==4 and d.distance_to(RIM.back()*.56)<.31
		a.title="Закрепить" if a.ready else ["Влево","Наверх","Вправо","Вниз","Вниз"][a.step]
	elif n==4:
		a.held=a.held+dt if d.distance_to(FOCUS)<.23 else .0
		var delta:Vector2=(d-FOCUS).limit_length(.64)
		a.part.position=Vector3(delta.x,1.08,delta.y)
		a.ready=a.held>=.85
		a.title="Снять скол" if a.ready else "Держи" if a.held else "Левее" if delta.x>.2 else "Правее" if delta.x<-.2 else "Вниз" if delta.y<0. else "Вверх"

static func use(l,key:String):
	if not l.active or l.region!=REGION or not l.near(key) or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if result(s)>=0:
		l.g.note(AFTER[result(s)],6.)
		return
	if not live(s) or key!=route(l):return
	var side:int=s.promise(ID)
	var n:=stage(s)
	if n and not l.sites[key].ready:
		l.g.note(hint(s),5.)
		return
	if n not in [2,4]:
		s.witness.progress[KEY]=n+1 if n else 1+2*side
		install(l)
		l.g.note(hint(s),6.)
	else:
		s.witness.progress.erase(KEY)
		s.witness.history[KEY]=[REGION,ROOMS[side],side]
		install(l)
		s.signal_event("room",REGION,ROOMS[side])
		l.g.note(AFTER[side],6.)
		l.g.trail.speech.say(l.g.trail,AFTER[side],PEOPLE[side])
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func tool(side:int)->Mesh:
		if side:
			band(0.,0.,0.,.29,.043,BRASS,METAL,16)
			jewel(0.,.04,0.,.115,ROSE,LIGHT)
			rod(-X*.28,-X*.55,.051,BRASS,METAL)
			jewel(-.55,.0,.0,.077,IVORY,LIGHT)
		else:
			rod(Vector3.ZERO,-U*.86,.022,BRASS,METAL)
			jewel(.0,-.88,.0,.16,ROSE,LIGHT)
		return finish()

	func build(side:int,n:int,done:bool)->Mesh:
		for d:float in S:
			for z:float in S:box(.42*d,.38,.25*z,.09,.76,.09,BEAM,WOOD)
		if side:
			box(.0,.73,.0,1.2,.14,1.2,OAK,WOOD)
			band(.0,.0,.84,.56,.081,IRON,METAL,16)
			for i in 12:
				var v:=polar(.0,.9,.0,.48,TAU*i/12.)
				jewel(v.x,v.y,v.z,.055 if i%3 else .085,BRASS,METAL)
			if n==4 or done:jewel(.0,.98,.0,.115,IVORY,LIGHT)
			if done:
				for i in 7:
					rod(U*.99,polar(.0,.98,.0,.36 if i%2 else .23,TAU*i/7.),.022,WATER_BLUE,LIGHT,5,.004)
		else:
			for d:float in S:
				rod(X*.58*d+U*.4,X*.58*d+U*1.86,.063,OAK,WOOD)
				box(.0,.57,.25*d,1.04,.26,.085,OAK,WOOD)
			box(.0,.51,.0,.97,.15,.41,IVORY,CLOTH)
			rod(-X*.68+U*1.84,X*.68+U*1.84,.074,BRONZE,METAL)
			if done:jewel(.0,.7,.0,.095,WATER_BLUE,LIGHT)
		return finish()
