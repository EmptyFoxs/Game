extends RefCounted

# One common pavement for artisans, patrols and merchants. The route planner
# deals with permanent obstacles. Pedestrians make short local corrections
# around each other without rebuilding an A* grid every frame.
const RADIUS:=.362
const GAP:=.78
const STOP:=2.65
const YIELD_ACCEL:=10.
const TURN:=4.2
const STEER:=[.45,-.45,.92,-.92,1.36,-1.36,1.74,-1.74]
var crowd:=[]
var hero_at:=Vector2.INF
var hero_speed:=Vector2.ZERO
var nav=preload("res://journey/navigation.gd").new()

func clear():
	crowd.clear()
	hero_at=Vector2.INF
	hero_speed=Vector2.ZERO
	nav.grids.clear()
	nav.walls.clear()

func add(plan:Dictionary,actor,site:Dictionary,pace:float,uid:int,pause:float):
	var origin:Vector2=plan.stops[0]
	var look:Vector2=plan.centers[0]-origin
	actor.position=Vector3(origin.x,0.,origin.y)
	actor.rotation.y=atan2(look.x,look.y)
	actor.stride=clampf(.92+.185*pace+.032*(uid%4-1),1.01,1.29)
	site.pos=origin
	plan.merge({"actor":actor,"site":site,"key":site.key,"pause":pause,"look":look,
		"next":0,"pace":pace,"uid":uid,"speed":0.,"station":0,"escape":Vector2.ZERO,"back":Vector2.INF,
		"velocity":Vector2.ZERO,"heading":Vector2.ZERO,"plan":Vector2.ZERO,"intent":Vector2.ZERO,
		"shelter":Vector2.INF,"give_way":0.,
		"salute":0.,"cool":.57*(uid%5),"peer":Vector2.ZERO,"distance":0.,"visits":0,"jam":0.,"nearest":INF,"detour":PackedVector2Array()})
	crowd.append(plan)

func _safe(w:Dictionary,at:Vector2,p:Vector2,hero:Vector2)->bool:
	# If the player moves into a pedestrian, always allow a step away.
	if at.distance_squared_to(hero)<minf(.79*.79,p.distance_squared_to(hero)):return false
	for other in crowd:
		if other.uid==w.uid:continue
		if at.distance_squared_to(other.site.pos)<GAP*GAP:return false
	return true

func _step(w:Dictionary,p:Vector2,goal:Vector2,hero:Vector2,delta:Vector2,steering:bool)->Vector2:
	var next:=p+delta
	if _safe(w,next,p,hero) and nav.clear(p,next,RADIUS):
		if not steering or nav.clear(next,goal,RADIUS):return next
	# Walk on the right when approaching head-on. If there is a stall on
	# that side try the other side. Never cut the next corner through a wall.
	for angle in STEER:
		var offset:=p+delta.rotated(angle)
		if _safe(w,offset,p,hero) and nav.clear(p,offset,RADIUS) and nav.clear(offset,goal,RADIUS):
			return offset
	return p

# Do not back straight into a wall if a fast rider finishes a move on
# top of someone. Reserve one safe step, favouring the existing route.
func _sidestep(w:Dictionary,p:Vector2,hero:Vector2,goal:Vector2)->Vector2:
	var saved:Vector2=w.escape
	if saved!=Vector2.ZERO and saved.distance_squared_to(hero)>.69 and saved.distance_squared_to(hero)<1.31:
		return p.direction_to(saved)
	var dir:=hero.direction_to(p) if hero.distance_squared_to(p)>.001 else p.direction_to(goal)
	if dir==Vector2.ZERO:dir=Vector2.RIGHT
	for n in 16:
		var angle:float=((n+1)/2)*PI/8.*(1. if n%2==1 else -1.)
		var escape:=hero+dir.rotated(angle)*.91
		if (p-hero).dot(escape-p)<-.00001:continue
		if not _safe(w,escape,p,hero):continue
		var free:=true
		for other in crowd:
			if w.uid==other.uid:continue
			var nearest:=Geometry2D.get_closest_point_to_segment(other.site.pos,p,escape)
			if nearest.distance_squared_to(other.site.pos)<GAP*GAP:
				free=false
				break
		if free and nav.clear(p,escape,RADIUS) and nav.clear(escape,w.back,RADIUS):
			w.escape=escape
			return p.direction_to(escape)
	return dir

