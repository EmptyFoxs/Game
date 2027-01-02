extends RefCounted

const ID:=251
const REGION:=34
const KEY:=1004
const TRACE:=1005
const SITES:=["collection251_till","collection251_roll"]
const AFTER:=[
	"Три купеческие печати на кружке. Служительница выкупила каменную опору. На жетоне от литейщика выбит номер взорвавшегося накопителя.",
	"Опора из старых стропил держит навес. Служительница раздала десять сов погорельцам. На обгорелой балке уцелел номер накопителя."
]
const SIGNS:=[
	"В доме служительницы сушится оттиск списка. Возле каждого имени теперь стоит номер комнаты в приюте.",
	"На оплавленной монете проступило клеймо кассира. Он видел, как второй накопитель с тем же номером спустили в кладовую."
]
const PANS:=[Vector2.LEFT*.57,Vector2.DOWN*.57,Vector2.RIGHT*.57]
const RUB:=[Vector2.UP*.57,Vector2.DOWN*.57,Vector2.UP*.57]
static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=11) or (k==TRACE and n<=3))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func room(l)->int:
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return -1
	if l.kind=="house":return TRACE
	if l.kind=="market":return KEY
	return -1

static func hint(s)->String:
	if s.tracing:return [
		"В доме служительницы осмотри ведомость и оплавленную монету.",
		"Слева возьми уголь для списка погорельцев. Справа поищи клеймо свидетеля на монете.",
		"Натри бумагу углём. Пройди сверху вниз и обратно, затем сними лист в центре.",
		"Слева остуди монету в воде. Справа поверни клеймо к свету, когда блик дойдёт до середины."
	][stage(s,TRACE)]
	var n:=stage(s)
	match n:
		0:return "На рынке найди Элкила у кружки Стоединого."
		1:return "Слева собери деньги на каменную опору. Справа возьмись поднять уцелевшие стропила."
		9:return "Сорок сов в кружке. В центре запечатай сбор на каменную опору."
		10:return "Встань у ворота снизу. Когда балка поднимется, защёлкни храповик."
		11:return "Заведи подкос слева под балку и заколоти клин справа."
	return "В кружке %d из 40 сов. Возьми по десятке с трёх весов в любом порядке. Чаши слева, справа и внизу."%amount(n)

# Bits represent individual merchants, never the player's wallet.
static func amount(n:int)->int:
	var mask:=n-2
	return 10*(1+(mask&1)+((mask>>1)&1)+((mask>>2)&1))

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if l.kind=="city":return "house" if s.tracing else "market"
	return SITES[int(s.tracing)] if room(l)==job(s) else "exit"

static func place(l)->Vector2:
	for i in 240:
		var pos:Vector2=l.data.start+Vector2.from_angle(TAU*i/24.)*(2.25+floori(i/24.)*.6)
		if not l.valid(pos,1.01) or l.nav.plan(l.data.start,pos).is_empty():continue
		var free_spot:=true
		for tag in l.sites:
			if tag not in SITES and pos.distance_to(l.sites[tag].pos)<1.91:free_spot=false
		if free_spot:return pos
	return l.g.saga.witness.spot(l)

static func install(l):
	var k:=room(l)
	if k<0:return
	var s=l.g.saga
	var key:String=SITES[int(k==TRACE)]
	var side:=result(s,k)
	if side<0 and (not live(s) or k!=job(s)):
		if l.sites.has(key):
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	if not l.sites.has(key):
		var p:=place(l)
		if not p.is_finite():return
		var node:=MeshInstance3D.new()
		node.name=key
		node.position=Vector3(p.x,0.,p.y)
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
		if k==KEY:l.sites[key].person=l.g.castbook.spawn(node,"Элкил",Vector2(-.64,-.87))
	var a:Dictionary=l.sites[key]
	var n:=stage(s,k)
	var stamp:=n+16*(1+side)
	if a.state==stamp:return
	a.state=stamp
	a.age=.0
	a.stroke=0
	a.ready=false
	a.node.mesh=Art.new().build(k==TRACE,n,side)
	for part in ["tool","glint"]:
		if a.has(part):
			a[part].queue_free()
			a.erase(part)
	if side>=0:
		a.title=(["Приют","Клеймо"] if k==TRACE else ["Печати","Навес"])[side]
		return
	a.title="Ведомость" if k==TRACE else "Кружка"
	if n>=2 and (k==TRACE or n>=10):
		a.tool=s.witness.Evac238.part(a.node,Art.new().tool(k==TRACE,n))
		if k==TRACE and n==3:a.glint=s.witness.Evac238.part(a.node,Art.new().glint())
	tick_local(l,.0)

