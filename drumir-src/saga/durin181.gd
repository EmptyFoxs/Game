extends RefCounted

const ID:=181
const REGION:=22
const KEY:=724
const TRACE:=725
const SITES:=["durin181_cart","durin181_locker","durin181_press","durin181_seal"]
const AFTER:=[
	"Котлы на пристани полны. В муке нашёлся заказ на скобы для Бэрримора.",
	"Ворота сняты с петель. У скоб лежит накладная Бэрримора на десять рам."
]
const SIGNS:=[
	"Слепок получил хранитель семьи. Носильщики помогают катить зерно.",
	"На замке осталась риска от ключа. Теперь видно, как повернуть засов."
]
static func valid(k:int,n:int)->bool:
	return k==KEY and n>=0 and n<=6 or k==TRACE and n>=0 and n<=4

static func job(s)->int:return TRACE if s.tracing else KEY
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func live(s)->bool:
	return s.active and s.current()==ID and not s.receipt and not s.oath and not s.scout and not s.ready() and not s.witness.history.has(job(s))

static func in_room(l)->bool:
	return l.active and l.region==REGION and l.kind in ["city","forge"] and l.sites.has("exit")

# The key's teeth correspond to the network or the independent route in 180.
static func depth(s)->int:
	return 3+int(s.witness.history.get(720)==[REGION,"forge",1])

static func route(l)->String:
	var s=l.g.saga
	if not l.active or l.region!=REGION or not live(s):return ""
	if s.tracing:
		if l.kind=="city":return "forge"
		if l.kind!="forge":return "exit"
		var t:=stage(s,TRACE)
		return SITES[2 if t==0 or t==depth(s) else 3]
	if l.kind!="city":return "exit"
	if not stage(s):return "merchant1"
	return SITES[int(stage(s)>=5)]

static func hint(s)->String:
	if s.tracing:
		var t:=stage(s,TRACE)
		if not t:return "Слева разогрей воск для слепка. Или подбери бородку ключа у замка справа."
		if t==1:return "Воск податлив. Прижми его к ключу справа и передай слепок хранителю."
		if t==depth(s):return "Зубцы на одной высоте. Сверь бородку в тисках слева."
		return "Зубец %d, нужен %d. Передвинь бородку у замка. После третьего снова первый."%[t-1,depth(s)-1]
	return [
		"На Верфях медников разыщи торговца. Дурин оставил ему два ключа.",
		"Открой житницу у тележки или подними груз у решётки арсенала.",
		"Зайди за тележку с юга. Толкай её на север по полозьям к золотой планке.",
		"Ещё немного на север. Иди позади тележки вдоль полозьев.",
		"Упор поймал колёса. Высыпь зерно в котлы.",
		"Поймай груз у золотой черты. Нажми «Снять засов», пока пружина не ушла вниз.",
		"Засов больше не держит. Сними ворота с петель."
	][stage(s)]

static func begin(l)->bool:
	if not in_room(l) or l.kind!="city" or not l.near("merchant1") or l.g.hp<=0.:return false
	var s=l.g.saga
	if not live(s) or s.tracing or stage(s):return false
	change(l,1)
	l.g.trail.speech.say(l.g.trail,"Дурин просил не звенеть казной. Вот ключи от житницы и арсенала. Выбирай сам.","Торговец")
	return true

static func spot(l,i:int)->Vector2:
	if i>=2:return [Vector2(-2.74,1.84),Vector2(2.73,.51)][i-2]
	# Keep the whole runway free, including room to get behind the cart.
	var aim:=Vector2(8.,5.) if i else Vector2(-7.,6.)
	var best:=Vector2.INF
	var score:=INF
	for r:float in [4.,7.,10.,13.,16.,19.,22.]:
		for a in 32:
			var p:Vector2=l.data.start+Vector2.RIGHT.rotated(TAU*a/32.)*r
			if p.distance_squared_to(aim)>=score:continue
			var start:=p if i else p+Vector2.DOWN*1.5
			var end:=p if i else p+Vector2.UP*3.65
			if not l.clear_path(start,end,.79):continue
			var clear:=true
			for k in l.sites:
				if k.begins_with("guard") or k.begins_with("citizen") or k.begins_with("neighbor_") or k=="merchant1":continue
				var other:Vector2=l.sites[k].pos
				var nearest:Vector2=p if i else Geometry2D.get_closest_point_to_segment(other,start,end)
				if nearest.distance_to(other)<2.45:
					clear=false
					break
			if not clear or l.nav.plan(l.data.start,p).is_empty():continue
			best=p
			score=p.distance_squared_to(aim)
	return best

