extends RefCounted

# Velocities are in metres per second. A pose is chosen from the displacement
# left after collision response, never from the requested speed.
const FLYING:=["moth","owl","ray","drake","lantern","jelly","prism","shade"]
const HEAVY:=["tortoise","ember","bison","boar","treant","marsh"]
const QUICK:=["lynx","frost","mantis","scout","stalker","stag","cobra"]
const Crowd=preload("res://crowds21/flanks.gd")
const Ranges=preload("res://wild/packs/ranges.gd")

static func bind(g,f:Dictionary):
	var a:Dictionary=f.pack
	a.air=a.role in FLYING
	a.mass=1.64 if a.role in HEAVY else (.73 if a.role in QUICK else 1.)
	a.velocity=Vector2.ZERO
	a.sidestep=Vector2.ZERO
	a.slope=Vector2.ZERO
	a.sample=Vector2.INF
	a.footprint=.71 if a.mass>1. or a.role in ["weaver","sting"] else .49
	a.sight=0.
	a.rally=0.
	a.hesitate=0.
	if f.node.creature:
		f.node.creature.ground=g.wild.scenery.elevation
		f.node.creature.hover=a.air

# AI can add strafing velocity; it cannot bypass inertia or terrain on a
# second axis in the same frame. Scripted dashes retain their own timing.
static func suggest(g,f:Dictionary,dt:float,v:Vector2):
	if f.has("pack") and f.pack.has("velocity"):
		f.pack.sidestep+=v
	elif f.has("pack"):
		# Stand-alone encounter actors without a live pack driver.
		g.move_unit(f.node,v*dt)
	else:
		# A tactical sidestep joins the ordinary acceleration budget.
		# A second move_unit here would bypass braking and add speed.
		f.step21=f.get("step21",Vector2.ZERO)+v

static func stop(a:Dictionary):
	a.velocity=Vector2.ZERO
	a.sidestep=Vector2.ZERO

static func sense(g,f:Dictionary,p:Vector2):
	var a:Dictionary=f.pack
	if p.distance_squared_to(a.sample)>.065:
		a.sample=p
		a.slope=g.wild.scenery.slope(p).limit_length(.74)
	if f.node.creature:
		f.node.creature.grade=a.slope
	# The soft shadow rests tangent to the slope even for a flying foe.
	var shadow:Node3D=f.node.get_node_or_null("Contact")
	if shadow:
		var gradient:=Vector3(a.slope.x,0.,a.slope.y).rotated(Vector3.UP,-f.node.rotation.y)
		shadow.rotation=Vector3(-atan(gradient.z),0.,atan(gradient.x))

static func allowed(g,p:Vector2)->bool:
	var w=g.wild
	return w.inside(p) and w.data.land(p) and p.distance_squared_to(w.center(w.region(p)))>=w.packs.SAFE*w.packs.SAFE

static func _steer(g,f:Dictionary,p:Vector2,v:Vector2)->Vector2:
	var a:Dictionary=f.pack
	var desired:=v
	# Anticipate crossing trajectories instead of pushing already overlapping
	# actors apart. Heavy animals yield less than lighter ones.
	for other in g.foes:
		if other.dead or other.node==f.node or not other.has("pack"):continue
		var delta:Vector2=p-g.xz(other.node.position)
		if delta.length_squared()>6.25:continue
		var b:Dictionary=other.pack
		var radius:float=a.footprint+b.get("footprint",.62)+.085
		var relative:Vector2=v-b.get("velocity",Vector2.ZERO)
		var t:=clampf(-delta.dot(relative)/maxf(.001,relative.length_squared()),0.,.29)
		var offset:=delta+relative*t
		var depth:=radius-offset.length()
		if depth<=0.:continue
		var yield_to:float=b.get("mass",1.)/(a.mass+b.get("mass",1.))
		var apart:=offset.normalized() if offset.length_squared()>.016 else delta.normalized()
		if apart.dot(delta)<0.:apart=delta.normalized()
		desired+=apart*depth*4.6*yield_to
	if desired.length_squared()<.004:return Vector2.ZERO
	# Look ahead along the shore. Picking a tangent here prevents a pack
	# chasing a target on the far shore from continually walking into water.
	var ahead:=desired.normalized()*minf(.91,.38+desired.length()*.13)
	if not allowed(g,p+ahead):
		for angle in [.76,1.32,1.66]:
			for sign_ in [1.,-1.]:
				var turned:=ahead.rotated(angle*sign_)
				if allowed(g,p+turned) and g.clear_path(p,p+turned,.345):
					return turned.normalized()*desired.length()*.77
		return Vector2.ZERO
	return desired

