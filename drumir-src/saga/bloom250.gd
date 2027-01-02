extends RefCounted

const ID:=250
const REGION:=35
const KEY:=1000
const TRACE:=1001
const SITES:=["bloom250_root","bloom250_dew"]
const AFTER:=[
	"Цветок Жизни раскрылся. На алом лепестке проступила белая стена Цитадели Стоединого. Камень плавится, словно воск.",
	"Ратурас склонился над синей чашечкой распустившегося Цветка. В воде отражается Цитадель Стоединого. Её стена тает."
]
const SIGNS:=[
	"Фея свернулась в лодочке из листа. У неё остался глоток на обратный путь до Алых Лугов.",
	"Вода просочилась сквозь песчаник. На сухой стороне виден тёмный след трещины. Ратурас зарисовал его."
]
const CUPS:=[2,3,5]
const OFFSETS:=[Vector2(-.54,0.),Vector2(.0,.54),Vector2(.54,.0)]
const ROOT:=Vector2(.0,-.54)
static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=8) or (k==TRACE and n<=4))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func room(l)->int:
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return -1
	if l.kind=="temple":return TRACE
	if l.kind=="dungeon" and not l.level and not l.annex and not l.vault:return KEY
	return -1

static func hint(s)->String:
	if s.tracing:return [
		"В храме найди качающийся водосток с последней каплей.",
		"Встань по центру. Поймай каплю на лист, когда носик пройдёт над тобой.",
		"Слева сбереги каплю для феи. Справа проверь, как песчаник пропускает воду.",
		"Загни оба края листа, пройдя снизу вверх. Сомкни их над каплей в центре.",
		"Прижми лист к правому краю камня. Когда появится трещина, сними отпечаток слева."
	][stage(s,TRACE)]
	var n:=stage(s)
	if not n:return "На первом ярусе Застывшего караула осмотри три чаши у корней Цветка Жизни."
	if n==8:return "В корнях восемь капель. В центре открой слив, затем наполни чаши заново."
	return "В корнях %d из 9. Слева 2 капли, снизу 3, справа 5. Набери воду и вылей у ростка сверху."%(0 if n==1 else n)

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if l.kind=="city":return "temple" if s.tracing else "dungeon"
	return SITES[int(s.tracing)] if room(l)==job(s) else "exit"

static func place(l,k:int)->Vector2:
	if k==TRACE:
		# Keep Lait's book and both votive bowls clear.
		for i in 240:
			var pos:Vector2=l.data.start+Vector2.from_angle(TAU*i/24.)*(2.25+floori(i/24.)*.6)
			if not l.valid(pos,.95) or l.nav.plan(l.data.start,pos).is_empty():continue
			var free_spot:=true
			for tag in l.sites:
				if tag not in SITES and pos.distance_to(l.sites[tag].pos)<1.91:free_spot=false
			if free_spot:return pos
		return l.g.saga.witness.spot(l)
	for anchor in ["down","chest2","secret","chest","exit","draft"]:
		if not l.sites.has(anchor):continue
		var picks:Array=l.g.saga.witness.Lock148.around(l,[l.sites[anchor].pos],SITES)
		if not picks.is_empty():return picks[0]
	return Vector2.INF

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
		var p:=place(l,k)
		if not p.is_finite():return
		var node:=MeshInstance3D.new()
		node.name=key
		node.position=Vector3(p.x,0.,p.y)
		node.material_override=l.hollows._material if k==KEY else l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
	var a:Dictionary=l.sites[key]
	var n:=stage(s,k)
	var stamp:=n+10*(1+side)
	if a.state==stamp:return
	a.state=stamp
	a.age=.0
	a.cup=0
	a.fold=0
	a.ready=false
	a.node.mesh=Art.new().build(k==TRACE,n,side)
	for child in a.node.get_children():child.queue_free()
	a.erase("tool")
	if side>=0:
		a.title=(["Лист феи","Трещина"] if k==TRACE else ["Лепестки","Отражение"])[side]
		return
	a.title="Водосток" if k==TRACE else "Три чаши"
	if n:
		a.tool=s.witness.Evac238.part(a.node,Art.new().tool(k==TRACE,n))
		a.tool.visible=k==TRACE
	tick_local(l,.0)

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var key:String=SITES[int(s.tracing)]
	var n:=stage(s,job(s))
	if not n or not l.sites.has(key):return
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	if s.tracing:collect(a,d,n,dt)
	else:water(a,d,n)

static func cup_at(d:Vector2)->int:
	for i in 3:
		if d.distance_to(OFFSETS[i])<.29:return CUPS[i]
	return 0

static func water(a:Dictionary,d:Vector2,n:int):
	if d.length()>1.18:a.cup=0
	a.tool.visible=a.cup>0
	if a.cup:
		a.tool.position=Vector3(d.x,1.1,d.y)
		a.tool.scale=Vector3.ONE*(.69+.1*a.cup)
		a.ready=d.distance_to(ROOT)<.3
		a.tool.rotation.x=-.9 if a.ready else 0.
		a.title="Вылить %d"%a.cup if a.ready else "К ростку ↑"
	else:
		var take:=cup_at(d)
		a.title="Набрать %d"%take if take else "Слить %d"%n if n>1 and d.length()<.24 else "%d/9"%int(n if n>1 else 0)

