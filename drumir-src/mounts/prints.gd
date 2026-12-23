extends MultiMeshInstance3D

# Fixed-size pool. One mesh contains a horizontal print and a puff that
# faces the camera. Only a new contact or an expired stamp touches the pool.
const COUNT:=20
const LIFE:=1.75
var clock:=0.
var cursor:=0
var stamps:=0
var until:=PackedFloat32Array()
var surface:=ShaderMaterial.new()

func setup(parent:Node3D,sole:=0):
	name="Footprints" if sole==1 else "Hoofprints"
	parent.add_child(self)
	top_level=true
	global_transform=Transform3D.IDENTITY
	extra_cull_margin=1.
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var data:=[]
	data.resize(Mesh.ARRAY_MAX)
	var points:=PackedVector3Array()
	var uv:=PackedVector2Array()
	for layer in 3:
		var span:=Vector2(.14,.21) if sole==1 else Vector2(.12,.14)
		if layer==2:span=Vector2(.45,.45)
		for corner in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,-1),Vector2(1,1),Vector2(-1,1)]:
			points.append(Vector3(corner.x*span.x,float(layer),corner.y*span.y))
			uv.append(corner)
	data[Mesh.ARRAY_VERTEX]=points
	data[Mesh.ARRAY_TEX_UV]=uv
	var stamp:=ArrayMesh.new()
	stamp.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	surface.shader=preload("res://mounts/prints.gdshader")
	surface.set_shader_parameter("sole",sole)
	material_override=surface
	multimesh=MultiMesh.new()
	multimesh.transform_format=MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data=true
	multimesh.mesh=stamp
	multimesh.instance_count=COUNT
	until.resize(COUNT)
	reset()

func reset():
	clock=0.
	cursor=0
	stamps=0
	until.fill(0.)
	multimesh.visible_instance_count=0

func advance(dt:float):
	if dt==0.:
		reset()
		return
	if multimesh.visible_instance_count==0:return
	clock+=dt
	surface.set_shader_parameter("clock",fposmod(clock,16.))
	var live:=false
	for i in multimesh.visible_instance_count:
		if until[i]<=0.:continue
		if until[i]>clock:live=true
		else:
			until[i]=0.
			multimesh.set_instance_custom_data(i,Color(0,0,0,0))
	if not live:reset()

func strike(t:Transform3D,speed:float,wet:float,snow:float):
	surface.set_shader_parameter("clock",fposmod(clock,16.))
	multimesh.set_instance_transform(cursor,t)
	multimesh.set_instance_custom_data(cursor,Color(fposmod(clock,16.),clampf(speed*.136,.16,1.),wet,snow))
	until[cursor]=clock+LIFE
	stamps+=1
	cursor=(cursor+1)%COUNT
	multimesh.visible_instance_count=mini(stamps,COUNT)
