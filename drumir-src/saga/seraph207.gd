extends RefCounted

const ID:=207
const REGION:=30
const KEY:=828
const TRACE:=829
const SITES:=["seraph207_gate","seraph207_stone","seraph207_spire","seraph207_white","seraph207_gold"]
const AFTER:=[
	"Последние семьи прошли. Створ закрыт, на скобе два платка.",
	"Лаит пронёс Камень под крылом. У постамента стоит стража."
]
const SIGNS:=[
	"Целители подхватили раненых. Створ держать легче.",
	"Оба отряда готовы. Дозор дольше держит тень над Камнем."
]
const PLATES:=[Vector2(-1.22,.35),Vector2(1.22,.35)]
const MIRROR:=Vector2(-1.2,.12)

# The gate saves the last group safely across, never a partly held pedal.
# The two quills are independent bits, so either camp can be visited first.
static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=4) or (k==TRACE and n<=3))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:
	return applies(s) and s.active and not s.receipt and not s.ready() and result(s,TRACE if s.tracing else KEY)<0

static func hint(s)->String:
	if s.tracing:return [
		"Синяя плита — знак целителям. Или собери два пера дозора.",
		"Забери золотое перо у второго отряда.",
		"Забери белое перо у первого отряда.",
		"Отнеси оба пера дозора на шпиль."
	][stage(s,TRACE)]
	return [
		"Открой створ для отставших или укрой Камень под крылом.",
		"Стой на левой золотой плите, пока не пройдут раненые.",
		"Теперь держи правую плиту до выхода семей.",
		"Все прошли. Задвинь засов на створе.",
		"Когда тень крыла накроет Камень, нажми «Укрыть»."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION or not l.active:return ""
	if l.kind!="city":return "exit"
	if s.tracing:return SITES[[2,4,3,2][stage(s,TRACE)]]
	return SITES[int(stage(s)==4)]

static func title(i:int,n:int,side:int)->String:
	match i:
		0:
			if side>=0:return "Закрытый створ" if side==0 else "Пост стражи"
			return ["Открыть створ","Левая плита","Правая плита","Задвинуть засов","Открыть створ"][n]
		1:return "Камень Душ" if side>=0 else "Ждать тени" if n==4 else "Седьмое крыло"
		2:
			if side>=0:return "Лазарет" if side==0 else "Знамя дозора"
			return "Передать перья" if n==3 else "Знак целителям"
		_:return "Пост дозора" if side>=0 or n&(i-2) else "Белое перо" if i==3 else "Золотое перо"

static func part(node,mesh:Mesh)->MeshInstance3D:
	var child:=MeshInstance3D.new()
	child.mesh=mesh
	child.material_override=node.material_override
	child.cast_shadow=node.cast_shadow
	node.add_child(child)
	return child

static func install(l):
	if not l.active or l.region!=REGION or l.kind!="city" or not l.sites.has("exit"):return
	var s=l.g.saga
	# Reserve both routes in the same order, including after a DR34 transfer.
	for i in SITES.size():
		var k:=KEY if i<2 else TRACE
		var n:=stage(s,k)
		var side:=result(s,k)
		var key:String=SITES[i]
		if side<0 and not (applies(s) and s.active and not s.receipt):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=s.witness.Ribbon190.place(l,[4,2,5,1,3][i])
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.position=Vector3(p.x,0.,p.y)
			node.name=key
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
		var it:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if it.state==mark:continue
		it.state=mark
		it.title=title(i,n,side)
		it.node.mesh=Art.new().build(i,n,side)
		it.age=0.
		if i==0:
			if not it.has("group"):it.group=part(it.node,null)
			it.group.visible=n in [1,2]
			if it.group.visible:
				it.group.mesh=Art.new().travelers(n)
				it.group.position=Vector3(0.,0.,-1.12)
		if i==1:
			if not it.has("wing"):it.wing=part(it.node,Art.new().wing())
			it.wing.position.x=0. if side==1 else .99
			it.hit=false

static func change(l,n:int):
	var s=l.g.saga
	s.witness.progress[TRACE if s.tracing else KEY]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=TRACE if s.tracing else KEY
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	if k==KEY:s.signal_event("meet",REGION,"Серафим")
	else:s.signal_event("landmark",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Серафим")
	l.g.save_game()
	if s.ready():s.open()

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.kind!="city" or l.g.page!="" or l.g.hp<=0.:return
	var s=l.g.saga
	if not live(s) or s.tracing:return
	var n:=stage(s)
	if n in [1,2] and l.sites.has(SITES[0]):
		var gate:Dictionary=l.sites[SITES[0]]
		var held:bool=l._pos().distance_to(gate.pos+PLATES[n-1])<.54
		var duration:=1.3 if result(s,TRACE)==0 else 2.25
		gate.age=clampf(gate.age+(dt if held else -2.*dt),0.,duration)
		gate.group.position.z=lerpf(-1.12,1.38,gate.age/duration)
		gate.title="Держи · %d%%"%int(100.*gate.age/duration) if held else title(0,n,-1)
		if gate.age>=duration:
			l.g.sound.play("reply")
			change(l,n+1)
	elif n==4 and l.sites.has(SITES[1]):
		var it:Dictionary=l.sites[SITES[1]]
		it.age=fmod(it.age+dt,5.6)
		it.wing.position.x=.99*cos(TAU*it.age/5.6)
		it.hit=absf(it.wing.position.x)<(.69 if result(s,TRACE)==1 else .48)
		it.title="Укрыть!" if it.hit else "Ждать тени"

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or l.kind!="city" or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var k:=KEY if i<2 else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s):return
	if s.tracing!=(k==TRACE):
		l.g.note("Открой след в книге." if k==TRACE else "Вернись из следа к поручению.",5.)
		return
	var n:=stage(s,k)
	match i:
		0:
			if n in [0,4]:change(l,1)
			elif n==3:finish_job(l,0)
			else:l.g.note(hint(s),5.)
		1:
			if n==4:
				if l.sites[key].hit:finish_job(l,1)
				else:l.g.note("Камень ещё на свету. Дождись тени крыла.",5.)
			elif n in [0,1]:change(l,4)
			else:l.g.note(hint(s),5.)
		2:
			if n==3:finish_job(l,1)
			elif l._pos().distance_to(l.sites[key].pos+MIRROR)<.54:finish_job(l,0)
			else:l.g.note(hint(s),6.)
		_:change(l,n|(i-2))

class Art extends "res://craft24/geometry.gd":
	func feather(base:Vector3,tip:Vector3,col:Color):
		var axis:=tip-base
		var cross:=Vector3(-axis.y,axis.x,0.)*.115
		rod(base,tip,.027,BRASS,METAL)
		for d:float in S:
			var p:=base+axis*.44+cross*d
			face([base+axis*.13,p,tip],col,CLOTH)
			for j in 3:
				var a:=base+axis*(.21+.17*j)
				rod(a+Z*.018,a+cross*d*.78+axis*.19+Z*.018,.012,IVORY,CLOTH)

	func wing()->Mesh:
		for j in 7:
			var a:=float(j-3)*.16
			feather(Vector3(.04,1.83,-.26),Vector3(sin(a)*1.63,1.83+cos(a)*1.18,-.34),SNOW if j!=3 else BRASS)
		# A second projection is visible even with real-time shadows disabled.
		stone(U*.056-Z*.26,Vector3(.61,.025,.45),SOOT,STONE,12)
		return finish()

	func travelers(n:int)->Mesh:
		rng.seed=207+n
		for d:float in S:
			var small:=n==2 and d>0
			var previous:=start(X*d*.33,-.13*d,.69 if small else 1.)
			var coat:=ROSE if n==1 else WATER_BLUE
			var hood:=OAK if small else SOOT
			var skin:=Color("edb58a")
			ring(0.,0.,.22,.214,.95,.142,coat,CLOTH)
			band(0.,0.,.57,.192,.076,BEAM,WOOD)
			box(0.,.61,.197,.073,.066,.022,BRASS,METAL)
			stone(U*1.058,Vector3(.175,.202,.194),skin,CLOTH,10)
			stone(U*1.157-Z*.04,Vector3(.186,.144,.201),hood,CLOTH,10)
			for f:float in S:
				rod(X*.087*f+U*.33,X*.11*f+U*.085+Z*.058*f,.069,IRON,CLOTH,7)
				box(.11*f,.073,.064*f+.038,.144,.112,.206,SOOT,WOOD)
				var hand:=X*f*.249+U*.632+Z*.173
				rod(X*f*.147+U*.845,hand,.077,coat,CLOTH,7)
				stone(hand,Vector3(.071,.078,.067),skin,CLOTH,7)
				box(.068*f,1.08,.173,.03,.041,.026,SOOT,WOOD)
			if n==1:
				band(0.,0.,1.105,.196,.093,IVORY,CLOTH)
				rod(X*d*.27+Z*.21,X*d*.248+U*.723+Z*.161,.032,OAK,WOOD)
			else:
				band(0.,0.,.864,.196,.097,BRASS,CLOTH)
			frame=previous
		return finish()

	func badge(care:bool):
		# The city cuts away tall props near the camera. Echo the outcome in
		# enamel at foot level, still legible when the spire is transparent.
		band(0.,0.,.018,.594,.085,BRASS,METAL,16)
		band(0.,0.,.105,.511,.024,WATER_BLUE if care else SOOT,CLOTH,16)
		if care:
			box(0.,.149,0.,.19,.032,.77,SNOW,CLOTH)
			box(0.,.153,0.,.77,.032,.19,SNOW,CLOTH)
		else:
			for d:float in S:
				var col:=SNOW if d<0 else BRASS
				var p:=X*d*.1+Z*.316+U*.16
				rod(p,p-Z*.551+X*d*.167,.052,col,METAL)
				for j in 3:
					var a:=p-Z*j*.126+X*d*j*.039
					rod(a,a-Z*.112+X*d*.144,.039,col,METAL)

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=2070+i
		match i:
			0:
				for d:float in S:
					box(d*.91,1.12,-.52,.29,2.24,.46,IRON,METAL)
					jewel(d*.91,2.32,-.52,.19,BRASS)
					var on:=n==(1 if d<0 else 2)
					band(d*1.22,.35,.02,.51,.095,BRASS if on else IRON,METAL)
					band(d*1.22,.35,.116,.419,.024,BRONZE if on else SOOT,METAL)
					for j in (1 if d<0 else 2):
						box(d*1.22+(.16*j-.08 if d>0 else 0.),.151,.35,.076,.018,.451,BRASS if on else IRON,METAL)
					for y in [.18,1.82]:
						box(.91*d,y,-.52,.35,.125,.51,BRONZE,METAL)
					if side==0:
						box(d*.389,.95,-.51,.77,1.9,.16,BEAM,WOOD)
						box(0.,1.,-.39,1.96,.18,.13,BRONZE,METAL)
						box(d*.47,.8,-.28,.24,.53,.09,ROSE if d<0 else WATER_BLUE,CLOTH)
					elif side==1:rod(X*d*.98+Z*.12,X*d*.98+Z*.12+U*1.98,.045,BRASS,METAL)
				box(0.,2.12,-.52,2.08,.17,.41,BRONZE,METAL)
			1:
				band(0.,-.26,.08,.39,.59,IRON,METAL)
				jewel(0.,.98,-.26,.34,WATER_BLUE if side==1 else ROSE)
				if side==1:
					band(0.,-.26,.284,.413,.141,WATER_BLUE,GLASS)
					for d:float in S:
						band(.65*d,0.,.03,.22,1.,IRON,METAL)
						stone(X*.65*d+U*.5+Z*.195,Vector3(.254,.378,.092),BRONZE,METAL,9)
						jewel(.65*d,.474,.289,.119,BRASS)
						rod(X*.945*d,X*.945*d+U*1.65,.031,BEAM,WOOD)
						jewel(.945*d,1.68,0.,.12,IRON)
						jewel(.65*d,1.2,0.,.23,BRASS)
						box(.65*d,1.18,.17,.34,.073,.08,SOOT,WOOD)
			2:
				band(0.,-.35,0.,.18,2.51,BRONZE,METAL)
				jewel(0.,2.61,-.35,.23,IVORY)
				if side>=0:
					var previous:=start(X*.87+Z*.15)
					badge(side==0)
					frame=previous
				if side==0:
					box(0.,1.78,-.18,1.23,.91,.07,SNOW,CLOTH)
					for d in 2:box(0.,1.78,-.11,.17 if d else .61,.61 if d else .17,.06,WATER_BLUE,CLOTH)
				else:
					if side<0 and n<3:
						band(-1.2,.12,.02,.53,.091,WATER_BLUE,CLOTH)
						box(-1.2,.142,.12,.17,.034,.71,SNOW,CLOTH)
						box(-1.2,.146,.12,.71,.034,.17,SNOW,CLOTH)
					for d:float in S:
						if side==1 or n&(1 if d<0 else 2):
							feather(U*1.21-Z*.22,U*2.19+X*d*.84-Z*.2,SNOW if d<0 else BRASS)
			_:
				band(0.,-.36,0.,.35,.73,BEAM,WOOD)
				band(0.,-.36,.73,.4,.11,BRONZE,METAL)
				if side<0 and not (n&(i-2)):feather(U*.83-Z*.36,U*1.94+X*.45-Z*.36,SNOW if i==3 else BRASS)
		return finish()
