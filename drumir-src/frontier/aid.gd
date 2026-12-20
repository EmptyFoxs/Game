extends RefCounted

# A short, depth-tested path links the helper to the ally or foe that got the
# effect. The trail declines from the point of origin after impact.
var node:MeshInstance3D
var surface:ImmediateMesh
var material:StandardMaterial3D
var start:=Vector3.ZERO
var finish:=Vector3.ZERO
var tint:=Color.WHITE
var support:=false
var age:=1.
var duration:=.5

func show(actor,source:Vector3,target:Vector3,color:Color,help:bool):
	if DisplayServer.get_name()=="headless":return
	if not is_instance_valid(node):
		node=MeshInstance3D.new()
		actor.add_child(node)
		node.top_level=true
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		surface=ImmediateMesh.new()
		material=StandardMaterial3D.new()
		material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		material.vertex_color_use_as_albedo=true
		material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		material.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
		material.cull_mode=BaseMaterial3D.CULL_DISABLED
		node.mesh=surface
		node.material_override=material
	node.global_transform=Transform3D(Basis.IDENTITY,source)
	node.show()
	start=Vector3.ZERO
	finish=target-source
	tint=color
	support=help
	age=0.
	duration=.56 if help else .36
	update(0.)

func update(dt:float):
	if age>=duration or not is_instance_valid(node):return
	age+=dt
	surface.clear_surfaces()
	if age>=duration:
		node.hide()
		return
	var u:=age/duration
	var side:=finish.cross(Vector3.UP).normalized()
	var lift:=minf(1.3,.23*finish.length()) if support else .14
	for j in 3:
		surface.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in 17:
			var t:=lerpf(maxf(0.,u*1.21-.21),minf(1.,.55+u*2.5),i/16.)
			var a:=TAU*(t*1.32-u+j*.333)
			var crest:=sin(PI*t)
			var pos:=start.lerp(finish,t)+Vector3.UP*(lift*crest)
			if j>0:pos+=(side*cos(a)+Vector3.UP*sin(a))*crest*(.16 if support else .086)
			var wobble:=.01+.044*sin(PI*(i/16.))*(1.-u)
			var col:=tint.lerp(Color.WHITE,.69) if j==0 else tint
			col.a=(1.-u)*(.84 if j==0 else .53)
			surface.surface_set_color(col)
			var offset:=(Vector3.UP if j==0 else side)*wobble
			surface.surface_add_vertex(pos-offset)
			surface.surface_set_color(col)
			surface.surface_add_vertex(pos+offset)
		surface.surface_end()