# A one-person archway cannot accommodate two walkers abreast. If a
# pedestrian makes no progress, request a fresh route with the nearby
# queue as temporary barriers. Leave the ordinary waypoints immutable.
func _reroute(w:Dictionary,p:Vector2):
	var alt:=preload("res://journey/navigation.gd").new()
	alt.setup({"bounds":nav.bounds,"walls":nav.walls})
	for other in crowd:
		if other.uid==w.uid:continue
		var d:Vector2=(other.site.pos-p).abs()
		if d.length_squared()>16.:continue
		var half:=minf(.43,maxf(d.x,d.y)-RADIUS-.025)
		if half>.05:alt.walls.append(Rect2(other.site.pos-Vector2.ONE*half,Vector2.ONE*(2.*half)))
	if alt.walls.size()==nav.walls.size():return
	for i in w.points.size():
		var next:int=(w.next+i)%w.points.size()
		var at:Vector2=w.points[next]
		if not at in w.stops or not alt.valid(at,RADIUS):continue
		var route:PackedVector2Array=alt.plan(p,at,RADIUS)
		if route.is_empty() or route[-1]!=at or not alt.clear(p,route[0],RADIUS):continue
		route.resize(route.size()-1)
		w.next=next
		w.detour=route
		break

# When both sides of a single-file opening are solid, the lower priority
# walker backs out to the nearest free shoulder. The normal route resumes
# from the entrance of the passage, not through the side of the wall.
func _make_room(w:Dictionary,p:Vector2,axis:Vector2,hero:Vector2)->bool:
	if not w.detour.is_empty() or w.give_way>0. or w.back!=Vector2.INF:return false
	w.give_way=.46
	var side:=axis.orthogonal()
	if nav.clear(p,p+side*.78,RADIUS) or nav.clear(p,p-side*.78,RADIUS):return false
	for j in 10:
		var step:=p-axis*(.42+.42*j)
		if not nav.clear(p,step,RADIUS):break
		if not _safe(w,step,p,hero):continue
		for sign_ in [1.,-1.]:
			var shoulder:Vector2=step+side*(.98*sign_)
			if not nav.clear(step,shoulder,RADIUS) or not _safe(w,shoulder,step,hero):continue
			w.detour=PackedVector2Array([step,shoulder,step])
			w.shelter=shoulder
			w.nearest=INF
			w.jam=0.
			return true
	return false

# Compare both planned velocities from the same frame. The closest point
# in the next 0.9 s is used only for steering, never for a position warp.
func _crossing(offset:Vector2,relative:Vector2)->float:
	var closing:=-offset.dot(relative)
	if closing<=0.:return 0.
	var seconds:=closing/maxf(.001,relative.length_squared())
	if seconds>.9:return 0.
	var closest:=(offset+relative*seconds).length_squared()
	return (1.-smoothstep(.18,1.,closest))*(1.-smoothstep(.26,.9,seconds))