static func label(i:int,n:int,side:int)->String:
	if side>=0:return ["Житница","Арсенал","Родовая печать","Личинка замка"][i]
	match i:
		0:return "Высыпать зерно" if n==4 else ("Толкать на север" if n in [2,3] else "Открыть житницу")
		1:return "Снять ворота" if n==6 else ("Ждать груза" if n==5 else "Поднять груз")
		2:return "Сверить ключ" if n>=2 else "Разогреть воск"
		_:return "Снять слепок" if n==1 else ("Зубец · %d"%(n-1) if n>=2 else "Подогнать ключ")

static func install(l):
	if not in_room(l):return
	var s=l.g.saga
	var k:=TRACE if l.kind=="forge" else KEY
	var side:int=s.witness.history.get(k,[REGION,l.kind,-1])[2]
	if side<0 and (s.current()!=ID or not s.active or s.receipt or s.oath):return
	var n:=stage(s,k)
	for j in 2:
		var i:=j+2 if k==TRACE else j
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
			l.sites[key]={"key":key,"node":node,"pos":p,"origin":p,"state":-1,"lit":false,"phase":0.}
			if i==0:
				var rails:=MeshInstance3D.new()
				node.add_child(rails)
				rails.material_override=node.material_override
				rails.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				l.sites[key].rails=rails
			if i<=1:
				var part:=MeshInstance3D.new()
				node.add_child(part)
				part.material_override=node.material_override
				part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				l.sites[key].part=part
		var item:Dictionary=l.sites[key]
		var state:=n+10*(side+1)
		if item.state==state:continue
		item.state=state
		item.title=label(i,n,side)
		if i==0:item.rails.mesh=Art.new().build(i,n,side)
		else:item.node.mesh=Art.new().build(i,n,side)
		if i==0:
			item.last=l._pos()
			item.latch=.15 if n==3 else 0.
			item.part.mesh=Art.new().cart(side==0)
			item.phase=2.4 if n==4 or side==0 else (1.2 if n==3 else 0.)
			cart(item)
		if i==1:
			item.part.mesh=Art.new().weight()
			item.part.visible=side!=1 and n!=6
			item.part.position=Vector3(.63,1.62,.15)
			item.phase=0.
			item.lit=false

static func cart(item:Dictionary):
	item.node.position.z=item.origin.y-item.phase
	item.rails.position.z=item.phase
	item.pos=item.origin+Vector2.UP*item.phase

