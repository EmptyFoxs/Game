extends RefCounted

# Player motion is integrated in ground coordinates. Automatic routes retain
# exact waypoints, including the last short step up to a door.
var velocity:=Vector2.ZERO
var recoil:=Vector2.ZERO
var mode:=-1
var g
var look_ahead:=Vector2.ZERO
var touching_wall:=false
var helm:=Vector2.ZERO
var route_speed:=0.
var route_heading:=Vector2.ZERO
var pivot:=0.
var pivot_sign:=1.
var planted:=Vector2.ZERO

func setup(game):g=game
func stop():
	route_speed=0.
	route_heading=Vector2.ZERO
	pivot=0.
	planted=Vector2.ZERO
	look_ahead=Vector2.ZERO
	helm=Vector2.ZERO
	velocity=Vector2.ZERO
	mode=-1
	touching_wall=false
func reset():
	stop()
	recoil=Vector2.ZERO

# Rates are seconds per change of one cruising speed. Sideways grip and
# reverse braking are independent of forward thrust. The exact integrals
# include the remaining part of a frame after the desired speed is reached.
const DRIVE:=[.074,.185,.225]
const STOP:=[.045,.067,.104]
const SIDE:=[.054,.117,.169]

func _axis(v:float,target:float,rate:float,dt:float)->Vector2:
	var end:=move_toward(v,target,dt*rate)
	var t:=minf(dt,absf(target-v)/rate)
	return Vector2(end,end*dt+(v-end)*.5*t)

# Weather only affects outdoor ground. A spill belongs to one side of a
# wall. Keep the slipperiest material instead of multiplying overlapping
# patches until the stick cannot stop the hero.
func grip(p:Vector2,mounted:=false)->float:
	var amount:=1.
	if g.wild.active:
		var weather=g.wild.climate
		amount-=clampf(weather._wet*(.13 if mounted else .11)+weather._snow*(.18 if mounted else .21),0.,.24)
	for pool in g.elements.pools:
		if pool.kind not in ["water","oil","ice"] or not g.elements._inside(pool.p,p,pool.r):continue
		if pool.kind=="ice":return .19
		amount=minf(amount,.53 if pool.kind=="oil" else .82)
	return amount

# The reins and rudder have a limited slew rate at cruising speed. Slew
# the requested direction, then let the existing lateral grip solve the
# actual velocity. A deliberate reversal still brakes in a straight line.
func _steer_drive(target:Vector2,surface:int,dt:float)->Vector2:
	if surface==0 or touching_wall or target.is_zero_approx() or velocity.length_squared()<4. or g.stable.momentum<=.04:
		helm=Vector2.ZERO
		return target
	var request:=target.normalized()
	if helm.is_zero_approx():helm=velocity.normalized()
	if request.dot(velocity.normalized())<-.79:
		helm=Vector2.ZERO
		return target
	var loaded:=smoothstep(.04,1.,g.stable.momentum)
	var limit:float=lerpf(17.,8.2,loaded) if surface==1 else lerpf(15.,7.4-.8*g.stable.ship,loaded)
	var arc:=limit*dt
	var sweep:=clampf(helm.angle_to(request),-arc,arc)
	helm=helm.rotated(sweep).normalized()
	# When the helm settles halfway through this tick only the first
	# half should be curved. Integrate the mean heading over both parts.
	var fraction:=absf(sweep)/maxf(arc,.000001)
	return helm.rotated(-sweep*.5*fraction)*target.length()

# After contact, accelerate along the wall instead of braking the tangent
# every frame as if the stick requested a sharp turn. Check the surface
# on push-off and while in contact, so doorways and tree trunks release us.
func _wall_target(target:Vector2)->Vector2:
	if target.is_zero_approx():
		touching_wall=false
		return target
	var p:Vector2=g.xz(g.hero.position)
	var probe:=target.normalized()*(.10 if touching_wall else .012)
	var r:float=g.body_radius(g.hero)
	var end:Vector2=g.town.slide(p,probe,r) if g.in_city else g.slide(p,probe,r)
	# Preserve full input for a deliberate shoulder charge. At a glancing
	# contact accelerate along the continuous face of a fence instead.
	if not g.in_city and not g.elements.props.items.is_empty():
		var prop=g.elements.props.obstruction(p,end,r,true)
		if prop!=null and prop.t<.15 and -probe.normalized().dot(prop.normal)<.89:
			touching_wall=true
			return target.slide(prop.normal)
	var blocked:Vector2=(p+probe)-end
	# Spawning inside a trunk can trigger a larger position correction.
	# Let the regular movement solver perform it, never treat it as grip.
	if blocked.length_squared()<.00000025 or blocked.dot(probe)<=0. or blocked.length_squared()>probe.length_squared()*1.02:
		touching_wall=false
		return target
	touching_wall=true
	return target.slide(blocked.normalized())