func _drive(w:Dictionary,hero:Vector2,target:String,dt:float):
	var actor=w.actor
	w.give_way=maxf(.0,w.give_way-dt)
	var p:Vector2=w.site.pos
	var dest:Vector2=w.points[w.next] if w.detour.is_empty() else w.detour[0]
	var hero2:=p.distance_squared_to(hero)
	var following:bool=target==w.key and hero2<25.
	# Reserve space on the rider's line before contact, including at a
	# market stall. The speaker still stops on a directed approach.
	var passing:bool=hero_speed.length_squared()>4.41 and not following
	var threat:=hero
	if passing and hero2<25.:
		var eta:=(p-hero).dot(hero_speed)/hero_speed.length_squared()
		if eta>0. and eta<.8:
			var projected:=hero+hero_speed*eta
			if projected.distance_squared_to(p)<1. and nav.clear(hero,p,.01):threat=projected
	var gap:=p.distance_to(threat)
	var moving_away:=gap<(.88 if threat!=hero else .76)
	if moving_away and w.back==Vector2.INF:
		var post:Vector2=w.stops[w.station]
		w.back=post if w.on_shift and p.distance_squared_to(post)<.09 and nav.clear(p,post,RADIUS) else p
	# A displaced shopkeeper should return to the counter before opening
	# the next route, even when the ordinary stop timer has elapsed.
	var return_to_post:bool=w.on_shift and w.back!=Vector2.INF and w.back.distance_squared_to(w.stops[w.station])<.09
	if not moving_away and not return_to_post and w.back!=Vector2.INF and nav.clear(p,dest,RADIUS):w.back=Vector2.INF
	var goal:Vector2=w.back if w.back!=Vector2.INF else dest
	var greet:bool=(following or (hero2<3.24 and not passing)) and nav.clear(p,hero,.001)
	actor.distant=hero2>200.
	w.cool=maxf(0.,w.cool-dt)
	w.salute=maxf(0.,w.salute-dt)
	if not greet and w.pause>0.:w.pause=maxf(0.,w.pause-dt)
	var stand_clear:bool=threat!=hero and w.escape!=Vector2.ZERO and not moving_away
	var waiting:bool=greet or (w.pause>0. and not return_to_post) or stand_clear
	var direction:=p.direction_to(goal)
	var length:=p.distance_to(goal)
	var face:Vector2=hero-p if greet or stand_clear else (w.look if waiting else direction)
	var yielding:=0.
	if moving_away:
		direction=_sidestep(w,p,threat,dest)
		face=hero-p
	elif not waiting:w.escape=Vector2.ZERO
	var correction:=Vector2.ZERO
	if passing and hero2<13. and not waiting and not moving_away:
		# Brake on the edge of an imminent crossing. A sharp turn here
		# would send the walker backwards while their body still faces on.
		yielding=_crossing(hero-p,hero_speed-w.intent)*.94
	for other in crowd:
		if other.uid==w.uid:continue
		var d:Vector2=other.site.pos-p
		var range2:=d.length_squared()
		if range2>4.84:continue
		var ahead:=d.dot(direction)
		if not waiting and not moving_away and ahead>.005:
			var risk:=_crossing(d,other.intent-w.intent)
			if risk>.06:
				var opposite:bool=direction.dot(other.plan)<-.62
				if opposite and w.uid>other.uid and ahead<1.88 and _make_room(w,p,direction,hero):
					dest=w.detour[0]
					goal=dest
					direction=p.direction_to(goal)
					length=p.distance_to(goal)
					correction=Vector2.ZERO
					break
				if not opposite:
					# At a crossing the walker on the right has priority.
					# A stable ID decides only genuinely collinear ties.
					var cross:=d.dot(direction.orthogonal())
					var defer:bool=cross<-.08 or (absf(cross)<=.08 and w.uid>other.uid)
					yielding=maxf(yielding,risk*(.94 if defer else .16))
					correction+=direction.orthogonal()*risk*(1. if cross<.0 else -1.)*(.44 if defer else .18)
		if not waiting and not moving_away and ahead>.005 and ahead<1.78:
			var side:=direction.orthogonal()
			var across:=d.dot(side)
			if absf(across)<.97:
				var sign_x:=1. if across<.075 else -1.
				var weight:=(1.-smoothstep(.4,1.78,ahead))*(1.-smoothstep(.37,.98,absf(across)))
				correction+=side*sign_x*weight*1.37
				yielding=maxf(yielding,weight*(.46 if other.uid<w.uid else .23))
		# A nod on passing, with a personal cooldown so two neighbours
		# cannot get stuck repeatedly greeting each other.
		if w.cool<=0. and range2<3.6 and not greet and nav.clear(p,other.site.pos,.03):
			w.salute=.95
			w.cool=6.2+float(w.uid%5)
			w.peer=d
	if not waiting and not moving_away:
		direction=(direction+correction.limit_length(1.5)).normalized()
		# Never snap a running body onto a new axis in a single frame.
		if w.speed>.15 and not w.heading.is_zero_approx() and not direction.is_zero_approx():
			var turn:float=w.heading.angle_to(direction)
			var eased:Vector2=w.heading.rotated(clampf(turn,-TURN*dt*1.35,TURN*dt*1.35))
			if absf(turn)<1.50 and nav.clear(p,p+eased*.11,RADIUS):direction=eased
		face=direction
	var yaw:float=actor.rotation.y
	var desired:=atan2(face.x,face.y) if face.length_squared()>.001 else yaw
	var turning:=absf(angle_difference(yaw,desired))
	var max_turn:=TURN*(1.12 if w.pace>1.3 else 1.)
	var speed_goal:=0.
	if moving_away:
		# A passer-by crossing at a run leaves less than half a second
		# for a lateral step. Brake using the same rate as the sidestep.
		if threat!=hero:speed_goal=minf(1.85,sqrt(2.*YIELD_ACCEL*(.91-gap)))
		else:speed_goal=minf(1.42,sqrt(2.*STOP*(.80-gap)))
	elif not waiting:
		var corner:=0.
		if length<1.1 and w.detour.is_empty() and not goal in w.stops:
			var after:Vector2=w.points[(w.next+1)%w.points.size()]
			corner=w.pace*smoothstep(-.28,.96,direction.dot(goal.direction_to(after)))
		speed_goal=minf(w.pace,sqrt(corner*corner+2.*STOP*length))
		speed_goal*=(1.-yielding)*(1.-smoothstep(.48,1.7,turning))
	var accelerating:bool=speed_goal>w.speed
	var rate:float=1.42+.3*w.pace if accelerating else STOP
	if threat!=hero and (moving_away or stand_clear):rate=YIELD_ACCEL
	var old_speed:float=w.speed
	w.speed=move_toward(old_speed,speed_goal,dt*rate)
	var ramp:=minf(dt,absf(speed_goal-old_speed)/rate)
	var step:float=w.speed*dt+.5*ramp*(old_speed-w.speed)
	if not moving_away:step=minf(length,step)
	var q:=p
	if step>.00001:
		var delta:=direction*step
		if waiting and not moving_away:
			delta=(threat.direction_to(p) if w.escape!=Vector2.ZERO else p.direction_to(goal))*step
		q=_step(w,p,goal,hero,delta,w.escape!=Vector2.ZERO or moving_away or not correction.is_zero_approx())
		if q==p:
			w.escape=Vector2.ZERO
			w.speed=0.
		else:
			w.distance+=p.distance_to(q)
			if not waiting and not moving_away:desired=atan2(q.x-p.x,q.y-p.y)
	w.velocity=(q-p)/maxf(.001,dt)
	w.heading=p.direction_to(q)
	actor.rotation.y=rotate_toward(yaw,desired,dt*max_turn)
	var glance:Vector2=w.peer if w.salute>0. and not greet else face
	var gaze:=angle_difference(actor.rotation.y,atan2(glance.x,glance.y)) if not glance.is_zero_approx() else 0.
	var activity:String=w.tasks[w.station] if w.pause>.1 and w.speed<.16 else ""
	actor.attend(gaze,greet,w.salute>0. and not greet,activity)
	actor.walking(q.distance_squared_to(p)>.00000001)
	if q!=p:
		actor.position=Vector3(q.x,actor.position.y,q.y)
		w.site.pos=q
	if waiting or moving_away or length<w.nearest-.19:
		w.nearest=length
		w.jam=0.
	elif w.jam>1.52+.17*(w.uid%7):
		_reroute(w,q)
		w.nearest=INF
		w.jam=0.
		return
	else:w.jam+=dt
	if not moving_away and q.distance_squared_to(goal)<.0001:
		w.nearest=INF
		w.jam=0.
		if w.back!=Vector2.INF:
			if return_to_post:w.speed=0.
			w.back=Vector2.INF
			return
		if not w.detour.is_empty():
			w.detour.remove_at(0)
			if goal==w.shelter:
				w.shelter=Vector2.INF
				w.speed=0.
				w.pause=1.76
				w.look=p-q
			return
		w.next=(w.next+1)%w.points.size()
		var stop:int=w.stops.find(goal)
		if stop>=0:
			w.visits+=1
			w.station=stop
			w.look=w.centers[stop]-q
			w.pause=1.97+fmod(w.uid*1.83+stop*2.27+w.visits*.89,2.67)
			w.speed=0.

