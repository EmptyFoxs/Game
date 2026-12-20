extends RefCounted

# Player motion is integrated in ground coordinates. Automatic routes retain
# exact waypoints, including the last short step up to a door.
var velocity:=Vector2.ZERO
var recoil:=Vector2.ZERO
var mode:=-1
var g

func setup(game):g=game
func stop():
	velocity=Vector2.ZERO
	mode=-1
func reset():
	stop()
	recoil=Vector2.ZERO

func walk(axis:Vector2,speed:float,dt:float,manual:bool)->Vector2:
	if not manual:
		stop()
		return axis.limit_length(1.)*speed*dt
	var surface:=2 if g.wild.sail() else (1 if g.stable.is_mounted() else 0)
	if mode!=surface:
		mode=surface
		velocity=Vector2.ZERO
	var target:=axis.limit_length(1.)*speed
	var change:=target-velocity
	var ramp:float=[.074,.185,.225][surface]
	if target.length_squared()<.001:ramp=[.045,.065,.094][surface]
	elif target.dot(velocity)<0.:ramp*=.73
	var seconds:=change.length()*ramp/maxf(speed,.1)
	var end:=velocity.move_toward(target,dt*speed/ramp)
	var delta:Vector2=end*dt+(velocity-end)*.5*minf(dt,seconds)
	velocity=end
	return delta

func steer(requested:Vector2,actual:Vector2):
	# A wall removes the component into its surface, leaving tangent speed.
	if requested.length_squared()<.000001:return
	var loss:=requested-actual
	if loss.length_squared()>.000001 and velocity.dot(loss)>0.:
		velocity=velocity.slide(loss.normalized())

func kick(dir:Vector2,heavy:bool,guard:bool):
	if dir.is_zero_approx() or g.state=="dodge":return
	var force:=6.2 if heavy else 2.45
	if guard:force*=.28
	recoil=(-dir.normalized()*force)*(1.-.4*clampf(g.armor_bonus,0.,.85))

func _integrate(unit,v:Vector2,drag:float,dt:float)->Vector2:
	var speed:=v.length()
	if speed<.02:return Vector2.ZERO
	var t:=minf(dt,speed/drag)
	var next:=v.move_toward(Vector2.ZERO,drag*t)
	var origin:Vector2=g.xz(unit.position)
	var step:Vector2=(v+next)*.5*t
	g.move_unit(unit,step)
	var missing:Vector2=step-(g.xz(unit.position)-origin)
	if missing.length_squared()>.0000001 and next.dot(missing)>0.:
		next=next.slide(missing.normalized())
	return next

func tick(dt:float):
	if not recoil.is_zero_approx():
		recoil=_integrate(g.hero,recoil,26.,dt)

func load_guard(f,amount:float):
	if f.get("breach",0.)>0. or f.get("brace",0.)>0.:return
	f.pressure=minf(1.,f.get("pressure",0.)+amount*(.56 if f.kind=="boss" else 1.))
	f.recover=1.6
	if f.pressure<.999:return
	f.pressure=0.
	f.breach=2.15
	f.wind=0.
	f.stun=maxf(f.stun,.48 if f.kind=="boss" else .85)
	var p:Vector2=g.xz(f.node.position)
	g.ring(p,1.35,Color("f7bd61"),.44)
	g.floating.append({"p":p,"text":"Пробой  +35%","life":1.02,"color":Color("ffcc75")})
	g.sound.play("parry")

func hit(f,amount:float,strong:bool)->float:
	if f.get("breach",0.)>0.:
		f.breach=0.
		f.brace=1.1
		g.sparks(g.xz(f.node.position),Color("ffca6c"))
		return amount*1.35
	if amount>0. and amount<f.hp:load_guard(f,.64 if strong else .27)
	return amount

func foe(f,dt:float):
	if f.get("recover",0.)>0.:f.recover-=dt
	elif f.get("pressure",0.)>0.:f.pressure=maxf(0.,f.pressure-dt*.24)
	if f.get("breach",0.)>0.:f.breach=maxf(0.,f.breach-dt)
	if f.get("brace",0.)>0.:f.brace=maxf(0.,f.brace-dt)
	if f.shove.length_squared()<.0001:return
	var start:Vector2=f.shove
	f.shove=_integrate(f.node,start,20. if f.kind=="knight" else 18.,dt)
	var cost:float=(start-f.shove).length()-20.*dt
	if cost>2.42 and f.kind!="boss":
		f.stun=maxf(f.stun,.39)
		g.sparks(g.xz(f.node.position),Color("f7cb81"))
		load_guard(f,.48)

# Exchange only the closing velocity normal to the contact. No extra hit
# points are lost to collisions and a heavy boss cannot be pushed along.
func transfer(a,b,n:Vector2):
	if a==g.hero or b==g.hero:return
	var src
	var dst
	for unit in g.foes:
		if unit.node==a:src=unit
		elif unit.node==b:dst=unit
	if src==null or dst==null:return
	var closing:float=(src.shove-dst.shove).dot(n)
	if closing<2.1:return
	var inv_a:=_inverse_mass(src.kind)
	var inv_b:=_inverse_mass(dst.kind)
	if inv_a+inv_b<.001:return
	var impulse:=n*(1.12*closing/(inv_a+inv_b))
	src.shove-=impulse*inv_a
	dst.shove+=impulse*inv_b
	for f in [src,dst]:
		if f.kind!="boss":
			f.stun=maxf(f.stun,.18)
			load_guard(f,.16)
func _inverse_mass(kind:String)->float:
	if kind=="boss":return 0.
	return 1.22 if kind=="archer" else .92