# Thumb travel is measured in virtual pixels. The first 43 pixels past
# the dead zone cover walking speed. Reserve the outside for running.
func analog(radius:float)->float:
	var x:=clampf((radius-10.)/78.,0.,1.)
	return x*(.57+.43*x)

# A foot turn costs lateral grip. The angle to the requested travel
# direction decays at a bounded rate. A reversal brakes on its old line
# instead, so a change of mind at a ledge cannot draw a semicircle.
func _corner(intent:Vector2,speed:float,traction:float,dt:float)->Vector2:
	var turn:=velocity.angle_to(intent)
	var dot:=velocity.normalized().dot(intent.normalized())
	if dot<-.68 or dot>.9999:return _drive(intent,0,speed,traction,1.,dt)
	var stride:=clampf(velocity.length()/speed,0.,1.)
	var swing:=lerpf(21.,13.,stride)*sqrt(traction)
	var angle:=clampf(turn,-swing*dt,swing*dt)
	var k:=absf(angle)/maxf(swing*dt,.00001)
	var goal:=velocity.normalized().rotated(angle)
	# Plant on the outside foot, then accelerate on the new heading.
	var pace:=intent.length()*(1.-.33*stride*smoothstep(.22,1.92,absf(turn)))
	var along:=_axis(velocity.length(),pace,speed*traction/(.086 if pace<velocity.length() else .074),dt)
	velocity=goal*along.x
	return goal.rotated(-angle*.5*k)*along.y

# Autowalk has a separate scalar speed. It may ease into bends but can
# never cut a nav corner or leak velocity back into the joystick.
func route_step(axis:Vector2,speed:float,dt:float,left:float,following:=Vector2.ZERO)->Vector2:
	if left<=.00001 or axis.is_zero_approx():
		stop()
		return Vector2.ZERO
	if mode>=0:stop()
	var heading:=axis.normalized()
	if not route_heading.is_zero_approx() and route_heading.dot(heading)<.12:route_speed=minf(route_speed,speed*.46)
	route_heading=heading
	var exit_speed:=0.
	if not following.is_zero_approx():
		exit_speed=speed*lerpf(.27,1.,smoothstep(-.4,.94,heading.dot(following.normalized())))
	var braking:=maxf(2.,speed*6.8)
	var desired:=minf(speed,sqrt(exit_speed*exit_speed+2.*braking*left))
	var leg:=_axis(route_speed,desired,braking if desired<route_speed else speed*7.4,dt)
	route_speed=leg.x
	if leg.y>=left:route_speed=exit_speed
	return heading*minf(left,leg.y)

# Combat aim is instantaneous. Outside attacks, the feet follow actual
# displacement while the torso has a bounded yaw rate. Near PI lock the
# chosen side until clear of the seam to avoid a left/right flicker.
func turn_body(actor,heading:Vector2,dt:float,pace:float):
	if heading.is_zero_approx():return
	var target:=atan2(-heading.x,-heading.y)
	var angle:=angle_difference(actor.rotation.y,target)
	if absf(angle)>3.06:
		angle=absf(angle)*pivot_sign
	elif absf(angle)>.01:pivot_sign=signf(angle)
	var limit:=lerpf(18.5,12.4,smoothstep(1.3,5.4,pace))
	var goal:=clampf(angle/maxf(.0001,dt),-limit,limit)
	if pivot*goal<0.:pivot=0.
	pivot=move_toward(pivot,goal,dt*264.)
	var amount:=signf(angle)*minf(absf(angle),absf(pivot*dt))
	actor.rotation.y=wrapf(actor.rotation.y+amount,-PI,PI)
	if absf(angle-amount)<.001:pivot=0.

func brace_step(axis:Vector2,speed:float,dt:float)->Vector2:
	var goal:=axis.limit_length(1.)*speed
	var accel:=maxf(1.,speed*12.5)*grip(g.xz(g.hero.position))
	var t:=minf(dt,planted.distance_to(goal)/accel)
	var next:=planted.move_toward(goal,accel*dt)
	var delta:=next*dt+(planted-next)*(.5*t)
	planted=next
	return delta