func _shift(w:Dictionary,hour:float,festival:=false):
	# Daytime trade, evening errands and the night shift share a path.
	# Residents finish the current leg. No repositioning at shift change.
	var guard:bool=w.key.begins_with("guard") or w.uid==340
	var market:bool=w.key.begins_with("merchant") or w.uid==341
	var night:bool=hour>=18. or hour<6.
	var post:int=-1
	if night and not guard:
		post=0 if market else w.stops.size()-1
	elif festival and not guard:
		var inn:int=w.tasks.find("inn")
		post=0 if inn<0 else inn
	elif not night and hour>=14. and hour<16. and not market:post=0
	if not w.has("day_pace"):w.day_pace=w.pace
	w.pace=w.day_pace*(1.21 if guard and night else (1.11 if night else 1.))
	w.on_shift=post==w.station
	if w.on_shift and w.site.pos.distance_squared_to(w.stops[post])<.09:
		w.pause=maxf(w.pause,.36)

func tick(hero:Vector2,target:String,dt:float,hour:=10.,festival:=false):
	# Keep acceleration and contact distances stable across slow frames.
	if dt<=0.:return
	var movement:=hero-hero_at
	if not hero_at.is_finite() or movement.length_squared()>16.:hero_speed=Vector2.ZERO
	else:hero_speed=hero_speed.lerp((movement/dt).limit_length(10.),1.-exp(-dt*13.))
	hero_at=hero
	var parts:=clampi(ceili(dt/.05),1,6)
	var step:=minf(.05,dt/parts)
	for j in parts:
		for w in crowd:
			_shift(w,hour,festival)
			var dest:Vector2=w.points[w.next] if w.detour.is_empty() else w.detour[0]
			w.plan=w.site.pos.direction_to(dest)
			w.intent=w.velocity.lerp(w.plan*(w.pace if w.pause<=0. else 0.),.56)
		for w in crowd:
			if is_instance_valid(w.actor):_drive(w,hero,target,step)
