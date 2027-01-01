extends RefCounted

const ID:=239
const REGION:=34
const KEY:=956
const TRACE:=957
const SITES:=["last239_helm","last239_bolt"]
const PATROL:=["ember","shaman","stalker"]
const CHOIR:=[Vector2(-.57,.17),Vector2(0.,-.58),Vector2(.57,.17)]
const AFTER:=[
	"«Смена пришла». С башни тебе отвечает твой же голос. Ноль Пятый отдаёт честь пустому шлему.",
	"В шлеме спорят двенадцать голосов. Последним кричит самый молодой дозорный. Ему доверили смену."
]
const SIGNS:=[
	"Снизу дважды дёрнули шнур в ответ. Под капюшоном остался проход к нижней лестнице.",
	"За спиной последнего бойца лёг засов. Ноль Пятый оставил на нём свой капюшон."
]

static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=6) or (k==TRACE and n<=3))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and (s.tracing or (not s.oath and not s.scout))
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0
static func room(l)->bool:
	return l.active and l.region==REGION and l.kind=="dungeon" and not l.level and not l.annex and not l.vault and l.sites.has_all(["exit","secret"])

# Neither the stings of 234 nor the wave of 238 can clear this patrol.
static func den(w)->Vector2:return w.center(REGION)+Vector2(27.,0.)

# Edition 52 could leave a partial group on the 28 m patrol ring. Move just
# that group to the east gate before the overworld spawns the saved packs.
static func restore(s):
	if not s.g or not "wild" in s.g or not s.g.wild or not "packs" in s.g.wild or not s.g.wild.packs or not "_ambushes" in s.g.wild.packs:return
	var w=s.g.wild
	var groups:Dictionary=w.packs._ambushes
	if groups.is_empty():return
	var key:String=w.packs._quest_key(den(w))
	if groups.has(key):return
	for old in groups.keys():
		var squad:Dictionary=groups[old]
		if old!=w.packs._quest_key(squad.pos) or absf(squad.pos.distance_to(w.center(REGION))-28.)>.01:continue
		var slots:Array=squad.roles.duplicate()
		if slots.is_empty() or slots.size()>3:continue
		var match_roles:=true
		for j in slots.size():
			if slots[j]!="" and slots[j]!=PATROL[j]:match_roles=false
		if not match_roles:continue
		while slots.size()<3:slots.append(PATROL[slots.size()])
		for j in slots.size():
			if slots.count("")>=stage(s):break
			slots[j]=""
		groups.erase(old)
		groups[key]={"pos":den(w),"roles":slots}
		return

static func deploy(w)->Vector2:
	var s=w.g.saga
	if live(s) and not s.tracing and stage(s)<3:
		w.packs.ambush(den(w),PATROL.slice(stage(s)))
	return target(w)

static func target(w)->Vector2:
	if stage(w.g.saga)>=3:return w.center(REGION)+w.g.locals.DOOR
	var group:String=w.packs._quest_key(den(w))
	for f in w.g.foes:
		if not f.dead and f.has("pack") and f.pack.group==group:return w.g.xz(f.node.position)
	return den(w)

static func credit(s,group:String):
	if not applies(s) or not s.active or s.receipt or s.main_count or result(s,KEY)>=0 or stage(s)>=3:return
	var w=s.g.wild
	if group!=w.packs._quest_key(den(w)):return
	# The pack ledger records empty slots before credit, even for simultaneous kills.
	var slots:Array=w.packs._ambushes.get(group,{}).get("roles",[])
	s.witness.progress[KEY]=3-slots.size()+slots.count("")
	if not s.tracing:s.g.note(hint(s),4.)