func walk(axis:Vector2,speed:float,dt:float,manual:bool)->Vector2:
	if not manual:
		stop()
		return axis.limit_length(1.)*speed*dt
	route_heading=Vector2.ZERO
	route_speed=0.
	var surface:=2 if g.wild.sail() else (1 if g.stable.is_mounted() else 0)
	var target:=axis.limit_length(1.)*speed
	if mode!=surface:
		helm=Vector2.ZERO
		touching_wall=false
		# At a bank carry only the component pointed along the new course.
		# Combat, menus and automatic travel still start from rest.
		if mode>=0 and (mode==2 or surface==2) and not target.is_zero_approx():
			var ahead:=target.normalized()
			velocity=ahead*clampf(velocity.dot(ahead),0.,target.length())
		else:velocity=Vector2.ZERO
		mode=surface
	if touching_wall or velocity.is_zero_approx():target=_wall_target(target)
	var reference:=maxf(speed,.1)
	var traction:=1. if surface==2 else grip(g.xz(g.hero.position),surface==1)
	if surface==0 and not touching_wall and velocity.length_squared()>.20 and target.length_squared()>.12:
		var dot:=velocity.normalized().dot(target.normalized())
		if dot>-.68 and dot<.9999:
			var n:=clampi(ceili(dt*240.-.00001),1,24)
			var foot_delta:=Vector2.ZERO
			for i in n:foot_delta+=_corner(target,reference,traction,dt/n)
			return foot_delta
	# Reduce side grip on a larger hull, but preserve the responsive
	# braking distance when the thumb releases the stick.
	var rudder:=1.
	if surface==2:
		rudder-=.095*clampi(g.stable.ship,0,2)
	elif surface==1:
		rudder-=.1*smoothstep(.6,1.,g.stable.momentum)
	# Integrate the curved leg in small arcs. Coast, footing and straight
	# lines keep the cheaper closed-form solution, including on mobile.
	if surface>0 and not touching_wall and g.stable.momentum>.04 and not target.is_zero_approx() and velocity.length_squared()>=4.:
		var count:=clampi(ceili(dt*240.-.00001),1,16) if velocity.normalized().dot(target.normalized())<.99999 else 1
		var delta:=Vector2.ZERO
		for i in count:
			var heading:=_steer_drive(target,surface,dt/count)
			delta+=_drive(heading,surface,reference,traction,rudder,dt/count)
		return delta
	helm=Vector2.ZERO
	return _drive(target,surface,reference,traction,rudder,dt)

func _drive(target:Vector2,surface:int,reference:float,traction:float,rudder:float,dt:float)->Vector2:
	var brake:float=reference*traction/STOP[surface]
	if target.length_squared()<.000001:
		var coasting:=_axis(velocity.length(),0.,brake,dt)
		var facing:=velocity.normalized()
		velocity=facing*coasting.x
		return facing*coasting.y
	var forward:=target.normalized()
	var right:=forward.orthogonal()
	var side:=_axis(velocity.dot(right),0.,reference*traction*rudder/SIDE[surface],dt)
	var along:=velocity.dot(forward)
	# A reversal has two phases. Stop before pushing off in the other
	# direction, without wasting the rest of the tick or sliding sideways.
	var t:=minf(dt,maxf(0.,-along)/brake)
	var back:=_axis(along,0.,brake,t)
	var rate:float=brake if back.x>target.length() else reference/DRIVE[surface]
	# The thrust along a new heading shares the available grip with drift.
	# Without the cap, full diagonal thrust could boost a ship on a tight tack.
	var capacity:=sqrt(maxf(0.,maxf(velocity.length_squared(),reference*reference)-side.x*side.x))
	var thrust:=_axis(back.x,minf(capacity,target.length()),rate,dt-t)
	velocity=forward*thrust.x+right*side.x
	return forward*(back.y+thrust.y)+right*side.y

# Travel-facing camera lead only. A change of camera never changes aim,
# enemy detection or navigation, and a blocked rider cannot pull the camera.
func ahead(dt:float)->Vector2:
	var goal:=Vector2.ZERO
	if g.wild.active and mode>0 and g.page=="" and not g.wild.harvest.active() and g.state=="run":
		goal=velocity.limit_length(9.)*(.153 if mode==2 else .104)
	look_ahead=look_ahead.lerp(goal,1.-exp(-maxf(dt,0.)*5.5))
	return look_ahead

