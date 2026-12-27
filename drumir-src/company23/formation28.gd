extends RefCounted
## Walk abreast in the open, then file along the hero's actual footsteps.
## The city planner has 2 m cells and misses some of the diagonal alleys.
const RADIUS:=.345 # Same clearance as world.body_radius(hero).
const WING:=1.28
const GAP:=1.30
const PACE:=8.
const SAMPLE:=.18
const MAX_STEPS:=56

var _trail:=PackedVector2Array()
var _side:=1.
var _column:=0.
var _until_open:=0.
var _focus:=Vector2.INF
var _escort:=Vector2.INF
var _idle:=0.
var _front:=Vector2.ZERO
var _yielding:=0.

func _opening(g,at:Vector2,lateral:Vector2)->bool:
	return g.clear_path(at-lateral,at+lateral,RADIUS)

func _record(p:Vector2):
	_trail.insert(0,p)
	if _trail.size()>MAX_STEPS:_trail.resize(MAX_STEPS)

func update(t,here:Vector2,last:Vector2,forward:Vector2,start:bool,dt:float)->Vector2:
	var g=t.g
	var distance:=last.distance_to(here)
	if start:
		_trail.clear()
		_side=1.
		_until_open=0.
		_column=0.
		_idle=0.
		_yielding=0.
		distance=0.
	elif distance>.001:
		var course:=last.direction_to(here)
		if course.dot(forward)<-.68:
			# Swap shoulders on a U-turn. No crossing through the leader.
			forward=course
			_side*=-1.
			_yielding=.53
			_trail.clear()
		else:
			# A turn can fall between two stride samples. Retain the
			# vertex itself so a follower never cuts through a wall.
			if not _trail.is_empty() and _trail[0].distance_squared_to(last)>.00001:
				if _trail[0].direction_to(last).dot(course)<.94:_record(last)
			forward=forward.rotated(clampf(forward.angle_to(course),-dt*6.,dt*6.))
	_yielding=maxf(0.,_yielding-dt)
	_idle=_idle+dt if distance<.002 else 0.
	if start or distance>0.:
		if _trail.is_empty() or _trail[0].distance_squared_to(here)>=SAMPLE*SAMPLE:
			_record(here)
		var across:=forward.orthogonal()*WING
		if not _opening(g,here,across) or not _opening(g,here+forward*1.65,across):
			_until_open=4.1
		else:_until_open=maxf(0.,_until_open-distance)
	_column=move_toward(_column,1. if _until_open>0. else 0.,1. if start else dt*3.4)
	_escort=g.xz(t.convoy.position) if is_instance_valid(t.convoy) else Vector2.INF
	_focus=Vector2.INF
	if t.voyage.active:
		_focus=t.voyage.target
		if is_instance_valid(t.voyage._person):_escort=g.xz(t.voyage._person.position)
	elif _idle>.1 and not t.done and not t.points.is_empty():
		_focus=t.next_goal()
	if here.distance_squared_to(_focus)>9.:_focus=Vector2.INF
	_front=Vector2(sin(g.YAW),cos(g.YAW))
	return forward

func _behind(here:Vector2,forward:Vector2,gap:float)->Vector2:
	var cursor:=here
	for print_at in _trail:
		var part:=cursor.distance_to(print_at)
		if part>=gap:return cursor.move_toward(print_at,gap)
		gap-=part
		cursor=print_at
	return cursor-forward*gap

func _covers(at:Vector2,mark:Vector2)->bool:
	var d:=at-mark
	return d.length_squared()<1.25 or (d.dot(_front)>0. and d.dot(_front)<2.4 and absf(d.cross(_front))<.85)

func _usable(g,here:Vector2,p:Vector2,first:Vector2)->bool:
	if first.distance_squared_to(p)<1.21 or _escort.distance_squared_to(p)<1.21:return false
	if _idle>.1 and _focus.is_finite():
		if _covers(p,_focus) or _covers(p,here):return false
		if Geometry2D.get_closest_point_to_segment(p,here,_focus).distance_squared_to(p)<1.21:return false
	return g.clear_path(here,p,RADIUS)

