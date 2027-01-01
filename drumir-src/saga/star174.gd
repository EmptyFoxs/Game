extends RefCounted

# Tower, reef and survey rack in the public square. The two sightings
# survive in either order. An oar measures the distance actually walked.
const ID:=174
const REGION:=21
const KEY:=696
const TRACE:=697
const SITES:=["star174_tower","star174_reef","star174_oar"]
const AFTER:=[
	"На карте красная звезда. Обе лодки прошли между башней и рифом.",
	"Шесть зарубок до обломка. Ещё три до рифа. Мель нанесена на карту."
]
const SIGNS:=[
	"Сеть натянута между лодками. Пловцы держатся за поплавки.",
	"Лоцман выставил в створе буй. Водоворот остался за кормой."
]
const OAR:=4
const SIX:=10

static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func valid(k:int,n:int)->bool:
	return (k==KEY and n>=0 and n<=SIX) or (k==TRACE and n>=0 and n<=4)

static func live(s)->bool:
	return s.active and s.current()==ID and not s.receipt and not s.oath and not s.scout and not s.ready() and not s.witness.history.has(TRACE if s.tracing else KEY)

static func in_room(l)->bool:
	return l.active and l.region==REGION and l.kind=="city" and l.sites.has("landmark")

static func begin(l):
	var s=l.g.saga
	if not stage(s,TRACE):s.witness.progress[TRACE]=1
	install(l)
	l.g.panel("")
	l.g.save_game()
	s.open()

static func hint(s)->String:
	if s.tracing:
		return [
			"Расспроси Стаса о течении между скалами.",
			"На башне возьми сеть или у рифа спусти поплавок.",
			"Закрепи второй край сети у рифа.",
			"Дождись у рифа, пока поплавок выйдет из воронки.",
			"На стойке вёсел закрепи буй для лоцмана."
		][stage(s,TRACE)]
	var n:=stage(s)
	if n==3 or n==SIX:return "Есть точка падения! Отметь её на карте у знака."
	if n>=OAR:return "Отмерено %d из 6 вёсел. Иди к карте у знака."%(n-OAR)
	if n==1:return "Башня нацелена. Теперь наведи визир у рифа."
	if n==2:return "Риф нацелен. Теперь наведи визир у башни."
	return "Совмести визиры башни и рифа. Или возьми весло."

static func route(l)->String:
	if not in_room(l) or not live(l.g.saga) or not l.sites.has_all(SITES):return ""
	var s=l.g.saga
	if s.tracing:
		var t:=stage(s,TRACE)
		return s.accounts.route(l) if not t else SITES[[0,0,1,1,2][t]]
	var n:=stage(s)
	if n>=3:return "landmark"
	return SITES[1 if n==1 else 0]

static func spot(l,i:int)->Vector2:
	var origin:Vector2=l.sites.landmark.pos
	var desired:Vector2=origin+[Vector2(-8,5),Vector2(9,4),Vector2(-5,-8)][i]
	var best:=Vector2.INF
	var score:=INF
	for radius:float in [4.,5.8,7.6,9.4,11.2]:
		for j in 20:
			var p:=origin+Vector2.RIGHT.rotated(TAU*j/20.)*radius
			var d:=p.distance_squared_to(desired)
			if d>=score or not l.valid(p,.76):continue
			var gap:=p.distance_squared_to(l.data.start)
			for k in l.sites:
				if k.begins_with("guard") or k.begins_with("citizen") or k.begins_with("neighbor_") or k=="merchant1":continue
				gap=minf(gap,p.distance_squared_to(l.sites[k].pos))
			if gap<6.25 or l.nav.plan(origin,p).is_empty():continue
			best=p
			score=d
	return best

static func install(l):
	if not in_room(l):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[REGION,"city",-1])[2]
	var trace:int=s.witness.history.get(TRACE,[REGION,"city",-1])[2]
	if side<0 and trace<0 and not live(s):return
	var n:=stage(s)
	var t:=stage(s,TRACE)
	var titles:=["Визир башни","Визир рифа","Взять весло"]
	if n>=OAR:titles[2]="Начать промер заново"
	if side>=0:titles=["Башня","Риф","Весло с зарубками"]
	if s.tracing and live(s):
		titles=["Взять сеть","Спустить поплавок","Стойка вёсел"]
		if t==2:titles[1]="Закрепить сеть"
		if t==3:titles[1]="Ждать у рифа"
		if t==4:
			titles[1]="Проверить поплавок"
			titles[2]="Поставить буй"
	for i in 3:
		var key:String=SITES[i]
		if not l.sites.has(key):
			var p:=spot(l,i)
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.material_override=l.streets._material._material
			l.root.add_child(node)
			l.sites[key]={"key":key,"node":node,"pos":p,"state":-1,"elapsed":0.}
		var item:Dictionary=l.sites[key]
		item.title=titles[i]
		var state:=n+16*t+128*(1+side)+512*(1+trace)
		if item.state==state:continue
		item.state=state
		item.node.mesh=Art.new().build(i,n,t,side,trace)
		if i<2 and ((n<OAR and n&(1<<i)) or side==0):
			var v:Vector2=l.sites.landmark.pos-item.pos
			item.node.rotation.y=atan2(v.x,v.y)
		else:item.node.rotation.y=0.

