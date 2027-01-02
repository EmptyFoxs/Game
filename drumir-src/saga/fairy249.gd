extends RefCounted

const ID:=249
const REGION:=35
const KEY:=996
const TRACE:=997
const SITES:=["fairy249_rill","fairy249_poppy","fairy249_dew"]
const AFTER:=[
	"По сердцевине стебля вода добралась до корней. Фея села на сплетённую нить. Из-под листьев выступили три чаши.",
	"Вода смыла ил с жёлоба. Над чистым камнем взлетела фея. Её тень легла на три пустые чаши."
]
const SIGNS:=[
	"На крыле феи заблестела роса. Теперь каждый взмах оставляет на алых лепестках серебряный след.",
	"За храмом распустился второй алый цветок. Ветром его пыльцу понесло обратно на рынок."
]
const PEGS:=[Vector2.LEFT*.55,Vector2.UP*.55,Vector2.RIGHT*.55]

static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=5) or (k==TRACE and n<=3))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func room(l)->int:
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return -1
	if l.kind=="city":return TRACE
	if l.kind=="dungeon" and not l.level and not l.annex and not l.vault and l.sites.has("secret"):return KEY
	return -1

static func hint(s)->String:
	if s.tracing:return [
		"Найди у городского рынка клумбу с алыми маками.",
		"Слева набери росу для крыла. Справа возьми кисточку с пыльцой для бутона.",
		"У храма встань в центре клумбы. Когда капля с листа коснётся крыла, отпусти лист.",
		"У храма проведи кистью по бутону слева направо и обратно. Стряхни пыльцу."
	][stage(s,TRACE)]
	var l=s.g.locals
	if room(l)!=KEY or not l.done("secret"):return "Спустись в Застывший караул. На первом ярусе найди решётку и подними её, если она закрыта."
	return [
		"Загляни в пересохший жёлоб. Лана нашла здесь крыло феи.",
		"Слева возьми стебель для фитиля или справа открой затвор.",
		"Внизу намочи фитиль. Когда он пропитается, подними его из воды.",
		"Вверху набирай воду, внизу сливай. При 50–80% вернись в центр и закрой затвор.",
		"Протяни фитиль через три колышка. Слева, сверху, справа. Завяжи конец.",
		"Встань у нижнего стока и смой ил к корням."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if room(l)!=job(s):return "dungeon" if l.kind=="city" else "exit"
	if s.tracing:return SITES[1+int(stage(s,TRACE)>=2)]
	return SITES[0] if l.done("secret") else "secret"

static func place(l,i:int)->Vector2:
	if not i:
		for anchor in ["secret","chest","exit","down","draft","chest2"]:
			if not l.sites.has(anchor):continue
			var picks:Array=l.g.saga.witness.Lock148.around(l,[l.sites[anchor].pos],SITES)
			if not picks.is_empty():return picks[0]
		return Vector2.INF
	var origin:Vector2=l.sites["market" if i==1 else "temple"].pos
	for radius:float in [3.,4.5,6.,7.5,9.,10.5,12.,15.,18.]:
		for j in 24:
			var p:=origin+Vector2.from_angle(TAU*j/24.)*radius
			if not l.valid(p,1.21):continue
			var clear:=true
			for key in l.sites:
				if key.begins_with("citizen") or key.begins_with("guard") or key.begins_with("neighbor_") or key=="merchant1":continue
				if p.distance_to(l.sites[key].pos)<2.82:
					clear=false
					break
			if clear and not l.nav.plan(l.data.start,p).is_empty():return p
	return Vector2.INF

static func install(l):
	var k:=room(l)
	if k<0:return
	var s=l.g.saga
	var side:=result(s,k)
	var n:=stage(s,k)
	for i in ([0] if k==KEY else [1,2]):
		var key:String=SITES[i]
		if side<0 and (not live(s) or job(s)!=k):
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
			node.material_override=l.hollows._material if not i else l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			var tool:=MeshInstance3D.new()
			tool.cast_shadow=node.cast_shadow
			tool.material_override=node.material_override
			node.add_child(tool)
			l.sites[key]={"key":key,"node":node,"tool":tool,"pos":p,"state":-1}
		var a:Dictionary=l.sites[key]
		var stamp:=n+10*(1+side)
		if stamp==a.state:continue
		a.state=stamp
		a.node.mesh=Art.new().build(i,n,side)
		a.title=["Жёлоб","Алые маки","Бутон"][i] if side<0 else (["Роса","Цветение"] if i else ["Фитиль","Ручей"])[side]
		a.ready=false
		a.step=0
		a.age=0.
		a.tool.visible=side<0 and n>=2 and i!=1
		if a.tool.visible:
			a.tool.mesh=Art.new().tool(i,n)
			a.tool.scale=Vector3.ONE
			a.tool.position=Vector3(.0,.86,-.54)
			a.tool.rotation=Vector3.ZERO
	tick_local(l,0.)

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	var key:=route(l)
	if key not in SITES or not l.sites.has(key):return
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	var n:=stage(s,job(s))
	if n==1:
		var edge:=int(signf(d.x)) if absf(d.x)>.31 and d.length()<1. else 0
		a.title=(["Роса","К краю","Пыльца"] if s.tracing else ["Стебель","К краю","Затвор"])[1+edge]
	elif n>=2:
		if d.length()>1.26:
			a.step=0
			a.age=0.
		if s.tracing:pollinate(a,d,n,dt)
		else:channel(a,d,n,dt)

static func channel(a:Dictionary,d:Vector2,n:int,dt:float):
	var low:=d.distance_to(Vector2.DOWN*.55)<.29
	match n:
		2:
			a.age=clampf(a.age+dt*(1. if low else -2.),0.,1.32)
			a.tool.position.y=1.28-.5*a.age
			a.ready=a.age>=1.32
			a.title="Поднять" if a.ready else "Влага %d%%"%int(a.age*75.) if low else "К воде"
		3:
			if d.distance_to(Vector2.UP*.55)<.29:a.age=minf(1.,a.age+dt)
			elif low:a.age=maxf(0.,a.age-dt)
			a.tool.scale.y=.06+.94*a.age
			a.ready=d.length()<.25 and a.age>=.5 and a.age<=.8
			a.title="Закрыть" if a.ready else ("Слить" if a.age>.8 else "В центр" if a.age>=.5 else "Набрать")+" %d%%"%roundi(100.*a.age)
		4:
			if a.step<3 and d.distance_to(PEGS[a.step])<.29:a.step+=1
			a.tool.position=Vector3(clampf(d.x,-.55,.55),.76-clampf(d.y,-.55,.55),-.38)
			a.ready=a.step==3 and d.distance_to(PEGS[2])<.29
			a.title="Завязать" if a.ready else ["Влево","Вверх","Вправо","Вправо"][a.step]
		5:
			a.ready=low
			a.title="Смыть ил" if low else "К стоку"
			a.tool.position.z=clampf(d.y,-.55,.55)

static func pollinate(a:Dictionary,d:Vector2,n:int,dt:float):
	if n==2:
		a.age=fmod(a.age+dt,2.6) if d.length()<.3 else 0.
		a.tool.position.y=1.58-.66*minf(a.age,1.6)/1.6
		a.ready=a.age>=1.6 and a.age<2.42
		a.title="Отпустить" if a.ready else "Жди росу" if d.length()<.3 else "В центр"
	else:
		var hand:=int(signf(d.x)) if absf(d.x)>.36 and d.length()<.9 else 0
		if a.step<3 and hand==(-1 if a.step!=1 else 1):a.step+=1
		a.tool.position.x=clampf(d.x,-.56,.56)
		a.tool.rotation.z=-a.tool.position.x
		a.ready=a.step==3 and hand<0
		a.title="Стряхнуть" if a.ready else "Вправо" if a.step==1 else "Влево"

static func advance(l,n:int):
	var s=l.g.saga
	s.witness.progress[job(s)]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func use(l,key:String):
	var k:=room(l)
	if k<0 or key not in SITES or (key==SITES[0])!=(k==KEY) or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	if route(l)!=key:l.g.note(hint(s),6.)
	elif not n:advance(l,1)
	elif n==1:
		if absf(d.x)>.31 and d.length()<1.:advance(l,2+int(d.x>0.))
		else:l.g.note(hint(s),6.)
	elif not a.ready:l.g.note(hint(s),6.)
	elif k==KEY and n<4:advance(l,n+2)
	else:
		side=n%2
		s.witness.progress.erase(k)
		s.witness.history[k]=[REGION,l.kind,side]
		s.signal_event("secret" if k==KEY else "gather",REGION,"")
		install(l)
		var line:String=AFTER[side] if k==KEY else SIGNS[side]
		l.g.note(line,6.)
		l.g.trail.speech.say(l.g.trail,line,"Лана")
		l.g.save_game()
		if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func bloom(at:Vector3,open:bool):
		rod(Vector3(at.x,.2,at.z),at,.035,PINE,WOOD,5)
		for j in (6 if open else 3):
			var tip:=Vector3(.2 if open else .067,.06 if open else .18,0.).rotated(U,j*TAU/(6 if open else 3))
			rod(at,at+tip,.044,ROSE,CLOTH,6,.11 if open else .05)
		jewel(at.x,at.y+.06,at.z,.067,BRASS,LIGHT)

	func wing(at:Vector3,high:bool):
		for d:float in S:
			rod(at,at+Vector3(.24*d,.23 if high else -.09,.03),.036,Color("74d8cf"),GLASS,6,.114)
		jewel(at.x,at.y,at.z,.086,IVORY,LIGHT)

	func build(i:int,n:int,side:int)->Mesh:
		if i:
			box(.0,.2,-.56,1.52,.4,.56,BRONZE,METAL)
			box(.0,.415,-.56,1.35,.05,.45,SOOT,STONE)
			for j in 3:bloom(Vector3((j-1)*.47,.67+.14*(j%2),-.56),i==1 or side==1)
			if i==2 and side!=1:wing(Vector3(.0,.96,-.44),side==0)
			if side==0:
				for x:float in S:jewel(.43*x,.86,-.45,.067,WATER_BLUE,LIGHT)
		else:
			box(.0,.17,-.47,1.58,.34,.49,STONE_GREY,STONE)
			for d:float in S:box(.0,.4,-.47+.19*d,1.58,.14,.09,BRASS,METAL)
			for j in 3:
				var p:=Vector3(PEGS[j].x,.74-PEGS[j].y,-.61)
				rod(p-U*(p.y-.4),p,.035,BEAM,WOOD)
				jewel(p.x,p.y,p.z,.066,BRASS)
				if j and side==0:rod(Vector3(PEGS[j-1].x,.74-PEGS[j-1].y,-.61),p,.04,WATER_BLUE,LIGHT)
			wing(Vector3(.0,1.57 if side>=0 else .76,-.53),side>=0)
			if side==1:box(.0,.408,-.47,1.58,.09,.25,WATER_BLUE,LIGHT)
			if side<0:
				band(.0,.55,.015,.16,.034,WATER_BLUE,LIGHT)
				if n==4:
					for p:Vector2 in PEGS:band(p.x,p.y,.015,.13,.034,BRASS,LIGHT)
		return finish()

	func tool(i:int,n:int)->Mesh:
		if i and n==2:jewel(.0,.0,.15,.088,WATER_BLUE,LIGHT)
		elif i:
			rod(U*.07,U*.47,.033,OAK,WOOD)
			rod(U*.07,-U*.09,.04,BRASS,CLOTH,6,.089)
		elif n==3:box(.0,.49,.0,.14,.98,.17,WATER_BLUE,LIGHT)
		elif n==5:box(.0,-.41,.0,.46,.09,.3,WATER_BLUE,LIGHT)
		else:rod(-X*.27,X*.27,.046,PINE,WOOD,7)
		return finish()
