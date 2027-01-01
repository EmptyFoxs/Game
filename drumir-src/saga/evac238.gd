extends RefCounted

const ID:=238
const REGION:=34
const KEY:=952
const TRACE:=953
const SITES:=["evac238_party","evac238_stairs","evac238_brace"]
const AFTER:=[
	"За аркой Бомба пересчитала красные шапки. Со стороны пролома ещё слышны команды дозора.",
	"Носилки спустили под арку. Раненый десятник передал приказ о сборе у нижней лестницы."
]
const SIGNS:=[
	"Под щитом в кладке застряли обломки. Последний дозорный успел проскользнуть под него.",
	"По опоре прошла дрожь. Чёрные когти осыпались, и купол снова опирается на камень."
]

static func valid(k:int,n:int)->bool:return k in [KEY,TRACE] and n>=0 and n<=4
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func victory(s):
	if live(s) and not s.tracing and not stage(s) and s.g.siege.won and s.g.siege.region==REGION and s.g.siege.defending:
		s.witness.progress[KEY]=1

# Keep the original wave's patrol key. Even a save on the southern road
# with just one of the two roles left must never spawn a second patrol.
static func den(w)->Vector2:return w.center(REGION)+Vector2.from_angle(deg_to_rad(110.))*28.

static func deploy(w)->Vector2:
	var s=w.g.saga
	if live(s) and s.tracing and stage(s,TRACE)<2:
		var roles:=Array(String(w.g.locals.PATROLS["Гребень волны"]).split(" "))
		w.packs.ambush(den(w),roles.slice(stage(s,TRACE)))
	return target(w)

static func target(w)->Vector2:
	if stage(w.g.saga,TRACE)>=2:return w.center(REGION)+w.g.locals.DOOR
	for f in w.g.foes:
		if not f.dead and f.has("pack") and f.pack.group==w.packs._quest_key(den(w)):return w.g.xz(f.node.position)
	return den(w)

static func credit(s,group:String):
	if not applies(s) or not s.active or s.receipt or s.trace_count or s.decision>=0 or result(s,TRACE)>=0 or stage(s,TRACE)>=2:return
	var w=s.g.wild
	if group!=w.packs._quest_key(den(w)):return
	# An older assisted save could contain only the shade before the first
	# kill. In that case the drake still has to come out of the breach.
	var first:=not stage(s,TRACE)
	s.witness.progress[TRACE]=1 if first or w.packs._ambushes.has(group) else 2
	if first and not w.packs._ambushes.has(group):deploy(w)
	if s.tracing:s.g.note(hint(s),5.)

static func hint(s)->String:
	if s.tracing:return [
		"За воротами к югу от стены найди двух тварей Хаоса.",
		"Убей последнюю тварь у южной стены.",
		"В городе у опоры слева возьми щит, справа — молот.",
		"Веди щит под падающими камнями. Прикрой дозор дважды.",
		"Шагни к опоре в центре. Ударь молотом, когда обруч опустится до скоб."
	][stage(s,TRACE)]
	return [
		"У Сиреневого начни оборону. Удержи ворота и знамя.",
		"У пролома слева позови детей Бомбы, справа возьмись за носилки.",
		"Проводи детей к нижней лестнице. Дождись обеих красных шапок.",
		"Встань между ручками носилок справа и подними их вместе с дозорным.",
		"Веди носилки к лестнице. Когда дозорный догонит, остановись и опусти их."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if l.kind!="city":return "exit"
	if s.tracing:return SITES[2] if stage(s,TRACE)>=2 else "exit"
	return "companion" if not stage(s) else SITES[int(stage(s) in [2,4])]

static func part(node,model:Mesh)->MeshInstance3D:
	var piece:=MeshInstance3D.new()
	piece.mesh=model
	piece.cast_shadow=node.cast_shadow
	piece.material_override=node.material_override
	node.add_child(piece)
	return piece

static func install(l):
	if not l.active or l.region!=REGION or l.kind!="city" or not l.sites.has("exit"):return
	var s=l.g.saga
	for i in 3:
		var key:String=SITES[i]
		var k:=TRACE if i==2 else KEY
		var n:=stage(s,k)
		var side:=result(s,k)
		var keep:=side>=0 and i>0
		if not keep and (side>=0 or not live(s) or job(s)!=k or n<(2 if i==2 else 1)):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=s.witness.Ribbon190.place(l,[0,2,3][i])
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1,"party":[]}
		var a:Dictionary=l.sites[key]
		var stamp:=n+10*(1+side)
		if a.state==stamp:continue
		a.state=stamp
		a.ready=false
		a.age=0.
		a.count=0
		a.node.mesh=Art.new().build(i,n,side,result(s,949)==0)
		for child in a.node.get_children():child.queue_free()
		a.party.clear()
		if i==2:
			a.title=["Заслон","Чистая опора"][side] if keep else ["Опора","Щит","Молот"][n-2]
			if n in [3,4]:
				a.tool=part(a.node,Art.new().tool(n))
				if n==3:a.rock=part(a.node,Art.new().debris())
			continue
		a.title=["Младшие","Десятник"][side] if keep else "Лестница" if i else "Пролом"
		if i and not keep:continue
		if (keep and not side) or (not i and n in [1,2]):
			for j in 2:
				var kid:=part(a.node,s.witness.Kids232.Art.new().pupil(j))
				kid.position=Vector3((j-.5)*.84 if i else -.49,0.,.42 if i else (j-.5)*.76)
				a.party.append(kid)
		if (keep and side) or (not i and n!=2):
			var litter:=part(a.node,Art.new().stretcher())
			litter.position=Vector3(0. if i else .46,.46 if n==4 else 0.,.17 if i else -.16)
			a.party.append(litter)
			if n==4:
				a.bearer=l.streets._actor("guard",a.pos)
				a.bearer.reparent(a.node)
				a.bearer.position=Vector3(.46,0.,-1.)

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.kind!="city" or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var n:=stage(s,job(s))
	var key:String=SITES[2 if s.tracing else 0]
	if not l.sites.has(key):return
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	if s.tracing:
		if n==2:a.title="Взять щит" if edge(d)<0 else "Взять молот" if edge(d)>0 else "Опора"
		elif n==3:cover(a,d,dt,result(s,949)==1)
		elif n==4:
			a.age=fmod(a.age+dt,3.)
			a.tool.position.y=1.18+.66*cos(a.age*TAU/3.)
			a.ready=d.length()<.34 and a.tool.position.y<.74
			a.title="Ударить!" if a.ready else "В центр" if d.length()>=.34 else "Жди скоб"
		return
	if n==1:a.title="Позвать" if edge(d)<0 else "К носилкам" if edge(d)>0 else "Пролом"
	elif n==3:
		var aligned:=d.distance_to(Vector2(.46,.52))<.31
		a.age=clampf(a.age+dt*(1. if aligned else -2.),0.,1.)
		a.party[0].position.y=.46*a.age
		a.ready=a.age>=1.
		a.title="Поднять" if a.ready else "Жди" if aligned else "К ручкам"
	elif n in [2,4] and l.sites.has(SITES[1]):escort(l,a,l.sites[SITES[1]],n==4,dt)