static func tell(l,msg:String):
	l.g.note(msg,6.)
	l.g.trail.speech.say(l.g.trail,msg,"Стас")

static func tick(l,dt:float):
	if not in_room(l) or not l.sites.has_all(SITES):return
	var s=l.g.saga
	if not live(s) or l.g.hp<=0.:return
	if s.tracing:
		if stage(s,TRACE)!=3:return
		var reef:Dictionary=l.sites[SITES[1]]
		if not l.near(SITES[1]):
			reef.elapsed=0.
			return
		reef.elapsed+=dt
		if reef.elapsed>=2.:
			s.witness.progress[TRACE]=4
			install(l)
			tell(l,hint(s))
			l.g.save_game()
		return
	var n:=stage(s)
	if n<OAR or n==SIX:return
	var rack:Dictionary=l.sites[SITES[2]]
	var p:Vector2=l._pos()
	var distance:=p.distance_to(rack.get("last",p))
	rack.last=p
	if distance>.8:return
	rack.elapsed+=distance
	if rack.elapsed<1.:return
	rack.elapsed-=1.
	s.witness.progress[KEY]=n+1
	install(l)
	l.g.note(hint(s),4.)
	if n+1==SIX:l.g.save_game()

static func finish(l,k:int,side:int):
	var s=l.g.saga
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,"city",side]
	if k==TRACE:s.signal_event("meet",REGION,s.speaker())
	else:s.signal_event("landmark",REGION,"")
	s.plaza.decorate(l)
	install(l)
	tell(l,SIGNS[side] if k==TRACE else AFTER[side])
	l.g.save_game()
	if s.ready():s.open()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not in_room(l) or not l.near(key) or l.g.hp<=0.:return
	var s=l.g.saga
	if not live(s):
		if i==1 and s.witness.history.has(TRACE):tell(l,SIGNS[s.witness.history[TRACE][2]])
		elif s.witness.history.has(KEY):tell(l,AFTER[s.witness.history[KEY][2]])
		return
	if s.tracing:
		var t:=stage(s,TRACE)
		if t==2 and i==1:
			finish(l,TRACE,0)
			return
		if t==4 and i==2:
			finish(l,TRACE,1)
			return
		if t and i==0:s.witness.progress[TRACE]=2
		if t==1 and i==1:
			l.sites[key].elapsed=0.
			s.witness.progress[TRACE]=3
	else:
		var n:=stage(s)
		if i==2:
			l.sites[key].last=l._pos()
			l.sites[key].elapsed=0.
			s.witness.progress[KEY]=OAR
		else:s.witness.progress[KEY]=(0 if n>=OAR else n)|(1<<i)
	install(l)
	tell(l,hint(s))
	l.g.save_game()

static func listen(l)->bool:
	if not in_room(l) or not l.near("landmark") or not live(l.g.saga) or l.g.saga.tracing:return false
	var s=l.g.saga
	var n:=stage(s)
	if n==3 or n==SIX:finish(l,KEY,int(n==SIX))
	else:tell(l,hint(s))
	return true

class Art extends "res://craft24/geometry.gd":
	func build(i:int,n:int,t:int,side:int,trace:int)->Mesh:
		rng.seed=1740+i
		if i<2:
			band(0.,0.,0.,.51,.24,STONE_GREY,STONE)
			band(0.,0.,.24,.23,1.03,BEAM,WOOD)
			band(0.,0.,1.13,.29,.13,BRASS,METAL)
			rod(U*1.4-Z*.47,U*1.4+Z*.53,.16,BRONZE,METAL,10,.23)
			rod(U*1.4+Z*.53,U*1.4+Z*.58,.198,FIRE if side==0 else WATER_BLUE,GLASS,10)
			if trace==0 or (t==2 and not i):
				for j in 6:
					var h:=.32+.13*j
					rod(Vector3(.3,h,-.48),Vector3(.3,h,.48),.023,IVORY,CLOTH)
					rod(Vector3(.3,.31,.16*j-.4),Vector3(.3,1.,.16*j-.4),.023,IVORY,CLOTH)
			if i and (t in [3,4] or trace==1):
				band(-.56,0.,0.,.25,.12,WATER_BLUE,WATER)
				band(-.56,0.,.12,.16,.3,ROSE,CLOTH)
				flag(-.56,.8,0.,.55,.36,IVORY)
		else:
			for d:float in S:box(d*.57,.43,0.,.13,.86,.64,OAK,WOOD)
			rod(X*-.74+U*.92,X*.86+U*.92,.09,BEAM,WOOD,8)
			box(.76,.92,0.,.62,.13,.36,OAK,WOOD)
			for j in (6 if side==1 else maxi(0,n-OAR)):
				box(-.59+.15*j,.92,0.,.06,.2,.2,IVORY,CLOTH)
			if trace==1:flag(-.56,1.54,0.,.63,.42,ROSE)
		return finish()
