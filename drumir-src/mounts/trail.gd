extends MeshInstance3D

# An expanding strip in sea coordinates. Each pair of foam lines remembers
# where it was shed. A turn bends the wake without rotating old waves.
const LIFE:=1.34
const SAMPLE:=.048
const MAX_ROWS:=31
const LEVEL:=-.059
var surface:=ImmediateMesh.new()
var water:=ShaderMaterial.new()
var track:=PackedVector4Array()
var sides:=PackedVector2Array()
var loads:=PackedFloat32Array()
var clock:=0.
var beam:=.6
var length:=1.9

func setup(boat:Node3D,width:float,reach:float,grain:Texture2D):
	beam=width
	length=reach
	name="Foam"
	mesh=surface
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	water.shader=preload("res://wild/wake.gdshader")
	water.set_shader_parameter("grain",grain)
	material_override=water
	boat.add_child(self)
	top_level=true
	global_transform=Transform3D.IDENTITY
	erase()

func erase():
	hide()
	surface.clear_surfaces()
	track.clear()
	sides.clear()
	loads.clear()
	clock=0.

# Heel loads the outside of a turn. Save that imbalance at emission, so
# straightening up never snaps a previously shed wave back to symmetry.
func _row(center:Vector2,port:Vector2,radius:float,t:float,power:float,age:float,load_side:float):
	var p:=center-port*radius*(1.-.19*load_side)
	surface.surface_set_uv2(Vector2(power*(1.-.4*load_side),age))
	surface.surface_set_uv(Vector2(0.,t))
	surface.surface_add_vertex(Vector3(p.x,LEVEL,p.y))
	p=center+port*radius*(1.+.19*load_side)
	surface.surface_set_uv2(Vector2(power*(1.+.4*load_side),age))
	surface.surface_set_uv(Vector2(1.,t))
	surface.surface_add_vertex(Vector3(p.x,LEVEL,p.y))

func advance(dt:float,pos:Vector2,forward:Vector2,power:float,storm:float,load_side:=0.):
	clock+=dt
	var port:=forward.orthogonal()
	load_side=clampf(load_side,-1.,1.)
	while not track.is_empty() and clock-track[-1].z>LIFE:
		track.resize(track.size()-1)
		sides.resize(sides.size()-1)
		loads.resize(loads.size()-1)
	if power>.04:
		var last:=track[0] if not track.is_empty() else Vector4.ZERO
		if track.is_empty() or (clock-last.z>=SAMPLE and pos.distance_squared_to(Vector2(last.x,last.y))>.014):
			track.insert(0,Vector4(pos.x,pos.y,clock,power))
			sides.insert(0,port)
			loads.insert(0,load_side)
			if track.size()>MAX_ROWS:
				track.resize(MAX_ROWS)
				sides.resize(MAX_ROWS)
				loads.resize(MAX_ROWS)
	if track.is_empty():
		if visible:erase()
		return
	show()
	water.set_shader_parameter("storm",storm)
	surface.clear_surfaces()
	surface.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	_row(pos+forward*(.87*length),port,.35*beam,0.,power,0.,0.)
	_row(pos+forward*(.47*length),port,1.27*beam,.09,power,0.,load_side*.5)
	_row(pos,port,1.51*beam,.19,power,0.,load_side)
	for i in track.size():
		var point:=track[i]
		var center:=Vector2(point.x,point.y)
		var age:float=(clock-point.z)/LIFE
		_row(center,sides[i],1.51*beam+age*(1.36+.83*point.w),.19+.81*age,point.w,age,loads[i])
	surface.surface_end()
