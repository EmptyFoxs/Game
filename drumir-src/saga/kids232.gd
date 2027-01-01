extends RefCounted

const ID:=232
const REGION:=12
const KEY:=928
const TRACE:=929
const SITES:=["kids232_pair","kids232_cart","kids232_banner","kids232_pot","kids232_bench","kids232_badges"]
const ROOMS:=[Vector2(0.,1.18),Vector2(-2.68,-.47),Vector2(1.96,3.61)]
const AFTER:=[
	"У знамени две красные шапки. Младшие между дозорными, повар догнал своих.",
	"Клин под колесом. Мальчишка догнал отряд, теперь он несёт знамя."
]
const SIGNS:=[
	"Кашевар отдал свою миску младшей. Теперь и сам поел.",
	"Насечки совпали. Брат с сестрой вышли вместе, на двоих взяли одну миску."
]

static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=4) or (k==TRACE and n<=3))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func hint(s)->String:
	if s.tracing:return [
		"В доме найди котелок или ящик с жетонами.",
		"У скамьи лей справа до ободка. Шагни к центру.",
		"У скамьи найди парный жетон с двумя зарубками.",
		"Совмести половинки справа у ящика."
	][stage(s,TRACE)]
	return [
		"Спроси Бомбу, кто ещё не вышел из шахты.",
		"Позови младших или освободи мальчика у тележки.",
		"Веди младших к знамени. Дождись обоих под полотнищем.",
		"Подойди к тележке слева. Подбей клин под колесо.",
		"Проводи отставшего к знамени. Дождись его у дозора."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if s.tracing:
		if l.kind=="city":return "house"
		return SITES[[3,4,4,5][stage(s,TRACE)]] if l.kind=="house" else "exit"
	if l.kind!="city":return "exit"
	return "companion" if not stage(s) else SITES[[0,0,2,1,2][stage(s)]]

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["city","house"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var city:bool=l.kind=="city"
	var k:=KEY if city else TRACE
	var n:=stage(s,k)
	var side:=result(s,k)
	for j in 3:
		var i:=j if city else j+3
		var key:String=SITES[i]
		var keep:bool=side>=0 and (i==2 or (i==1 and side==1) or i==4+side)
		if not keep and (not live(s) or k!=job(s)):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=s.witness.Ribbon190.place(l,[0,2,3][i]) if city else ROOMS[j]
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"pos":p,"key":key,"state":-1,"kids":[]}
		var a:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if mark==a.state:continue
		a.state=mark
		a.ready=false
		a.age=0.
		a.title=["Младшие","Тележка","Знамя","Черпать","Скамья","Жетоны"][i]
		a.node.mesh=Art.new().model(i,n,side)
		if i<3:
			for child in a.kids:child.queue_free()
			a.kids.clear()
			var total:=0
			if i==2 and side>=0:total=2-side
			elif i==0 and n!=4:total=2
			elif i==1 and n!=2 and side<0:total=1
			for h in total:
				var child:=MeshInstance3D.new()
				child.mesh=Art.new().pupil(h)
				child.material_override=a.node.material_override
				child.cast_shadow=a.node.cast_shadow
				child.position=Vector3((h-.5)*.82,0.,.28)
				a.node.add_child(child)
				a.kids.append(child)
		elif i==4:
			a.title="Лей справа" if n==1 else "Взять пару" if n==2 else "Скамья"
			if not a.has("ladle"):
				for part in ["ladle","porridge"]:
					var model:=MeshInstance3D.new()
					model.mesh=Art.new().pour(part=="ladle")
					model.material_override=a.node.material_override
					model.cast_shadow=a.node.cast_shadow
					a.node.add_child(model)
					a[part]=model
			a.ladle.visible=n==1
			a.ladle.position=Vector3(.53,1.06,-.42)
			a.porridge.visible=n==1 or side==0
			a.porridge.position=Vector3(.53,.67 if side==0 else .55,-.42)

# Follow the real walkable corridor. A child behind a corner uses the same
# navigation grid as the hero, and cannot cut through a house or a fence.
static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	if s.tracing:
		if stage(s,TRACE)!=1 or not l.sites.has(SITES[4]):return
		var bowl:Dictionary=l.sites[SITES[4]]
		var offset:Vector2=l._pos()-bowl.pos
		var tilt:=clampf((offset.x-.17)*2.4,0.,1.) if offset.length()<1.15 else 0.
		bowl.age=clampf(bowl.age+tilt*dt,0.,1.)
		bowl.ladle.rotation.z=-tilt*1.15
		bowl.porridge.position.y=.55+.12*bowl.age
		bowl.ready=bowl.age>=1. and offset.length()<.32
		bowl.title=("Подать" if bowl.ready else "В центр") if bowl.age>=1. else "Каша %d%%"%int(bowl.age*100.)
		return
	if not l.sites.has_all(SITES.slice(0,3)):return
	var n:=stage(s)
	var a:Dictionary=l.sites[SITES[1]]
	if n==3:
		var delta:Vector2=l._pos()-a.pos
		a.ready=delta.distance_to(Vector2.LEFT*.61)<.33
		a.title="Подбить" if a.ready else "К колесу"
		return
	if n not in [2,4]:return
	var banner:Dictionary=l.sites[SITES[2]]
	a=l.sites[SITES[int(n==4)]]
	var lead:Vector2=l._pos()
	var arrived:=0
	a.age+=dt
	for child in a.kids:
		var p:Vector2=a.pos+l.g.xz(child.position)
		var gap:=lead.distance_to(p)
		if gap>.69:
			var delta:Vector2=l.nav.towards(p,lead,.205)*minf(3.84*dt,gap-.69)
			p=l.nav.slide(p,delta,.185)
			var q:Vector2=p-a.pos
			child.position=Vector3(q.x,absf(sin(a.age*10.))*.063,q.y)
			child.rotation.y=atan2(delta.x,delta.y)
		else:child.position.y=0.
		if p.distance_to(banner.pos)<2.34 and l.clear_path(p,banner.pos,.08):arrived+=1
		lead=p
	banner.ready=arrived==a.kids.size() and arrived>0
	banner.title="В строй" if banner.ready else "Дошли %d/%d"%[arrived,a.kids.size()]

static func advance(l,n:int):
	var s=l.g.saga
	s.witness.progress[job(s)]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func listen(l)->bool:
	if not l.active or l.region!=REGION or l.kind!="city" or not l.near("companion") or l.visitor!="Бомба":return false
	var s=l.g.saga
	if not live(s) or s.tracing:return false
	if not stage(s):advance(l,1)
	else:l.g.note(hint(s),6.)
	l.g.trail.speech.say(l.g.trail,hint(s),"Бомба")
	return true

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=job(s)
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	if k==KEY:s.signal_event("meet",REGION,"Бомба")
	else:s.signal_event("room",REGION,"house")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Бомба")
	l.g.save_game()
	if s.ready():s.open()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.danger() or l.g.hp<=0.:return
	if l.kind!=("city" if i<3 else "house"):return
	var s=l.g.saga
	var k:=KEY if i<3 else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	if i in [0,1] and n==1:advance(l,2+i)
	elif i==1 and n==3 and a.ready:advance(l,4)
	elif i==2 and n in [2,4] and a.ready:finish_job(l,int(n==4))
	elif i==3 and not n:advance(l,1)
	elif i==4 and n==1 and a.ready:finish_job(l,0)
	elif i==4 and n==1:l.g.note("Налей полную миску справа, выпрямись в центре.",5.)
	elif i==5 and not n:advance(l,2)
	elif i==4 and n==2:
		if d.x<-.32:advance(l,3)
		else:l.g.note("Две зарубки на левом жетоне.",5.)
	elif i==5 and n==3 and d.x>.31:finish_job(l,1)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func pupil(h:int)->Mesh:
		var cloth:=ROSE if not h else Color("b94f39")
		for d:float in S:
			rod(X*.105*d+U*.4,X*.12*d+U*.08,.075,SOOT,CLOTH)
			box(.12*d,.073,.04,.17,.14,.24,BEAM,WOOD)
			rod(X*.17*d+U*.65,X*.26*d+U*.39,.064,cloth,CLOTH)
		band(0.,0.,.34,.21,.4,cloth,CLOTH)
		band(0.,0.,.44,.22,.055,OAK,WOOD)
		stone(U*.85,Vector3(.174,.2,.18),Color("f1b487"),CLOTH,10,0.)
		band(0.,0.,.94,.206,.105,cloth,CLOTH)
		jewel(0.,1.085,0.,.065,IVORY,CLOTH)
		for d:float in S:jewel(.066*d,.86,.167,.023,SOOT,CLOTH)
		return finish()

	func pour(ladle:bool)->Mesh:
		if ladle:
			rod(-X*.05,-X*.53+U*.38,.04,OAK,WOOD)
			ring(0.,0.,0.,.12,.12,.18,IRON,METAL)
			band(0.,0.,.11,.169,.025,FIRE,CLOTH)
		else:band(0.,0.,0.,.136,.019,FIRE,CLOTH)
		return finish()

	func model(i:int,n:int,side:int)->Mesh:
		match i:
			0:
				band(0.,-.32,.01,.6,.025,BRASS,METAL)
			1:
				box(0.,.67,-.38,1.16,.35,.67,OAK,WOOD)
				for d:float in S:
					box(.45*d,.35,-.37,.16,.6,.45,IRON,METAL)
				if n==3 or side==1:box(-.62,.06,0.,.29,.12,.37,BRASS,METAL)
			2:
				rod(-Z*.45,U*2.25-Z*.45,.043,BEAM,WOOD)
				box(.33,1.88,-.45,.61,.56,.055,ROSE,CLOTH)
				box(.33,1.87,-.415,.11,.43,.04,BRASS,METAL)
				for d:float in S:rod(X*.66*d-Z*.44,X*.66*d+U*1.61-Z*.44,.038,IRON,METAL)
			3:
				band(0.,-.34,.02,.3,.49,IRON,METAL)
				band(0.,-.34,.49,.29,.05,FIRE,CLOTH)
				rod(U*.51-Z*.31,X*.42+U*.92,.034,BEAM,WOOD)
			4:
				box(0.,.45,-.42,1.42,.15,.41,OAK,WOOD)
				for d:float in S:box(.59*d,.23,-.42,.12,.46,.28,BEAM,WOOD)
				if side==0 or n==1:
					ring(.53,-.42,.52,.13,.66,.21,IRON,METAL)
					ring(.53,-.42,.654,.21,.679,.155,BRASS,METAL)
			5:
				box(0.,.26,-.36,1.36,.52,.57,BEAM,WOOD)
		if i in [4,5] and n!=1 and side!=0:
			for d:float in S:
				band(.46*d,-.35,.54,.17,.04,BRASS,METAL)
				for j in (2 if d==(1. if i==5 else -1.) else 1):
					box(.46*d+j*.062-.032,.58,-.36,.026,.03,.16,SOOT,METAL)
		return finish()
