extends RefCounted

# Decisions live on each combatant. There is no global queue which could
# hold a place for a defeated enemy or follow the player to the next map.
const SPACING=.29
const CORNER_LIFE=.32

static func _present(f:Dictionary)->bool:
	if f.dead or not f.active or f.get("veiled",false):return false
	if f.has("pack") and (f.pack.get("returning",false) or f.pack.has("link")):return false
	return is_instance_valid(f.node) and f.node.visible and not f.node.is_queued_for_deletion()

static func _reach(g,f:Dictionary)->float:
	return g.SHOT_RANGE if f.kind=="archer" else (2.25 if f.kind=="boss" else 1.59)

static func _score(g,f:Dictionary,dist:float)->float:
	# Modest advantage to the nearer blade. A patient fighter moves up as
	# others spend their attacks. Compare metres relative to weapon reach.
	return minf(-f.cool,1.8)*.72+(1.-dist/_reach(g,f))*.55+(.4 if f.kind=="boss" else (.16 if f.kind=="knight" else 0.))

static func turn(g,f:Dictionary,p:Vector2,hero:Vector2)->bool:
	if f.kind=="boss":return true
	if f.has("pack") and f.pack.get("hesitate",0.)>0.:return false
	# If there's cover, try a short sidestep first. A blocked-in enemy can
	# still break a crate instead of waiting indefinitely for a clear lane.
	if g.elements.props.obstruction(p,hero,.06)!=null:
		if f.clock>f.get("cover_last21",-1.)+.14:f.cover_start21=f.clock
		f.cover_last21=f.clock
		if f.clock-f.get("cover_start21",f.clock)<.84:return false
	var ranged:bool=f.kind=="archer"
	var score:=_score(g,f,p.distance_to(hero))
	var in_flight:=0
	for other in g.foes:
		if other.node==f.node or not _present(other) or other.stun>0.:continue
		if other.wind>0.:
			# Only the lead-in is reserved. Recovery frees the lane immediately.
			if other.wind<=other.duration*.34:continue
			var same:bool=(other.kind=="archer")==ranged
			if other.duration-other.wind<(SPACING if same else .15):return false
			if same:
				in_flight+=1
				if in_flight>=2:return false
			continue
		# A scripted siege attacker can be busy with the gate. Never wait for
		# it. Arbitration is bounded even when AI switches to another task.
		if g.siege.active or other.cool>0. or f.get("gave_way21",false):continue
		if other.has("pack") and other.pack.get("hesitate",0.)>0.:continue
		var q:Vector2=g.xz(other.node.position)
		var d:=q.distance_to(hero)
		if d>_reach(g,other) or _score(g,other,d)<=score+.045:continue
		if not g.clear_path(q,hero,.14) or g.elements.props.obstruction(q,hero,.06)!=null:continue
		f.gave_way21=true
		return false
	f.erase("gave_way21")
	return true

# Cache only the next visible bend. It expires on a moving target, a newly
# closed door, a reached corner or a change of heading after a knockback.
static func _corner(g,f:Dictionary,p:Vector2,hero:Vector2,r:float)->Vector2:
	if not g.locals.active:return g.direction_to(p,hero,r)
	var nav=g.locals.nav
	var next:Vector2=f.get("bend21",Vector2.INF)
	if f.clock>=f.get("route_until21",-1.) or hero.distance_squared_to(f.get("goal21",Vector2.INF))>.81 or p.distance_squared_to(next)<.011 or (next.is_finite() and not nav.clear(p,next,r)):
		var path:PackedVector2Array=nav.plan(p,hero,r)
		next=Vector2.INF
		for point in path:
			if p.distance_squared_to(point)>.008:
				next=point
				break
		f.goal21=hero
		f.bend21=next
		f.route_until21=f.clock+CORNER_LIFE
	if not next.is_finite():return Vector2.ZERO
	return p.direction_to(next)*clampf(p.distance_to(next)*3.1,.38,1.)

static func _room(g,p:Vector2,q:Vector2,r:float)->bool:
	if g.wild.active and (not g.wild.inside(q) or not g.wild.data.land(q)):return false
	return g.clear_path(p,q,r) and g.elements.props.obstruction(p,q,r,true)==null

# Hold a side through a pass. Without this short commitment two fighters
# can keep choosing the same opening, alternating left/right every frame.
static func _pass(g,f:Dictionary,p:Vector2,axis:Vector2,hint:float,r:float)->Vector2:
	var chosen:float=f.get("side21",hint) if f.get("side_until21",0.)>f.clock else hint
	var across:=axis.orthogonal()
	for side in [chosen,-chosen]:
		var aim:Vector2=across*side
		if _room(g,p,p+aim*.65,r):
			if side!=f.get("side21",0.) or f.get("side_until21",0.)<=f.clock:
				f.side21=side
				f.side_until21=f.clock+.55
			return aim
	return Vector2.ZERO

