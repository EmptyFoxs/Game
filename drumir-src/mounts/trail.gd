extends MeshInstance3D

# Each pair of foam lines remembers where it was shed in sea coordinates.
const LIFE:=1.34
const SAMPLE:=.048
const MAX_ROWS:=31
const LEVEL:=-.059
var surface:=ImmediateMesh.new()
var water:=ShaderMaterial.new()
var track:=PackedVector4Array()
var sides:=PackedVector2Array()
var loads:=PackedFloat32Array()
var limits:=PackedVector2Array()
var clock:=0.
var beam:=.6
var length:=1.9
var coast
var retro:=false
var light:=Vector3.ONE
var connected:=false
var vertices:=0
var left:Vector2
var right:Vector2

func setup(boat:Node3D,width:float,reach:float,grain:Texture2D):
	beam=width
	length=reach
	name="Foam"
	mesh=surface
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	water.shader=preload("res://wild/wake.gdshader")
	water.set_shader_parameter("grain",grain)
	water.set_shader_parameter("span",Vector2(beam,length))
	material_override=water
	boat.add_child(self)
	top_level=true
	global_transform=Transform3D.IDENTITY
	erase()

func set_water(data,quality:int,tint=null):
	if coast!=data:
		coast=data
		erase()
	if retro!=(quality==0):
		retro=quality==0
		water.set_shader_parameter("retro",retro)
	if tint is Vector3 and light!=tint:
		light=tint
		water.set_shader_parameter("sea_light",light)

func erase():
	hide()
	surface.clear_surfaces()
	track.clear()
	sides.clear()
	loads.clear()
	limits.clear()
	clock=0.
	vertices=0

# Find the first bank, including narrow headlands. Historical rows only
# probe once at emission, out to their maximum possible expansion.
func _reach(center:Vector2,dir:Vector2,limit:float)->float:
	var low:=0.
	while low<limit:
		var high:=minf(low+.76,limit)
		if coast.land(center+dir*high):
			for i in 4:
				var mid:float=(high+low)*.5
				if coast.land(center+dir*mid):high=mid
				else:low=mid
			return maxf(0.,low-.08)
		low=high
	return limit

func _bounds(center:Vector2,axis:Vector2,limit:float)->Vector2:
	if coast==null:return Vector2.ONE*limit
	if coast.land(center):return Vector2.ZERO
	return Vector2(_reach(center,-axis,limit),_reach(center,axis,limit))

# Two neighbouring cross sections meet at the inside of a bend. Keep
# each side short of that point, letting the outer crest continue to fan.
func _bend(idx:int,delta:Vector2,other:Vector2):
	var cross:=sides[idx].cross(other)
	if absf(cross)<.001:return
	var meet:=delta.cross(other)/cross
	var edge:=limits[idx]
	if meet<0.:edge.x=minf(edge.x,-meet*.91)
	else:edge.y=minf(edge.y,meet*.91)
	limits[idx]=edge

func _point(p:Vector2):
	surface.surface_add_vertex(Vector3(p.x,LEVEL,p.y))
	vertices+=1

func _row(center:Vector2,port:Vector2,radius:float,t:float,power:float,age:float,load_side:float,limit:Vector2):
	if limit.is_zero_approx():
		connected=false
		return
	if vertices==0:surface.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var half_width:=Vector2(1.-.27*load_side,1.+.27*load_side)*radius
	var widths:=half_width.min(limit)
	var a:=center-port*widths.x
	var b:=center+port*widths.y
	# Never bridge an abrupt reversal, a dry row or a self-intersection.
	# Repeat both endpoints to restart the strip inside the same draw.
	if vertices>0 and (not connected or (right-left).cross(a-left)>=0. or (b-a).cross(right-a)<=0.):
		_point(right)
		_point(a)
	surface.surface_set_uv2(Vector2(power*(1.-.48*load_side),age))
	surface.surface_set_uv(Vector2(.5-.5*widths.x/half_width.x,t))
	_point(a)
	surface.surface_set_uv2(Vector2(power*(1.+.48*load_side),age))
	surface.surface_set_uv(Vector2(.5+.5*widths.y/half_width.y,t))
	_point(b)
	left=a
	right=b
	connected=true

func _shorten(count:int):
	track.resize(count)
	sides.resize(count)
	loads.resize(count)
	limits.resize(count)

func advance(dt:float,pos:Vector2,forward:Vector2,power:float,storm:float,load_side:=0.):
	clock+=dt
	var port:=forward.orthogonal()
	load_side=clampf(load_side,-1.,1.)
	while not track.is_empty() and clock-track[-1].z>LIFE:
		_shorten(track.size()-1)
	if power>.04:
		var last:=track[0] if not track.is_empty() else Vector4.ZERO
		var delta:=pos-Vector2(last.x,last.y)
		if track.is_empty() or (clock-last.z>=(.062 if retro else SAMPLE) and delta.length_squared()>.014):
			track.insert(0,Vector4(pos.x,pos.y,clock,power))
			sides.insert(0,port)
			loads.insert(0,load_side)
			limits.insert(0,_bounds(pos,port,1.27*(1.51*beam+1.36+.83*power)))
			if track.size()>1:
				_bend(0,-delta,sides[1])
				_bend(1,delta,port)
			if track.size()>MAX_ROWS:_shorten(MAX_ROWS)
	if track.is_empty():
		if visible:erase()
		return
	show()
	water.set_shader_parameter("keel",Vector4(pos.x,pos.y,forward.x,forward.y))
	water.set_shader_parameter("storm",storm)
	surface.clear_surfaces()
	connected=false
	vertices=0
	# Once the boat stops, let the old wake spread and decay independently.
	if power>.01:
		var bow:=pos+forward*(.87*length)
		var shoulder:=pos+forward*(.47*length)
		_row(bow,port,.35*beam,0.,power,0.,0.,_bounds(bow,port,.35*beam))
		_row(shoulder,port,1.27*beam,.09,power,0.,load_side*.5,_bounds(shoulder,port,1.45*beam))
		_row(pos,port,1.51*beam,.19,power,0.,load_side,_bounds(pos,port,1.92*beam))
	for i in track.size():
		var point:=track[i]
		var center:=Vector2(point.x,point.y)
		if i==0 and power>.01 and center.distance_squared_to(pos)<.005:continue
		var age:float=(clock-point.z)/LIFE
		var reach:=1.51*beam+age*(1.36+.83*point.w)
		_row(center,sides[i],reach,.19+.81*age,point.w,age,loads[i],limits[i])
	if vertices==0:return
	while vertices<4:_point(right)
	surface.surface_end()