static func edge(d:Vector2)->int:
	return int(signf(d.x)) if absf(d.x)>.29 and d.length()<.94 else 0

static func cover(a:Dictionary,d:Vector2,dt:float,reserve:bool):
	if a.ready:return
	var side:=1. if a.count%2==0 else -1.
	a.tool.position.x=clampf(d.x,-.56,.56)
	a.age+=dt
	a.rock.position=Vector3(side*.56,2.56-a.age*.93,.23)
	if a.age>=1.7:
		if d.distance_to(Vector2(side*.56,0.))<(.45 if reserve else .34):a.count+=1
		a.age=0.
		a.ready=a.count>=2
		a.rock.visible=not a.ready
	a.title="В укрытие" if a.ready else "Вправо 0/2" if not a.count else "Влево 1/2"

# The rear bearer needs room to turn. The stretcher cannot be put down
# while it is moving or when the party is still behind a wall.
static func escort(l,a:Dictionary,stairs:Dictionary,guard:bool,dt:float):
	var lead:Vector2=l._pos()
	var arrived:=0
	a.age+=dt
	for actor in a.party:
		var p:Vector2=a.pos+l.g.xz(actor.position)
		var gap:=lead.distance_to(p)
		var span:=.94 if guard else .62
		var moving:=gap>span+.025
		if moving:
			var delta:Vector2=l.nav.towards(p,lead,.28)*minf((2.65 if guard else 3.98)*dt,gap-span)
			p=l.nav.slide(p,delta,.24)
			actor.rotation.y=atan2(delta.x,delta.y)
		if guard:
			var heel:Vector2=l.nav.slide(p,Vector2.UP.rotated(-actor.rotation.y)*.91,.21)-a.pos
			a.bearer.position=Vector3(heel.x,0.,heel.y)
			a.bearer.rotation.y=actor.rotation.y
		var offset:Vector2=p-a.pos
		actor.position=Vector3(offset.x,.46 if guard else absf(sin(a.age*11.))*.059 if moving else 0.,offset.y)
		if p.distance_to(stairs.pos)<1.95 and l.clear_path(p,stairs.pos,.14) and (not guard or not moving):arrived+=1
		lead=p
	var full:bool=arrived==a.party.size() and arrived>0
	if guard:
		stairs.age=clampf(stairs.age+dt*(1. if full else -4.),0.,.71)
		stairs.ready=stairs.age>=.71
		stairs.title="Опустить" if stairs.ready else "Жди носилки"
	else:
		stairs.ready=full
		stairs.title="Пропустить" if full else "Дошли %d/2"%arrived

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
	if k==KEY:s.signal_event("siege",REGION,"defend")
	else:s.signal_event("kill",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Сиреневый")
	l.g.save_game()
	if s.ready():s.open()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or l.kind!="city" or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var k:=TRACE if i==2 else KEY
	var side:=result(s,k)
	if side>=0:
		l.g.note(SIGNS[side] if i==2 else AFTER[side],6.)
		return
	if not live(s) or job(s)!=k:return
	var n:=stage(s,k)
	var a:Dictionary=l.sites[key]
	var x:=edge(l._pos()-a.pos)
	if i==0:
		if n==1 and x:advance(l,2+int(x>0));return
		if n==3 and a.ready:advance(l,4);return
	elif i==1 and n in [2,4] and a.ready:finish_job(l,int(n==4));return
	elif i==2:
		if n==2 and x:advance(l,3+int(x>0));return
		if n in [3,4] and a.ready:finish_job(l,n-3);return
	l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func stretcher()->Mesh:
		for d:float in S:
			rod(X*.245*d+Z*.88+U*.12,X*.245*d-Z*.86+U*.12,.046,OAK,WOOD)
			rod(X*.246*d+Z*.61+U*.12,X*.246*d+Z*.83+U*.12,.053,BRASS,METAL)
			rod(X*.102*d+U*.26,X*.11*d+Z*.49+U*.2,.1,IRON,METAL)
			box(.11*d,.25,.54,.16,.23,.16,BEAM,WOOD)
		box(0.,.12,0.,.52,.081,1.21,IVORY,CLOTH)
		stone(-Z*.13+U*.26,Vector3(.245,.17,.32),WATER_BLUE,CLOTH,8)
		stone(-Z*.48+U*.31,Vector3(.15,.17,.16),Color("e6ac82"),CLOTH,8)
		rod(-Z*.51+U*.31,-Z*.62+U*.33,.185,IRON,METAL,9)
		for h:float in [-.23,-.11]:box(0.,.409,h,.37,.047,.083,IVORY,CLOTH)
		return finish()

	func debris()->Mesh:
		for d:float in S:stone(X*.11*d,Vector3(.12,.18,.14),SOOT,STONE,6)
		return finish()

	func tool(n:int)->Mesh:
		if n==3:
			box(0.,.88,.21,.78,.13,.68,IRON,METAL)
			for d:float in S:box(.32*d,.95,.21,.07,.056,.72,BRASS,METAL)
			rod(U*.1+Z*.18,U*.85+Z*.18,.05,OAK,WOOD)
		else:
			ring(0.,-.31,0.,.28,.335,.105,BRASS,METAL)
			rod(Z*.55,-Z*.04,.042,BEAM,WOOD)
			box(0.,.05,-.04,.45,.19,.17,IRON,METAL)
		return finish()

	func build(i:int,n:int,side:int,lit:bool)->Mesh:
		if not i:
			for d:float in S:
				band(.49*d,0.,.01,.31,.035,ROSE if d<0 else BRASS,CLOTH)
				ashlar(Vector3(.76*d,.27,-.56),Vector3(.25,.28,.22),.056,STONE_GREY,STONE)
				rod(X*.76*d-Z*.56+U*.42,X*.96*d-Z*.56+U*1.12,.055,BEAM,WOOD)
			if n==3:box(.46,.04,.52,.4,.065,.34,BRASS,METAL)
		elif i==1:
			for j in 4:ashlar(Vector3(0.,.067*j,-.25*j),Vector3(.83,.069+.067*j,.19),.04,STONE_GREY,STONE)
			for d:float in S:
				band(d*.79,-.28,.04,.13,1.73,BEAM,WOOD)
				rod(X*.79*d+U*1.73-Z*.28,U*2.22-Z*.28,.12,BRASS,METAL)
				if lit:rod(X*.67*d+U*.11,X*.67*d+U*.52-Z*.82,.035,WATER_BLUE,LIGHT)
			flag(0.,2.22,-.28,.69,.47,IVORY if side==1 else ROSE if side==0 else WATER_BLUE)
		else:
			band(0.,-.31,.01,.26,1.93,STONE_GREY,STONE)
			for h:float in [.04,.59,1.74]:band(0.,-.31,h,.31,.09,BRASS,METAL)
			if side<0:
				for d:float in S:
					band(.56*d,0.,.02,.21,.055,IVORY if d<0 else BRASS,METAL)
					rod(U*1.71+X*.17*d,U*1.31+X*.34*d,.097,SOOT,STONE,7,.019)
			elif side==0:
				box(0.,1.01,.18,1.38,.15,.77,IRON,METAL)
				for d:float in S:rod(X*.58*d,X*.58*d+U*1.01,.046,OAK,WOOD)
				stone(U*1.14+Z*.22,Vector3(.21,.13,.16),SOOT,STONE,8)
			else:
				band(0.,-.31,1.93,.248,.12,WATER_BLUE,LIGHT)
				for d:float in S:stone(X*d*.48+U*.1,Vector3(.14,.14,.18),SOOT,STONE,6)
		return finish()