static func approach(g,f:Dictionary,p:Vector2,hero:Vector2,reach:float,clear:bool,_dt:float)->Vector2:
	var archer:bool=f.kind=="archer"
	var boss:bool=f.kind=="boss"
	var r:float=g.body_radius(f.node)
	var pack:bool=f.has("pack") and f.pack.has("velocity")
	var pad:=1.51 if boss else (.52+float(f.pack.footprint) if pack else 1.03)
	var gap:=p.distance_to(hero)
	var axis:=p.direction_to(hero)
	var closing:=gap>reach*.93 or not clear
	var run:=Vector2.ZERO
	# The line of a shot is thinner than a body. Use the actual radius
	# on an approach through a doorway or round a blind corner.
	if closing:
		if not clear or not g.clear_path(p,hero,r):
			run=_corner(g,f,p,hero,r)
		else:
			var brake:=.58 if boss else .39
			run=axis*clampf((gap-reach*.85)/brake,.18,1.)
	elif archer and gap<3.1 and f.cool>.4:
		run=-axis*.56
	elif gap<pad:
		run=-axis*minf((pad-gap)*3.,1.)
	if run.dot(axis)<-.05 and not _room(g,p,p+run*.64,r):
		run=_pass(g,f,p,axis,1.,r)*.58
	if not pack and f.has("step21"):
		run+=f.step21/maxf(f.speed,.1)
		f.erase("step21")
	if axis.is_zero_approx():return run.limit_length()
	var front:=INF
	var bias:=1.
	var force:=Vector2.ZERO
	var allies:=0
	var in_lane:=false
	for other in g.foes:
		if other.node==f.node or not _present(other):continue
		var offset:Vector2=g.xz(other.node.position)-p
		var distance2:=offset.length_squared()
		if distance2>4.84 or distance2<.00001:continue
		# A fighter on the other side of a partition occupies a different lane.
		if (g.locals.active or g.expedition.active) and not g.clear_path(p,p+offset,.03):continue
		var depth:=offset.dot(axis)
		var width:=offset.dot(axis.orthogonal())
		var width_limit:float=r+g.body_radius(other.node)+.23
		if not pack and distance2<width_limit*width_limit:
			force-=offset.normalized()*(width_limit-sqrt(distance2))*1.78
		if depth<.03:continue
		allies+=1
		if depth>=front or depth>minf(1.95,gap-.2) or absf(width)>width_limit:continue
		front=depth
		# Clockwise on an exact tie. A third attacker takes the open side.
		bias=-signf(width) if absf(width)>.052 else (1. if allies%2 else -1.)
		in_lane=true
	# A cask can leave a visible gap along a rail which is narrower than
	# a fighter. Steer round its inside edge using the body clearance,
	# even if the thinner line for an attack is already clear.
	if closing and f.kind=="knight" and g.stage==1 and not (g.trail.active
			or g.wild.active or g.locals.active or g.expedition.active or g.siege.active):
		var hit=g.elements.props.obstruction(p,hero,r,true)
		if hit and absf(hit.item.p.y)<g.BANK and g.RAIL-absf(hit.item.p.x)<hit.item.r+2.*r:
			var inner:Vector2=hit.item.p-Vector2(signf(hit.item.p.x)*(hit.item.r+r+.23),0.)
			if absf(p.y-inner.y)>3.:
				return (run+force.limit_length(.85)).limit_length()
			if absf(p.x)>absf(inner.x)+.15:
				inner.y-=signf(axis.y)*(hit.item.r+r+.12)
			else:
				inner.y+=signf(axis.y)*.68
			return (p.direction_to(inner)+force.limit_length(.72)).limit_length()
	if not boss and clear:
		var cover:bool=g.elements.props.obstruction(p,hero,.065)!=null
		if cover or (in_lane and closing):
			var side:=_pass(g,f,p,axis,bias,r)
			if not side.is_zero_approx():
				var move_side:=.92 if cover else lerpf(.96,.53,smoothstep(.72,1.88,front))
				run=run*.45+side*move_side
			elif in_lane:
				# A one-person door has no passing lane. Brake in file.
				run*=smoothstep(r+.41,r+1.05,front)
	return (run+force.limit_length(.85)).limit_length(1.)

# A spare fighter can screen the archer. Keep this out of siege formations
# and the pack movement solver, which already own their lanes.
static func order(g,f:Dictionary,p:Vector2,hero:Vector2,request:Vector2,clear:bool)->Vector2:
	f.cover25=false
	if f.kind=="boss" or f.kind=="archer" or f.has("pack") or not clear or g.siege.active:return request
	var to_hero:=p.direction_to(hero)
	for pool in g.elements.pools:
		if pool.kind=="burn" and p.distance_squared_to(pool.p)<pow(pool.r+.38,2.) and _room(g,p,p+p.direction_to(pool.p)*-.78,.33):
			return -p.direction_to(pool.p)
	# Wounded fighters may give ground only while recovering a swing. A
	# distance-only retreat prevented them from ever entering sword range.
	# Ease to a stop inside the 1.9 m facing radius, then rejoin the queue.
	if f.hp<=f.maximum*.25 and f.attack>0 and f.cool>.60:
		var gap:=p.distance_to(hero)
		if gap<1.9:
			var retreat:=clampf((1.8-gap)*1.9,0.,.72)
			if retreat>.07 and _room(g,p,p-to_hero*.65,.35):return -to_hero*retreat
			return Vector2.ZERO
	if g.state=="block" and to_hero.dot(-g.face)>.44 and p.distance_to(hero)<2.65:
		var arc:=_pass(g,f,p,to_hero,-1.,.35)
		if not arc.is_zero_approx():return (arc*.78+to_hero*.31).limit_length()
	if f.kind!="knight" or f.cool<=.3 or p.distance_to(hero)<2.1:return request
	for ally in g.foes:
		if ally.kind!="archer" or not _present(ally) or ally.wind<=0.:continue
		var shooter:Vector2=g.xz(ally.node.position)
		if shooter.distance_squared_to(p)>8.4:continue
		var seam:=shooter.lerp(hero,.33)+shooter.direction_to(hero).orthogonal()*.82
		if seam.distance_to(hero)<1.95 or not _room(g,p,seam,.35):continue
		f.cover25=true
		f.dir=to_hero
		return p.direction_to(seam)*clampf(p.distance_to(seam),0.,.82)
	return request