# Early input can trim the roll by at most 26 degrees. Its length, immunity
# and recovery are unchanged, and the feet commit after the first third.
const ROLL_WINDOW:=.32
const ROLL_ANGLE:=.45
const ROLL_LENGTH:=3.14
func roll(start:Vector2,axis:Vector2,old:float,now:float)->Vector2:
	var window:=clampf(now/ROLL_WINDOW,0.,1.)-clampf(old/ROLL_WINDOW,0.,1.)
	if window<=0. or axis.length_squared()<.10:return start
	var angle:=start.angle_to(axis)
	if absf(angle)>2.59:return start
	return start.rotated(clampf(angle,-ROLL_ANGLE*window,ROLL_ANGLE*window))

# Integrate the curved part in short arcs. Using the final heading for
# the whole frame used to oversteer at low tick rates. Any distance left
# after reaching the requested heading is travelled in a straight line.
func roll_step(start:Vector2,axis:Vector2,old:float,now:float)->Vector2:
	var end:=roll(start,axis,old,now)
	var turn:=start.angle_to(end)
	var distance:=ROLL_LENGTH*smoothstep(0.,1.,old)
	if absf(turn)>.00001:
		var until:=minf(now,old+absf(turn)*ROLL_WINDOW/ROLL_ANGLE)
		var count:=ceili(absf(turn)/.035)
		for i in count:
			var phase:=lerpf(old,until,float(i+1)/count)
			var next:=ROLL_LENGTH*smoothstep(0.,1.,phase)
			var heading:=start.rotated(turn*(i+.5)/count)
			g.move_unit(g.hero,heading*(next-distance))
			distance=next
	var remaining:=ROLL_LENGTH*smoothstep(0.,1.,now)-distance
	if remaining>0.:g.move_unit(g.hero,end*remaining)
	return end

func steer(requested:Vector2,actual:Vector2):
	# A wall removes the component into its surface, leaving tangent speed.
	if requested.length_squared()<.00000001:return
	var loss:=requested-actual
	if loss.length_squared()<.00000004:return
	touching_wall=true
	# Spend only the lost *normal* portion of a mount's run-up. Grazing a
	# tree keeps most of the gallop. A head-on impact cannot bank a burst.
	if mode>0 and velocity.dot(loss)>0.:
		helm=Vector2.ZERO
		var normal:=loss.normalized().dot(velocity.normalized())
		g.stable.momentum*=sqrt(maxf(0.,1.-normal*normal))
	if actual.length_squared()<.00000001:
		velocity=Vector2.ZERO
		return
	if velocity.dot(loss)>0.:
		velocity=velocity.slide(loss.normalized())

# A runner plants the leading foot before the blade becomes active. Trade
# the *existing* ground speed for the attack stride, without stacking both.
# Integrate the quadratic ease exactly, including the last partial tick.
func windup(d:Vector2)->Vector2:
	if mode!=0 or velocity.is_zero_approx():return Vector2.ZERO
	var forward:=maxf(0.,velocity.dot(d))
	var lateral:=velocity.slide(d)*.62
	return (d*forward+lateral).limit_length(6.6)

func commit(delta:Vector2,carry:Vector2,at:float,dt:float)->Vector2:
	const PLANT:=.132
	if carry.is_zero_approx() or at>=PLANT or dt<=0.:return delta
	var t0:=1.-clampf(at/PLANT,0.,1.)
	var t1:=1.-clampf((at+dt)/PLANT,0.,1.)
	var weight:=(t0*t0*t0-t1*t1*t1)*PLANT/(3.*dt)
	return delta.lerp(carry*dt,clampf(weight,0.,1.))

func kick(dir:Vector2,heavy:bool,guard:bool):
	if dir.is_zero_approx() or g.state=="dodge":return
	var force:=6.2 if heavy else 2.45
	if guard:force*=.28
	recoil=(-dir.normalized()*force)*(1.-.4*clampf(g.armor_bonus,0.,.85))

