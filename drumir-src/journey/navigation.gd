extends RefCounted

# A per-floor grid only exists while somebody needs a route. Walking, rolling,
# projectiles and the planner all share the same door and wall geometry.
var spacing:=.40
var tunnels:=false
var bounds:Rect2
var walls:Array
var grids:={}
func setup(data:Dictionary):
	bounds=data.bounds
	# Cave walls follow integer tile centres. Align the navigation lattice
	# with the cave so even one-tile bends have a walkable centreline.
	tunnels=data.has("traps")
	spacing=.50 if tunnels else .40
	walls=data.walls.duplicate()
	grids.clear()
func valid(p:Vector2,r:float)->bool:
	if not bounds.grow(-r).has_point(p):return false
	for wall:Rect2 in walls:
		if wall.grow(r).has_point(p):return false
	return true
func clear(a:Vector2,b:Vector2,r:float)->bool:
	if not bounds.grow(-r).has_point(a) or not bounds.grow(-r).has_point(b):return false
	for wall:Rect2 in walls:
		if _crosses(wall.grow(r),a,b):return false
	return true
func slide(p:Vector2,delta:Vector2,r:float)->Vector2:
	var n:=maxi(1,ceili(delta.length()/.12))
	var d:=delta/n
	for i in n:
		if valid(p+Vector2(d.x,0),r):p.x+=d.x
		if valid(p+Vector2(0,d.y),r):p.y+=d.y
	return p
func _grid(r:float)->AStarGrid2D:
	var id:=roundi(r*1000)
	if grids.has(id):return grids[id]
	var grid:=AStarGrid2D.new()
	var base:=bounds.grow(-r)
	grid.region=Rect2i(Vector2i.ZERO,Vector2i((base.size/spacing).floor()))
	grid.cell_size=Vector2.ONE*spacing
	grid.offset=(base.position/spacing).ceil()*spacing if tunnels else base.position+Vector2.ONE*(spacing*.5)
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	for rect:Rect2 in walls:
		var b:=rect.grow(r+.02)
		var a:=Vector2i(((b.position-grid.offset)/spacing).ceil())
		var z:=Vector2i(((b.end-grid.offset)/spacing).floor())
		var block:=Rect2i(a,z-a+Vector2i.ONE).intersection(grid.region)
		if block.has_area():grid.fill_solid_region(block)
	grids[id]=grid
	return grid
func _near(grid:AStarGrid2D,p:Vector2,r:float)->Vector2i:
	var home:=Vector2i(((p-grid.offset)/spacing).round())
	var found:=Vector2i(-1,-1)
	var best:=INF
	for n in 6:
		for x in range(-n,n+1):
			for y in range(-n,n+1):
				if maxi(absi(x),absi(y))!=n:continue
				var k:=home+Vector2i(x,y)
				if not grid.region.has_point(k) or grid.is_point_solid(k):continue
				var q:=grid.get_point_position(k)
				var d:=q.distance_squared_to(p)
				if d<best and (not valid(p,r) or clear(p,q,r)):
					best=d
					found=k
		if best<INF:break
	return found
func plan(a:Vector2,b:Vector2,r:=.345)->PackedVector2Array:
	var points:=PackedVector2Array()
	if clear(a,b,r):
		points.append(b)
		return points
	var grid:=_grid(r)
	var start:=_near(grid,a,r)
	var end:=_near(grid,b,r)
	if start.x<0 or end.x<0:return points
	var path:=grid.get_point_path(start,end)
	if path.is_empty():return points
	if valid(b,r):path.append(b)
	var here:=a
	var i:=0
	while i<path.size():
		var j:=i
		while j+1<path.size() and clear(here,path[j+1],r):j+=1
		here=path[j]
		points.append(here)
		i=j+1
	return points
func towards(p:Vector2,to:Vector2,r:float)->Vector2:
	if clear(p,to,r):return p.direction_to(to)
	var route:=plan(p,to,r)
	for q in route:
		if p.distance_to(q)>.08:return p.direction_to(q)
	return Vector2.ZERO

func _crosses(box:Rect2,a:Vector2,b:Vector2)->bool:
	var delta:=b-a
	var lo:=0.
	var hi:=1.
	for axis in 2:
		if absf(delta[axis])<.00001:
			if a[axis]<box.position[axis] or a[axis]>box.end[axis]:return false
			continue
		var t:float=(box.position[axis]-a[axis])/delta[axis]
		var u:float=(box.end[axis]-a[axis])/delta[axis]
		lo=maxf(lo,minf(t,u))
		hi=minf(hi,maxf(t,u))
		if lo>hi:return false
	return true