static func move(g,f:Dictionary,p:Vector2,wish:Vector2,face:Vector2,top:float,dt:float):
	var a:Dictionary=f.pack
	sense(g,f,p)
	var desired:=_steer(g,f,p,wish).limit_length(top)
	var grade:float=0. if a.air else a.slope.dot(desired.normalized())
	# Ascending eats speed. On the descent a body keeps some momentum,
	# but cannot exceed the flat-ground speed by more than seven percent.
	desired*=clampf(1.-grade*.73,.57,1.07)
	var old:Vector2=a.velocity
	var braking:=old.dot(desired-old)<0.
	var accel:float=(21. if braking else 15.8)/a.mass
	if a.air:accel*=.76
	if grade<0. and braking:accel*=maxf(.73,1.+grade*.43)
	var end:=old.move_toward(desired,dt*accel)
	var seconds:=minf(dt,old.distance_to(desired)/accel)
	var request:=end*dt+(old-end)*(.5*seconds)
	if request.length_squared()>.0000001:
		if allowed(g,p+request):g.move_unit(f.node,request)
		else:end=Vector2.ZERO
	var actual:Vector2=g.xz(f.node.position)-p
	var lost:=request-actual
	if lost.length_squared()>.000001 and lost.dot(end)>0.:
		end=end.slide(lost.normalized())
	a.velocity=end
	var moving:=actual.length_squared()>.0225*dt*dt
	var forward:=face if not face.is_zero_approx() else actual
	if forward.length_squared()>.0000001:
		var yaw:=atan2(-forward.x,-forward.y)
		f.node.rotation.y=rotate_toward(f.node.rotation.y,yaw,dt*(8.4/a.mass))
	if f.node.creature:
		var push:Vector2=(end-old)/maxf(dt,.001)
		var force:=Vector3(push.x,.0,push.y).rotated(Vector3.UP,-f.node.rotation.y)
		f.node.creature.inertia=Vector2(force.z,-force.x).limit_length(16.)*(.018 if a.air else .007)
	f.node.pose(dt,"run" if moving else "idle",0.)

static func pursue(g,f:Dictionary,dt:float,p:Vector2,hero:Vector2,reach:float,clear:bool):
	var a:Dictionary=f.pack
	var d:=p.distance_to(hero)
	var dir:=p.direction_to(hero)
	var walk:=Crowd.approach(g,f,p,hero,reach,clear,dt)
	var archer:bool=f.kind=="archer"
	var wish:Vector2=walk*f.speed+a.sidestep+Ranges.steer(f,p,hero,d)
	if a.role=="stag" and f.cool>.4 and d<2.2:wish=-dir*2.67
	# Losing a partner breaks formation briefly. An archer falls back;
	# a heavy guard braces in place before resuming the chase.
	if a.hesitate>0.:
		wish=-dir*(.15 if a.mass>1. else 1.75)
	elif a.habit in [Ranges.PROWL,Ranges.CIRCLE] and d>2.8 and d<6.2:
		var lead:Vector2=g.motion.velocity.limit_length(3.)*.32
		if lead.length_squared()>.05 and g.clear_path(p,hero+lead,.38):
			wish+=(p.direction_to(hero+lead)-dir)*f.speed
	var look:=dir if archer or d<2.5 or a.hesitate>0. else Vector2.ZERO
	move(g,f,p,wish,look,f.speed,dt)
	a.sidestep=Vector2.ZERO
