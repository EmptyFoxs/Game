extends RefCounted
var craft=preload("res://craft24/layer.gd").new()
var post:MeshInstance3D
var mat:ShaderMaterial
var decor=preload("res://light22/props.gd").new()
var gear=preload("res://light22/hero.gd").new()
var nature=preload("res://light22/biome.gd").new()
var owner_id:=0
var last:=-1

func apply(g,detail:int,level:int):
	var tree:SceneTree=g.get_tree()
	if tree and tree.get_meta(&"rounded23",true)!=(detail>0):
		tree.set_meta(&"rounded23",detail>0)
		tree.call_group(&"armour23",&"refit_armour23")
	var s:DirectionalLight3D=g.sun
	s.shadow_enabled=level>0
	s.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL if level==1 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	s.directional_shadow_max_distance=24. if level==1 else [26.,40.,47.,54.][detail]
	s.shadow_normal_bias=.75 if detail==0 else .95
	s.shadow_bias=.024 if detail==0 else .035
	if level==2 and detail>=2 and not g.has_meta(&"legacy_light34") and g.stage==1 and is_instance_valid(g.abbey) and g.abbey.visible:
		s.directional_shadow_max_distance=32.
		s.shadow_normal_bias=.98
		s.shadow_bias=.058
	if not is_instance_valid(g.hero):return
	# Roll off snow, water and enamel with the environmental filmic curve.
	# Outdoor weather uses its own environment. Never leave the setting behind.
	var env:Environment=g.camera.environment if g.camera.environment else g.get_world_3d().environment
	if env:
		var region_view:bool=g.wild.active or (g.locals.active and g.locals.kind=="city")
		env.tonemap_white=(2.25 if detail==0 else 1.13) if region_view else 1.
	if not is_instance_valid(post):
		post=MeshInstance3D.new()
		post.name="MaterialContrast"
		var plane:=QuadMesh.new()
		plane.size=Vector2(2.,2.)
		mat=ShaderMaterial.new()
		mat.shader=preload("res://light22/surface.gdshader")
		mat.render_priority=-128
		plane.material=mat
		post.mesh=plane
		post.extra_cull_margin=3000.
		post.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.add_child(post)
	post.visible=detail>0
	mat.set_shader_parameter("detail",.36 if detail==1 else (.25 if g.stage==1 else .43))
	mat.set_shader_parameter("taps",0 if level==0 else (4 if level==1 else (7 if detail==1 else 14)))
	gear.apply(g,detail>0)
	if tree and tree.get_meta(&"sculpt24",1)!=detail:
		tree.set_meta(&"sculpt24",detail)
		tree.call_group(&"sculpt24",&"refit_sculpt24")
	decor.shadows34(0 if g.has_meta(&"legacy_light34") else level)
	if last==detail and owner_id==g.hero.get_instance_id():return
	# A billboard close to the camera could cover the image with an additive halo.
	# Reduce the alpha at the light itself, before transparent geometry is drawn.
	for parent in [g.abbey, g.town.root]:
		if not is_instance_valid(parent):continue
		for node in parent.get_children():
			if not (node is MeshInstance3D and node.mesh is QuadMesh):continue
			var m=node.mesh.material
			if m is StandardMaterial3D and m.blend_mode==BaseMaterial3D.BLEND_MODE_ADD:
				m.albedo_color=Color(1.,1.,1.,.115 if detail>0 else .19)
			if node.material_override is ShaderMaterial and node.material_override.shader==preload("res://abbey/hearth.gdshader"):
				node.material_override.set_shader_parameter("glow22",.79 if detail>0 else .8)
	owner_id=g.hero.get_instance_id()
	last=detail
	decor.apply(g,detail>0)
	nature.apply(g,detail>0)
	craft.apply(g,detail)
	if g.bridge28._game==g:g.bridge28.surfaces34()