static func hint(s)->String:
	if s.tracing:
		if not room(s.g.locals) or not s.g.locals.done("secret"):return "Открой решётку на первом ярусе Расколотого нефа."
		return [
			"У решётки подними капюшон нищего.",
			"Слева передай знак по шнуру, справа закрой засов.",
			"Дважды оттяни шнур вниз и вернись в центр за ответом.",
			"Пропусти замыкающего. Затем сдвинь засов слева направо."
		][stage(s,TRACE)]
	return [
		"За восточными воротами пробейся через троих слуг Хаоса.",
		"Двое ещё держат проход у восточных ворот.",
		"Добей последнего из троих у восточных ворот.",
		"Вернись в Цитадель. Подними забрало шлема Ноля Пятого.",
		"Слева запиши свой голос, справа собери весь дозор.",
		"Встань у шлема. На двух вспышках скажи «Смена» и «пришла».",
		"От шлема обойди три медных круга и вернись в центр."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not l.active or l.region!=REGION or not live(s):return ""
	if not s.tracing:return SITES[0] if l.kind=="city" and stage(s)>=3 else "exit"
	if l.kind=="city":return "dungeon"
	if not room(l):return "exit"
	return SITES[1] if l.done("secret") else "secret"

static func place(l)->Vector2:
	var witness=l.g.saga.witness
	if l.kind=="city":return witness.Ribbon190.place(l,2)
	for anchor in ["secret","relic","down","exit","draft","chest2","chest"]:
		if not l.sites.has(anchor):continue
		var points:Array=witness.Lock148.around(l,[l.sites[anchor].pos],SITES)
		if not points.is_empty():return points[0]
	return Vector2.INF

static func install(l):
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return
	var city:bool=l.kind=="city"
	if not city and not room(l):return
	var s=l.g.saga
	var k:=KEY if city else TRACE
	var key:String=SITES[int(not city)]
	var n:=stage(s,k)
	var side:=result(s,k)
	if side<0 and (not live(s) or k!=job(s) or (city and n<3)):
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
		node.material_override=l.streets._material._material if city else l.hollows._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		var tool:=MeshInstance3D.new()
		tool.material_override=node.material_override
		tool.cast_shadow=node.cast_shadow
		node.add_child(tool)
		l.sites[key]={"node":node,"key":key,"pos":p,"state":-1,"tool":tool}
	var a:Dictionary=l.sites[key]
	var mark:=n+10*(1+side)
	if a.state==mark:return
	a.state=mark
	a.age=0.
	a.stroke=0
	a.armed=false
	a.ready=false
	a.title=(["Голос","Дозор"] if city else ["Отклик","Заперто"])[side] if side>=0 else "Шлем" if city else "Капюшон"
	a.node.mesh=Art.new().build(city,n,side)
	a.tool.visible=side<0 and n>=(5 if city else 2)
	if a.tool.visible:
		a.tool.position=Vector3.ZERO
		a.tool.scale=Vector3.ONE
		a.tool.mesh=Art.new().moving(n)
		tick_local(l,0.)

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var key:String=SITES[int(s.tracing)]
	if not l.sites.has(key):return
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	var n:=stage(s,job(s))
	if n==(1 if s.tracing else 4):
		a.title=("Шнур" if s.tracing else "Мой голос") if d.x<-.28 else ("Засов" if s.tracing else "Весь дозор") if d.x>.28 else "Выбери край"
	elif n==5:
		a.age=fmod(a.age+dt,2.)
		a.ready=d.length()<.34 and a.age>=1.
		a.tool.position=Vector3(.74,1.73+a.age*.21,-.22)
		a.tool.scale=Vector3.ONE*(1. if a.age>=1. else .18)
		a.title=("Пришла!" if a.stroke else "Смена!") if a.ready else "Ближе" if d.length()>=.34 else "Жди эхо"
	elif n==6:
		# Choosing the chorus at the right edge must not collect that rank.
		if not a.armed:
			a.armed=d.length()<.3
			a.title="К шлему"
			return
		for i in CHOIR.size():
			if a.stroke & (1<<i) or d.distance_to(CHOIR[i])>.26:continue
			a.stroke|=1<<i
			a.node.mesh=Art.new().build(true,n,-1,a.stroke)
		var edge:=d.limit_length(.64)
		a.tool.position=Vector3(edge.x,1.45,edge.y)
		a.ready=a.stroke==7 and d.length()<.3
		a.title="Записать" if a.ready else "К шлему" if a.stroke==7 else "Голоса %d/12"%(4*(int(a.stroke&1)+int((a.stroke>>1)&1)+int(a.stroke>>2)))
	elif n==2:
		if a.stroke<4 and d.distance_to(Vector2.DOWN*(.59 if not a.stroke%2 else 0.))<.26:a.stroke+=1
		a.tool.position.y=-clampf(d.y,0.,.59)
		a.ready=a.stroke==4 and d.length()<.29
		a.title="Принять" if a.ready else "Отпусти" if a.stroke%2 or a.stroke==4 else "Тяни вниз"
	elif n==3:
		# The guard crosses the sill first. A fresh stroke must start at the left staple.
		a.age=minf(2.,a.age+dt)
		if a.age<2.:
			a.tool.position.z=.9*a.age-1.
			a.title="Пропусти"
			return
		if not a.stroke:
			a.tool.mesh=Art.new().bar()
			a.stroke=1
		if d.distance_to(Vector2.LEFT*.56)<.27:a.stroke=2
		if d.length()>1.1:a.stroke=1
		a.tool.position=Vector3(clampf(d.x,-.56,.56)*.68 if a.stroke==2 else -.38,0.,0.)
		a.ready=a.stroke==2 and d.distance_to(Vector2.RIGHT*.56)<.27
		a.title="Защёлкнуть" if a.ready else "Вправо" if a.stroke==2 else "Возьми слева"

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.danger() or l.g.hp<=0.:return
	if (not i and l.kind!="city") or (i and not room(l)):return
	var s=l.g.saga
	var k:=TRACE if i else KEY
	var side:=result(s,k)
	if side>=0:
		l.g.note(SIGNS[side] if i else AFTER[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	var base:=0 if i else 3
	if n<base or (i and not l.done("secret")):
		l.g.note(hint(s),6.)
		return
	var a:Dictionary=l.sites[key]
	if n<base+2:
		var dx:float=l._pos().x-a.pos.x
		if n==base:s.witness.progress[k]=n+1
		elif absf(dx)>.28:s.witness.progress[k]=n+1+int(dx>0.)
		install(l)
		l.g.note(hint(s),6.)
		l.g.save_game()
		return
	if not a.ready:
		l.g.note(hint(s),6.)
		return
	if n==5 and not a.stroke:
		a.stroke=1
		a.ready=false
		a.age=0.
		l.g.note("«Смена…» Дождись следующей вспышки.",4.)
		return
	side=n-base-2
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	s.signal_event("secret" if i else "kill",REGION,"")
	install(l)
	var line:String=SIGNS[side] if i else AFTER[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Ноль Пятый")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func helm(p:Vector3,size:float,open:bool):
		var old:=start(p,0.,size)
		stone(U*.32,Vector3(.36,.39,.34),IRON,METAL,12,0.)
		band(0.,0.,.03,.37,.08,BRASS,METAL)
		for sign_x:float in S:
			box(.28*sign_x,.25,.19,.11,.33,.19,BRONZE,METAL)
			jewel(.34*sign_x,.41,.13,.065,IVORY,METAL)
		var y:=.52 if open else .32
		box(0.,y,.31,.57,.19,.14,BRASS,METAL)
		box(0.,y+.023,.39,.47,.04,.021,SOOT,METAL)
		rod(U*.46-Z*.23,U*.75-Z*.1,.088,ROSE,CLOTH)
		rod(U*.75-Z*.1,U*.69+Z*.19,.088,ROSE,CLOTH)
		frame=old

	func bar()->Mesh:
		box(-.3,.89,.01,1.23,.14,.14,BRASS,METAL)
		rod(U*.89,U*.89+Z*.24,.057,IRON,METAL)
		jewel(0.,.89,.25,.089,BRONZE,METAL)
		return finish()

	func moving(n:int)->Mesh:
		if n==2:
			rod(-X*.52+U*1.95,-X*.52+U*.84,.025,IVORY,CLOTH)
			jewel(-.52,.84,.0,.12,BRASS,METAL)
		elif n==3:
			helm(U*1.04,.64,false)
			ring(0.,0.,.16,.23,1.13,.16,ROSE,CLOTH)
			box(.22,.78,0.,.28,.54,.11,BRASS,METAL)
		elif n==5:ring(0.,-.29,0.,.44,.1,.49,FIRE,LIGHT,16)
		else:jewel(0.,0.,0.,.096,IVORY,LIGHT)
		return finish()

	func build(city:bool,n:int,side:int,voices:=0)->Mesh:
		if city:
			var old:=start(Vector3(.74,0.,-.22))
			band(0.,-.29,0.,.36,.18,STONE_GREY,STONE)
			band(0.,-.29,.18,.26,.59,BEAM,WOOD)
			band(0.,-.29,.77,.44,.1,BRASS,METAL)
			helm(Vector3(0.,.88,-.29),1.26,n>=4 or side>=0)
			if side==0:ring(0.,-.29,1.89,.41,1.98,.48,FIRE,LIGHT,16)
			frame=old
			if n==6 or side==1:
				for i in CHOIR.size():
					var p:Vector2=CHOIR[i]
					var heard:bool=side==1 or (voices & (1<<i))!=0
					band(p.x,p.y,.015,.22,.043,IVORY if heard else BRASS,LIGHT if heard else METAL)
					if heard:
						for j in 4:jewel(p.x+(j-1.5)*.09,.13,p.y,.045,WATER_BLUE,LIGHT)
		else:
			for sign_x:float in S:
				box(sign_x*.61,.96,-.3,.19,1.92,.22,BEAM,WOOD)
				box(sign_x*.61,.9,-.11,.23,.34,.22,IRON,METAL)
			box(0.,1.91,-.3,1.56,.16,.3,OAK,WOOD)
			# A folded hood, with its loose cord leading down into the stairwell.
			stone(Vector3(-.52,1.67,-.09),Vector3(.22,.26,.2),BEAM,CLOTH,9)
			ring(-.52,-.08,1.25,.29,1.71,.2,BEAM,CLOTH)
			stone(Vector3(-.52,1.58,.086),Vector3(.14,.19,.08),DARK,CLOTH,8)
			if n!=2:
				rod(-X*.52+U*1.39,-X*.52+U*.43,.026,IVORY,CLOTH)
				jewel(-.52,.43,0.,.09,BRASS,METAL)
			if side==0:
				rod(-X*.52+U*.4,Z*.66+U*.08,.035,IVORY,CLOTH)
				for z:float in [.52,.68]:jewel(0.,.09,z,.069,WATER_BLUE,LIGHT)
			if side==1 or (n!=3 and side!=0):
				box(0. if side==1 else -.67,.89,.01,1.43,.14,.14,BRASS,METAL)
				if side==1:
					for j in 6:box((j-2.5)*.19,.94,-.23,.08,1.85,.1,IRON,METAL)
		return finish()