static func pan(d:Vector2)->int:
	for i in 3:
		if d.distance_to(PANS[i])<.28:return i
	return -1

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var key:String=SITES[int(s.tracing)]
	var n:=stage(s,job(s))
	if not n or not l.sites.has(key):return
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	var i:=pan(d)
	var center:=d.length()<.26
	if d.length()>1.2:
		a.age=.0
		a.stroke=0
	a.ready=false
	if n==1:
		a.title=("Список" if s.tracing else "Сбор") if i==0 else ("Монета" if s.tracing else "Стропила") if i==2 else "Выбери край"
	elif s.tracing:
		if n==2:
			if a.stroke<3 and d.distance_to(RUB[a.stroke])<.28:a.stroke+=1
			a.tool.position=Vector3(.0,.88,clampf(d.y,-.56,.56))
			a.ready=a.stroke==3 and center
			a.title="Снять лист" if a.ready else ["Вверх","Вниз","Вверх","В центр"][a.stroke]
		else:
			if not a.stroke:
				a.age=a.age+dt if i==0 else .0
				if a.age>=1.:a.stroke=1
			else:a.age+=dt
			var x:=.51*cos(a.age*2.)
			a.tool.position=Vector3(clampf(d.x,-.55,.55),.99-minf(1.,a.age)*.06 if not a.stroke else .99,.0)
			a.glint.visible=a.stroke==1
			a.glint.position=Vector3(x,1.17,.0)
			a.ready=a.stroke==1 and i==2 and absf(x)<.21
			a.title="Клеймо" if a.ready else "Жди блик" if a.stroke and i==2 else "Вправо" if a.stroke else "Остуди ←"
	elif n<9:
		a.title=("%d/40"%amount(n)) if i<0 else "Уже взяли" if (n-2)&(1<<i) else "+10 сов"
	elif n==9:
		a.ready=center
		a.title="Запечатать" if center else "К кружке"
	elif n==10:
		a.age=clampf(a.age+dt*(1. if i==1 else -1.),.0,1.4)
		a.tool.position=Vector3(.0,1.+a.age*.56,-.32)
		a.ready=a.age>=1.35
		a.title="Защёлкнуть" if a.ready else "Подъём" if i==1 else "К вороту ↓"
	else:
		if i==0:a.stroke=1
		a.tool.position=Vector3(clampf(d.x,-.57,.57) if a.stroke else -.57,.8,-.27)
		a.ready=a.stroke==1 and i==2
		a.title="Вбить" if a.ready else "Вправо" if a.stroke else "Подкос ←"

static func advance(l,k:int,n:int):
	var s=l.g.saga
	s.witness.progress[k]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func use(l,key:String):
	var k:=room(l)
	if k<0 or key!=SITES[int(k==TRACE)] or not l.near(key) or l.danger() or l.g.hp<=.0:return
	var s=l.g.saga
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	if not n:
		advance(l,k,1)
		return
	tick_local(l,.0)
	var i:=pan(d)
	if n==1:
		if i==0:advance(l,k,2)
		elif i==2:advance(l,k,3 if k==TRACE else 10)
		else:l.g.note(hint(s),5.)
		return
	if k==KEY and n<9:
		if i<0:l.g.note(hint(s),5.)
		elif (n-2)&(1<<i):l.g.note("Этот купец уже внёс свою долю.",4.)
		else:advance(l,k,2+((n-2)|(1<<i)))
		return
	if not a.ready:
		l.g.note(hint(s),5.)
		return
	if n==10:
		advance(l,k,11)
		return
	side=n-2 if k==TRACE else int(n==11)
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	s.signal_event("room",REGION,l.kind)
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Элкил")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func glint()->Mesh:
		jewel(.0,.0,.0,.103,FIRE,LIGHT)
		return finish()

	func tool(trace:bool,n:int)->Mesh:
		if trace:
			if n==2:box(.0,.0,.0,.48,.11,.1,SOOT,STONE)
			else:band(.0,.0,.0,.17,.06,BRASS,METAL)
		elif n==10:box(.0,.0,.0,1.76,.2,.22,OAK,WOOD)
		else:rod(-U*.72,U*.86,.116,BEAM,WOOD,6)
		return finish()

	func build(trace:bool,n:int,side:int)->Mesh:
		for i:float in S:
			for j:float in S:box(i*.53,.34,j*.31,.084,.7,.084,BEAM,WOOD)
		box(.0,.71,.0,1.56,.085,1.03,OAK,WOOD)
		if trace:
			box(.0,.77,.0,.62,.03,.94,IVORY,CLOTH)
			for j in 6:
				box(-.05,.79,.14*j-.35,.33,.02,.047,SOOT,CLOTH)
				if side==0:box(.19,.79,.14*j-.35,.09,.02,.07,PINE,CLOTH)
			ring(-.55,.0,.75,.13,.9,.21,BRONZE,METAL)
			band(-.55,.0,.9,.19,.01,WATER_BLUE,LIGHT)
			if n!=3:band(.54,.0,.78,.17,.06,BRASS,METAL)
			if side==1:
				for i in 3:box(.47+.072*i,.87,.0,.035,.06,.17,SOOT,METAL)
			return finish()
		ring(.0,-.17,.76,.15,1.08,.23,BRONZE,METAL)
		band(.0,-.17,1.07,.23,.03,BRASS,METAL)
		if n>=10 or side==1:
			for i:float in S:box(i*.73,.88,-.38,.14,1.76,.14,IRON,METAL)
			if n==11 or side==1:box(.0,1.78,-.32,1.76,.2,.22,OAK,WOOD)
			if side==1:
				for i in 5:box(.0,1.92,.29*(i-2),1.92,.12,.28,ROSE if i%2 else IVORY,CLOTH)
		else:
			for i in 3:
				var p:Vector2=PANS[i]*.78
				band(p.x,p.y,.76,.18,.065,IRON,METAL)
				if side==0:jewel(p.x,.89,p.y,.092,ROSE,LIGHT)
				elif n<2 or not ((n-2)&(1<<i)):
					for j in 3:band(p.x,p.y,.84+.047*j,.111,.042,BRASS,METAL)
		return finish()