func place(g,here:Vector2,forward:Vector2,slot:int,first:Vector2)->Vector2:
	var wing:=_side if slot==0 else -_side
	var offset:=forward.orthogonal()*wing*WING-forward*1.6
	var wish:=here+offset
	if _column>0. and _yielding==0.:
		wish=wish.lerp(_behind(here,forward,GAP*(slot+1)),_column)
		# Two people on opposite sides of a bend need not have line
		# of sight. Rejecting that place can send one of them around
		# the entire building while the other walks past the corner.
		if _column==1. and _idle<=.1 and first.distance_squared_to(wish)>.84:
			if _escort.distance_squared_to(wish)>1.21 and g.in_bounds(wish,RADIUS):return wish
	if _column>0. and _idle>.1:
		# When the leader pauses at a gate, leave the central lane clear.
		# The shoulders of the opening may still be too tight for both.
		var rest:=here+offset
		if _usable(g,here,rest,first):return rest
		var edge:Vector2=g.slide(wish,forward.orthogonal()*wing*WING,RADIUS)
		if _usable(g,here,edge,first):return edge
	if _usable(g,here,wish,first):return wish
	# Keep the hero, speaker and route from one to the other clear.
	for step in [1,-1,2,-2,3,-3,4]:
		var alternate:=here+offset.rotated(float(step)*PI*.25*wing)
		if _usable(g,here,alternate,first):return alternate
	return g.slide(here,wish-here,RADIUS)

func _steer(g,p:Vector2,goal:Vector2)->Vector2:
	if not g.trail.voyage.active or g.clear_path(p,goal,RADIUS):return goal-p
	# Turn on the nearest visible bend before asking the city planner for
	# a detour. The last few metres are enough even after a roll.
	for point in _trail:
		if g.clear_path(p,point,RADIUS):
			# Carry momentum through the turn. Braking to rest just
			# short of the corner blocks sight of the next sample. At 6/s,
			# .65 m keeps a 3.9 m/s approach until the bend is visible.
			if p.distance_squared_to(point)>.000001:
				return p.direction_to(point)*maxf(.65,p.distance_to(point))
			break
	return g.direction_to(p,goal,RADIUS)*p.distance_to(goal)

func _yield(p:Vector2,other:Vector2,min_gap:float,heading:Vector2)->Vector2:
	var delta:=p-other
	if delta.length_squared()>=min_gap*min_gap:return Vector2.ZERO
	if delta.is_zero_approx():return heading.orthogonal()*PACE
	return delta.normalized()*(min_gap-delta.length())*18.

func step(g,m:Dictionary,p:Vector2,goal:Vector2,here:Vector2,peer:Vector2,forward:Vector2,slot:int,dt:float)->Vector2:
	var delta:=_steer(g,p,goal)
	var want:=delta.limit_length(PACE/6.)*6.
	if _yielding>0.:
		var depth:float=(p-here).dot(forward)
		var right:=forward.orthogonal()*(_side if slot==0 else -_side)
		var side:float=(p-here).dot(right)
		if depth>-.36 and side<1.1:
			want=g.slide(p,right*(1.15-side),RADIUS)-p
			want=want.normalized()*PACE if want.length_squared()>.001 else Vector2.ZERO
	want+=_yield(p,here,1.07,forward)+_yield(p,_escort,1.,forward)+_yield(p,peer,1.09,forward)
	if want.length_squared()<.012:want=Vector2.ZERO
	var velocity:Vector2=m.velocity.move_toward(want.limit_length(PACE),dt*(49. if _yielding>0. else 29.))
	var offset:=p-peer
	# Cap only the closing component. The two actors update in order,
	# so neither can pass through the other while folding into line.
	if offset.length_squared()<1.45:
		var normal:=offset.normalized()
		var allowed:=maxf(0.,offset.length()-.88)/dt
		velocity-=normal*minf(0.,normal.dot(velocity)+allowed)
	var next:Vector2=g.slide(p,velocity*dt,RADIUS)
	m.velocity=(next-p)/dt
	return next
