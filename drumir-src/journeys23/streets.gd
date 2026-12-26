extends RefCounted
# All actors and physical projectiles use the same footprints. The broad phase
# lives on 16m cells. The finer planning grid is only filled when a route is blocked.
const BOUNDS=110.
const CELL=16.
var blocks:Array=[]
var bins:Dictionary={}
var grid:AStarGrid2D
var paths:Dictionary={}

func init_streets(items:Array):
	blocks=items.duplicate()
	bins.clear()
	paths.clear()
	grid=null
	for r in blocks:
		var lo:=bucket(r.position-Vector2.ONE)
		var hi:=bucket(r.end+Vector2.ONE)
		for x in range(lo.x,hi.x+1):
			for y in range(lo.y,hi.y+1):
				var cell:=Vector2i(x,y)
				if not bins.has(cell):bins[cell]=[]
				bins[cell].append(r)

func bucket(p:Vector2)->Vector2i:return Vector2i((p/CELL).floor())

func inside(p:Vector2,r:float)->bool:
	if maxf(absf(p.x),absf(p.y))>BOUNDS-r:return false
	var cell:=bucket(p)
	if bins.has(cell):
		for box:Rect2 in bins[cell]:
			if box.grow(r).has_point(p):return false
	return true

func clear_path(a:Vector2,b:Vector2,r:float)->bool:
	if not inside(a,r) or not inside(b,r):return false
	var lo:=bucket(a.min(b))
	var hi:=bucket(a.max(b))
	for x in range(lo.x,hi.x+1):
		for y in range(lo.y,hi.y+1):
			var key:=Vector2i(x,y)
			if not bins.has(key):continue
			for box:Rect2 in bins[key]:
				var rect:=box.grow(r)
				if a.max(b).x<rect.position.x or a.min(b).x>rect.end.x or a.max(b).y<rect.position.y or a.min(b).y>rect.end.y:continue
				var normal:=(b-a).orthogonal()
				if absf(normal.dot(a-rect.get_center()))<=normal.abs().dot(rect.size)*.5:return false
	return true

func slide(p:Vector2,delta:Vector2,r:float)->Vector2:
	var count:=maxi(1,ceili(delta.length()/.19))
	var part:=delta/count
	for i in count:
		var next:=p+part
		if inside(next,r):p=next
		else:
			var x:=Vector2(next.x,p.y)
			if inside(x,r):p=x
			var y:=Vector2(p.x,next.y)
			if inside(y,r):p=y
	return p

func _planner():
	grid=AStarGrid2D.new()
	grid.region=Rect2i(-54,-54,109,109)
	grid.cell_size=Vector2(2.,2.)
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for box:Rect2 in blocks:
		var lo:=Vector2i(((box.position-Vector2.ONE*.9)/2.).ceil())
		var hi:=Vector2i(((box.end+Vector2.ONE*.9)/2.).floor())
		if hi.x>=lo.x and hi.y>=lo.y:grid.fill_solid_region(Rect2i(lo,hi-lo+Vector2i.ONE))

func _near(p:Vector2,r:float)->Vector2i:
	var id:=Vector2i((p*.5).round()).clamp(Vector2i(-54,-54),Vector2i(54,54))
	if not grid.is_point_solid(id) and clear_path(p,Vector2(id)*2,r):return id
	var best:=id
	var dist:=INF
	for step in range(1,5):
		for x in range(-step,step+1):
			for y in range(-step,step+1):
				if maxi(absi(x),absi(y))<step:continue
				var q:=id+Vector2i(x,y)
				if not grid.region.has_point(q) or grid.is_point_solid(q):continue
				var at:=Vector2(q)*2.
				if p.distance_squared_to(at)<dist and clear_path(p,at,r):
					best=q
					dist=p.distance_squared_to(at)
		if dist<INF:break
	return best

func towards(pos:Vector2,to:Vector2,r:float)->Vector2:
	if clear_path(pos,to,r):return pos.direction_to(to)
	if grid==null:_planner()
	var start:=_near(pos,r)
	var end:=_near(to,r)
	var key:=Vector4i(start.x,start.y,end.x,end.y)
	if not paths.has(key):
		if paths.size()>=112:paths.clear()
		paths[key]=grid.get_point_path(start,end,true)
	var road:PackedVector2Array=paths[key]
	for i in range(mini(10,road.size()-1),-1,-1):
		if pos.distance_squared_to(road[i])>.03 and clear_path(pos,road[i],r):return pos.direction_to(road[i])
	return pos.direction_to(to)
