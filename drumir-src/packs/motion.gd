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

# Rates are seconds per change of one cruising speed. Sideways grip and
# reverse braking are independent of forward thrust. The exact integrals
# include the remaining part of a frame after the desired speed is reached.
const DRIVE:=[.074,.185,.225]
const STOP:=[.045,.065,.094]
const SIDE:=[.054,.117,.169]

func _axis(v:float,target:float,rate:float,dt:float)->Vector2:
	var end:=move_toward(v,target,dt*rate)
	var t:=minf(dt,absf(target-v)/rate)
	return Vector2(end,end*dt+(v-end)*.5*t)

func walk(axis:Vector2,speed:float,dt:float,manual:bool)->Vector2:
	if not manual:
		stop()
		return axis.limit_length(1.)*speed*dt
	var surface:=2 if g.wild.sail() else (1 if g.stable.is_mounted() else 0)
	var target:=axis.limit_length(1.)*speed
	if mode!=surface:
		# At a bank carry only the component pointed along the new course.
		# Combat, menus and automatic travel still start from rest.
		if mode>=0 and (mode==2 or surface==2) and not target.is_zero_approx():
			var ahead:=target.normalized()
			velocity=ahead*clampf(velocity.dot(ahead),0.,target.length())
		else:velocity=Vector2.ZERO
		mode=surface
	var reference:=maxf(speed,.1)
	var traction:=1.
	if surface==1:
		# Wet ground softens sharp course corrections, never forward speed.
		traction-=.13*clampf(g.wild.climate._wet+.6*g.wild.climate._snow,0.,1.)
	var brake:float=reference*traction/STOP[surface]
	if target.length_squared()<.000001:
		var coasting:=_axis(velocity.length(),0.,brake,dt)
		var facing:=velocity.normalized()
		velocity=facing*coasting.x
		return facing*coasting.y
	var forward:=target.normalized()
	var right:=forward.orthogonal()
	var side:=_axis(velocity.dot(right),0.,reference*traction/SIDE[surface],dt)
	var along:=velocity.dot(forward)
	# A reversal has two phases. Stop before pushing off in the other
	# direction, without wasting the rest of the tick or sliding sideways.
	var t:=minf(dt,maxf(0.,-along)/brake)
	var back:=_axis(along,0.,brake,t)
	var rate:float=brake if back.x>target.length() else reference/DRIVE[surface]
	var thrust:=_axis(back.x,target.length(),rate,dt-t)
	velocity=forward*thrust.x+right*side.x
	return forward*(back.y+thrust.y)+right*side.y

func steer(requested:Vector2,actual:Vector2):
	# A wall removes the component into its surface, leaving tangent speed.
	if requested.length_squared()<.000001:return
	if actual.length_squared()<.00000001:
		velocity=Vector2.ZERO
		return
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