static func collect(a:Dictionary,d:Vector2,n:int,dt:float):
	a.age+=dt
	if n==1:
		var x:=.57*cos(a.age*2.2)
		a.tool.position=Vector3(x,1.23,-.22)
		a.ready=absf(x)<.26 and d.length()<.3
		a.title="Поймать" if a.ready else "В центр" if d.length()>=.3 else "Жди каплю"
	elif n==2:
		a.tool.position=Vector3(clampf(d.x,-.54,.54),.8,-.22)
		a.title="Фее" if d.x<-.31 else "Камень" if d.x>.31 else "К краю"
	elif n==3:
		if d.length()>1.18:a.fold=0
		if d.distance_to(OFFSETS[1])<.28:a.fold=1
		if a.fold==1 and d.distance_to(ROOT)<.28:a.fold=2
		a.tool.position=Vector3(-.48+.24*a.fold,.91,-.22)
		a.tool.rotation.z=a.fold*.34
		a.ready=a.fold==2 and d.length()<.28
		a.title="Сомкнуть" if a.ready else ["Вниз","Вверх","В центр"][a.fold]
	else:
		if a.fold==0:
			if d.distance_to(OFFSETS[2])>.3:a.age=0.
			if a.age>=1.3:a.fold=1
		a.tool.position=Vector3(.53,.87-minf(.4,a.age*.3),-.22)
		a.ready=a.fold==1 and d.distance_to(OFFSETS[0])<.3
		a.title="Снять след" if a.ready else "Влево" if a.fold else "Прижми справа"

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
	if k==KEY:
		if not a.cup:
			if n>1 and d.length()<.24:
				advance(l,k,1)
				return
			a.cup=cup_at(d)
			water(a,d,n)
			l.g.note("Отнеси чашу к ростку сверху. Если отойти далеко, вода прольётся." if a.cup else hint(s),5.)
			return
		if not a.ready:
			l.g.note("Поднеси чашу к ростку сверху.",4.)
			return
		var total:int=(0 if n==1 else n)+a.cup
		if total>9:
			advance(l,k,1)
			l.g.note("Слишком много воды! Лишняя ушла в слив. Начни заново.",5.)
			return
		if total<9:
			advance(l,k,total)
			return
		side=int(a.cup==3)
	else:
		if n==2:
			if absf(d.x)>.31 and d.length()<1.:advance(l,k,3+int(d.x>0.))
			else:l.g.note(hint(s),5.)
			return
		if not a.ready:
			l.g.note(hint(s),5.)
			return
		if n==1:
			advance(l,k,2)
			return
		side=n-3
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	s.signal_event("dungeon" if k==KEY else "room",REGION,"0" if k==KEY else "temple")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Ратурас")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func cup(x:float,z:float,y:float,r:float):
		ring(x,z,y,r*.42,y+.17,r,BRASS,METAL)
		band(x,z,y+.145,r*.91,.015,WATER_BLUE,LIGHT)

	func tool(trace:bool,n:int)->Mesh:
		if not trace:cup(.0,.0,.0,.22)
		else:
			if n==1:rod(U*.47,-U*.01,.039,BRASS,METAL)
			else:stone(-U*.1,Vector3(.32,.04,.17),PINE,CLOTH,8)
			jewel(.0,.0,.0,.1,Color("71e9fc"),LIGHT)
		return finish()

	func build(trace:bool,n:int,side:int)->Mesh:
		if trace:
			box(.0,.29,-.35,1.49,.58,.63,STONE_GREY,STONE)
			rod(-Z*.55,-Z*.55+U*1.72,.068,BRONZE,METAL)
			box(.0,1.72,-.35,1.42,.09,.52,BRASS,METAL)
			stone(X*.51-Z*.27+U*.66,Vector3(.27,.16,.2),OAK,STONE,8)
			if side==0:
				for i:float in S:stone(Vector3(-.41,.78,-.24+i*.1),Vector3(.29,.16,.13),PINE,CLOTH,7)
				jewel(-.41,.93,-.24,.096,WATER_BLUE,LIGHT)
			elif side==1:
				for j in 4:box(.45+.05*(j%2),.69-.14*j,-.025,.05,.17,.043,WATER_BLUE,LIGHT)
			return finish()
		for i in 3:
			var at:Vector2=OFFSETS[i]
			cup(at.x,at.y,.03,.154+.023*CUPS[i])
			for j in CUPS[i]:jewel(at.x+.081*(j-.5*(CUPS[i]-1)),.24,at.y,.037,IVORY,LIGHT)
		var foot:=Vector3(0.,.0,-.56)
		rod(foot,foot+U*1.35,.052,PINE,WOOD,6)
		for i in 9:
			var d:=Vector3.RIGHT.rotated(U,TAU*i/9.)
			rod(foot+U*.21,foot+d*.37,.034,BRONZE,WOOD,5,.016)
			var lit:=side>=0 or (n>1 and i<n)
			jewel(.14*(i-4),.36,-.32,.058,WATER_BLUE if lit else IRON,LIGHT if lit else METAL)
			var open:=side>=0
			var petal:=foot+U*1.33+d*.15
			rod(petal-d*.15,petal+(d*.42+U*.13 if open else U*.46-d*.12),.114,Color("8acaff") if side==1 else ROSE,CLOTH,6,.021)
		if side>=0:jewel(.0,1.51,-.56,.17,FIRE,LIGHT)
		return finish()