static func change(l,n:int):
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
	if k==TRACE:s.signal_event("room",REGION,"forge")
	else:s.signal_event("meet",REGION,s.speaker())
	install(l)
	var line:String=SIGNS[side] if k==TRACE else AFTER[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Дурин")
	l.g.save_game()
	if s.ready():s.open()

static func tick(l,dt:float):
	if not in_room(l) or l.kind!="city" or not l.sites.has(SITES[0]):return
	var s=l.g.saga
	if not live(s) or s.tracing or l.g.hp<=0. or l.g.page!="":return
	var n:=stage(s)
	if n in [2,3]:
		var c:Dictionary=l.sites[SITES[0]]
		var p:Vector2=l._pos()
		var step:Vector2=p-c.last
		c.last=p
		if c.latch>0.:
			c.latch-=dt
			return
		var behind:Vector2=p-c.pos
		if absf(behind.x)>.69 or behind.y<.03 or behind.y>1.28 or step.y>=0. or step.length()>.47:return
		c.phase-=step.y*(1.25 if s.witness.history.get(TRACE)==[REGION,"forge",0] else 1.)
		cart(c)
		if c.phase>=1.2*(n-1):
			l.g.sound.play("heavy")
			change(l,n+1)
	elif n==5 and l.sites.has(SITES[1]):
		var lever:Dictionary=l.sites[SITES[1]]
		lever.phase+=dt
		var drop:=cos(float(lever.phase)*2.32)
		lever.part.position.y=1.04+.60*drop
		var marked:bool=s.witness.history.get(TRACE)==[REGION,"forge",1]
		var aligned:=absf(drop)<(.71 if marked else .44)
		if aligned!=lever.lit:
			lever.lit=aligned
			lever.title="Снять засов" if aligned else "Ждать груза"
			if aligned and l.near(SITES[1]):l.g.sound.play("rune")

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not in_room(l) or not l.near(key) or l.g.hp<=0. or (i>=2)!=(l.kind=="forge"):return
	var s=l.g.saga
	var k:=KEY if i<2 else TRACE
	if s.witness.history.has(k):
		var side:int=s.witness.history[k][2]
		l.g.note(SIGNS[side] if k==TRACE else AFTER[side],6.)
		return
	if not live(s) or job(s)!=k:return
	var n:=stage(s,k)
	if k==TRACE:
		if i==2 and n==depth(s):finish_job(l,1)
		elif i==2 and n<=1:change(l,1)
		elif i==3 and n==1:finish_job(l,0)
		elif i==3:change(l,2 if n==4 or not n else n+1)
		else:l.g.note(hint(s),5.)
		return
	if i==0 and n==4:finish_job(l,0)
	elif i==0 and n in [1,5]:change(l,2)
	elif i==1 and n==6:finish_job(l,1)
	elif i==1 and n in [1,2,3]:change(l,5)
	elif i==1 and n==5 and l.sites[key].lit:change(l,6)
	else:l.g.note(hint(s),5.)

class Art extends "res://craft24/geometry.gd":
	func cart(empty:bool)->Mesh:
		rng.seed=1815
		for d:float in S:
			box(d*.41,.61,0.,.08,.36,.98,OAK,WOOD)
			box(0.,.58,d*.45,.82,.29,.08,BEAM,WOOD)
			for e:float in S:
				var a:=X*.45*d+Z*.32*e+U*.25
				rod(a-X*.06,a+X*.06,.23,BRONZE,METAL,10)
				rod(a-X*.08,a+X*.08,.08,BRASS,METAL,8)
			rod(X*.31*d+Z*.39+U*.42,X*.31*d+Z*.93+U*.65,.042,OAK,WOOD,6)
			if not empty:
				stone(Vector3(.15*d,.88,.13*d),Vector3(.22,.32,.27),IVORY,CLOTH,9)
				band(.15*d,.13*d,1.13,.10,.06,BRASS)
		box(0.,.45,0.,.84,.1,.94,OAK,WOOD)
		return finish()

	func weight()->Mesh:
		rng.seed=1816
		band(0.,0.,-.14,.18,.28,BRONZE,METAL,8)
		band(0.,0.,-.033,.19,.066,FIRE,LIGHT,8)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=1810+i
		if i==0:
			for d in 7:box(0.,.035,-.5*d,1.12,.07,.13,BEAM,WOOD)
			for d:float in S:box(d*.46,.094,-1.46,.07,.05,3.45,IRON,METAL)
			box(0.,.16,-2.96,1.22,.22,.17,BRASS,METAL)
			if side==0:
				for d:float in S:
					ring(.44*d,-3.35,.03,.3,.75,.39,IRON,METAL)
					band(.44*d,-3.35,.73,.33,.027,FIRE,LIGHT)
					rod(X*.44*d-Z*3.35+U*.67,X*.36*d-Z*3.18+U*1.21,.032,OAK,WOOD)
				flag(.73,1.67,-3.04,.49,.33,IVORY)
		elif i==1:
			for d:float in S:box(.57*d,.94,0.,.15,1.88,.2,BEAM,WOOD)
			box(0.,1.88,0.,1.58,.21,.25,OAK,WOOD)
			if side!=1:
				for j in 5:box((j-2)*.2,.85,.0,.075,1.7,.1,IRON,METAL)
				box(-.58 if n==6 else 0.,1.04,.14,1.2,.12,.07,BRASS,METAL)
				box(.63,.99,.13,.042,1.88,.042,IRON,METAL)
			else:
				for j in 4:box((j-1.5)*.24,.12,.16,.13,.14,1.25,IRON,METAL)
				for j in 3:
					for d:float in S:box(.18*d,.3+j*.08,0.,.07,.09,.4,BRASS,METAL)
					box(0.,.3+j*.08,.19,.42,.09,.06,BRASS,METAL)
				box(0.,.58,-.36,.57,.04,.4,IVORY,CLOTH)
		else:
			box(0.,.36,0.,.75,.72,.75,BEAM,WOOD)
			box(0.,.76,0.,1.17,.13,.9,OAK,WOOD)
			if i==2:
				band(0.,0.,.82,.38,.18,BRONZE,METAL)
				band(0.,0.,1.,.31,.042,FIRE if n==1 else ROSE,LIGHT if n==1 else CLOTH)
				if side==0:flag(.36,1.59,.28,.42,.28,IVORY)
			else:
				box(.08,1.1,0.,.86,.54,.37,IRON,METAL)
				rod(-X*.63+U*1.4,X*.46+U*1.4,.055,BRASS,METAL,8)
				for j in 3:
					var lit:bool=n-2==j or side==1
					box((j-1)*.26,1.18,.22,.14,.15+j*.08,.1,FIRE if lit else BRONZE,LIGHT if lit else METAL)
		return finish()