func _integrate(unit,v:Vector2,drag:float,dt:float)->Vector2:
	var speed:=v.length()
	if speed<.02:return Vector2.ZERO
	var origin:Vector2=g.xz(unit.position)
	# A tumbling combatant digs in before a sideways skid can become a
	# permanent slide. Apply this to both hero and enemies, including ice.
	drag*=lerpf(.43,1.,grip(origin))
	var t:=minf(dt,speed/drag)
	var next:=v.move_toward(Vector2.ZERO,drag*t)
	var step:Vector2=(v+next)*.5*t
	g.move_unit(unit,step)
	var missing:Vector2=step-(g.xz(unit.position)-origin)
	if missing.length_squared()>.0000001 and next.dot(missing)>0.:
		next=next.slide(missing.normalized())
	return next

# Non-pack combatants brake to turn. Keep strafing archers facing their
# target. Never animate steps the navigation surface rejected.
func approach(f,request:Vector2,aim:Vector2,dt:float):
	var before:Vector2=g.xz(f.node.position)
	var v:Vector2=f.get("stride",Vector2.ZERO)
	var braking:=v.dot(request-v)<0.
	var accel:float=(32. if braking else 23.)*(.74 if f.kind=="boss" else 1.)
	accel*=grip(before)
	var finish:=v.move_toward(request,dt*accel)
	var t:=minf(dt,v.distance_to(request)/accel)
	var step:=finish*dt+(v-finish)*(.5*t)
	if step.length_squared()>.00000001:g.move_unit(f.node,step)
	var moved:Vector2=g.xz(f.node.position)-before
	var lost:=step-moved
	if lost.length_squared()>.0000001 and finish.dot(lost)>0.:
		finish=finish.slide(lost.normalized())
	f.stride=finish
	var moving:=moved.length_squared()>.01*dt*dt
	var axis:Vector2=aim if f.kind=="archer" or (not moving and f.active) or before.distance_squared_to(g.xz(g.hero.position))<3.61 else moved
	if axis.length_squared()>.0000001:
		f.node.rotation.y=rotate_toward(f.node.rotation.y,atan2(-axis.x,-axis.y),dt*(7.5 if f.kind=="boss" else 11.))
	f.node.pose(dt,"run" if moving else "idle",0.)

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
	if g.elements.reaction:return amount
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
	if a==g.hero or b==g.hero:
		if a==g.hero:_bump(b,n)
		else:_bump(a,-n)
		return
	var src
	var dst
	for unit in g.foes:
		if unit.node==a:src=unit
		elif unit.node==b:dst=unit
	if src==null or dst==null:return
	var closing:float=(src.shove-dst.shove).dot(n)
	if closing<2.1:return
	var inv_a:=mob_inverse(src)
	var inv_b:=mob_inverse(dst)
	if inv_a+inv_b<.001:return
	var impulse:=n*(1.12*closing/(inv_a+inv_b))
	src.shove-=impulse*inv_a
	dst.shove+=impulse*inv_b
	for f in [src,dst]:
		if f.kind!="boss":
			f.stun=maxf(f.stun,.18)
			load_guard(f,.16)

# Only external impulses participate. Walking into a foe cannot stunlock
# it. The shield braces against incoming momentum inside the frontal arc.
func _bump(other,n:Vector2):
	if g.hp<=0. or g.state=="dodge" or g.wild.sail():return
	for f in g.foes:
		if f.node!=other:continue
		var closing:float=(recoil-f.shove).dot(n)
		if closing<2.8:return
		var braced:bool=g.state=="block" and g.face.dot(n)>.4
		var self_inv:=.84*(1.-.4*clampf(g.armor_bonus,0.,.85))*(.24 if braced else 1.)
		var foe_inv:=mob_inverse(f)
		var impulse:=n*((1.08 if not braced else 1.24)*closing/(self_inv+foe_inv))
		recoil-=impulse*self_inv
		f.shove+=impulse*foe_inv
		if foe_inv>0.:
			f.stun=maxf(f.stun,.23 if braced else .12)
			load_guard(f,.26 if braced else .12)
		if braced:g.sparks(g.xz(g.hero.position)+n*.36,Color("ffe1a3"))
		return
# Wild animals already have a body mass for pursuit. Use it on impact as
# well. The arena and ordinary combatants retain their familiar weights.
func mass(f)->float:
	return clampf(float(f.get("pack",{}).get("mass",1.)),.67,1.75)
func mob_inverse(f)->float:return _inverse_mass(f.kind)/mass(f)
func _inverse_mass(kind:String)->float:
	if kind=="boss":return 0.
	return 1.22 if kind=="archer" else .92
