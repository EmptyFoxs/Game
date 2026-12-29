extends RefCounted
## Shared centre line in metres for the guide, road surface and verge.
## The guide stops before the gates. Terrain continues to the portals.
const SOUTH:=Vector2(-3.85,14.9)
const NORTH:=Vector2(.48,-19.65)
const WALK:=[SOUTH,Vector2(.32,7.3),Vector2(.32,3.2),Vector2(.73,-.86),
	Vector2(.48,-5.7),Vector2(-.63,-8.5),Vector2(-1.56,-13.36),NORTH]
const DEN:=Vector2(1.2,-25.13)
const SIDE:=[SOUTH,Vector2(-5.71,13.83),Vector2(-7.54,12.38),Vector2(-10.15,12.)]
# A quieter footpath branches off the corner of the orchard.
const FORK:=[Vector2(-2.15,11.8),Vector2(-4.4,12.45),SIDE[2]]

static func center_x(z:float)->float:
	var a:Vector2=WALK[0]
	for i in range(1,WALK.size()+1):
		var b:Vector2=WALK[i] if i<WALK.size() else DEN
		if z>=b.y:return lerpf(a.x,b.x,clampf((z-a.y)/(b.y-a.y),0.,1.))
		a=b
	return DEN.x

static func _distance_sq(p:Vector2,nodes:Array,limit:float)->float:
	for i in range(1,nodes.size()):
		var q:=Geometry2D.get_closest_point_to_segment(p,nodes[i-1],nodes[i])
		limit=minf(limit,q.distance_squared_to(p))
	return limit

static func distance_m(p:Vector2)->float:
	var d:=_distance_sq(p,WALK,INF)
	if p.y< -12.:
		d=minf(d,p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p,NORTH,DEN)))
	elif p.y>4.:
		d=_distance_sq(p,SIDE,d)
		d=_distance_sq(p,FORK,d)
	return sqrt(d)
