extends Node3D
## Static city blocks are individually culled. The armillary, ribbons and
## foliage share one material. All solid footprints use world X / Z metres.
const DISTRICT := preload("res://city/district.scn")
const WALL := preload("res://city/district.gdshader")
const PAVING := preload("res://city/paving.gdshader")
const FLAME := preload("res://abbey/hearth.gdshader")
var solids: Array[Rect2] = []
var material := ShaderMaterial.new()
var floor_material := ShaderMaterial.new()
var focus := Vector2(17, 0)
var lamps: Array[OmniLight3D] = []
var elapsed := 0.0

func _ready():
	var blocks = DISTRICT.instantiate()
	solids.assign(blocks.get_meta("solid_bounds"))
	var paving := floor_material
	paving.shader = PAVING
	paving.set_shader_parameter("paver", preload("res://abbey/stone/monastery_stone_floor_diff.webp"))
	paving.set_shader_parameter("nmap", preload("res://abbey/stone/monastery_stone_floor_nor_gl.webp"))
	paving.set_shader_parameter("crease", preload("res://abbey/stone/monastery_stone_floor_arm.webp"))
	paving.set_shader_parameter("seal", preload("res://abbey/stone/rose.webp"))
	paving.set_shader_parameter("softer", preload("res://abbey/wild/aerial_grass_rock_diff.webp"))
	paving.set_shader_parameter("rock", preload("res://abbey/stone/rock_tile_floor_diff.webp"))
	material.shader = WALL
	material.set_shader_parameter("stone", preload("res://abbey/stone/castle_brick_01_diff.webp"))
	material.set_shader_parameter("relief", preload("res://abbey/stone/castle_brick_01_nor_gl.webp"))
	material.set_shader_parameter("plank", preload("res://abbey/wild/weathered_planks_diff.webp"))
	material.set_shader_parameter("pores", preload("res://abbey/stone/rock_tile_floor_diff.webp"))
	for obj in blocks.get_children():
		obj.material_override = paving if obj.name=="Paving" else material
	add_child(blocks)
	_lighting(blocks.get_meta("lamps"))
	set_focus(focus)

func set_focus(point: Vector2):
	focus = point
	if material.shader:
		material.set_shader_parameter("focus",focus)

func _lighting(points: PackedVector3Array):
	var aura := GradientTexture2D.new()
	aura.width = 64
	aura.height = 64
	aura.fill = GradientTexture2D.FILL_RADIAL
	aura.fill_from = Vector2(.5,.5)
	aura.fill_to = Vector2(1,.5)
	aura.gradient = Gradient.new()
	aura.gradient.offsets = PackedFloat32Array([0,.12,.32,.7,1])
	aura.gradient.colors = PackedColorArray([Color("fff097df"), Color("ffaf48a4"), Color("ee902246"), Color("c7481013"), Color("9a441400")])
	var glow := StandardMaterial3D.new()
	glow.albedo_texture = aura
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	var quad := QuadMesh.new()
	quad.size = Vector2(1.84,1.84)
	quad.material = glow
	for point in points:
		var inst := MeshInstance3D.new()
		inst.mesh = quad
		inst.position = point
		inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(inst)
		_light(point, Color("ffad54"),3.65,1.88)
	_light(Vector3(0,2.35,0), Color("62fbff"),4.55,3.8)
	_light(Vector3(-11.28,1.61,5.98), Color("ff6621"),4.33,4.2)
	var turb := FastNoiseLite.new()
	turb.seed = 572
	turb.frequency = .024
	var tex := NoiseTexture2D.new()
	tex.seamless = true
	tex.noise = turb
	tex.width = 128
	tex.height = 128
	var fire := ShaderMaterial.new()
	fire.shader = FLAME
	fire.set_shader_parameter("turbulence",tex)
	var glow_mesh := QuadMesh.new()
	glow_mesh.size = Vector2(1.1,1.24)
	glow_mesh.material = fire
	var hearth := MeshInstance3D.new()
	hearth.position = Vector3(-11.28,1.39,5.5)
	hearth.mesh = glow_mesh
	hearth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(hearth)

func _light(point: Vector3, color: Color, radius: float, intensity: float):
	var lamp := OmniLight3D.new()
	lamp.light_color = color
	lamp.omni_range = radius
	lamp.omni_attenuation = 1.18
	lamp.position = point
	lamp.set_meta("energy",intensity)
	lamp.visible = false
	add_child(lamp)
	lamps.append(lamp)

func _process(dt):
	if not is_visible_in_tree() or lamps.size()<4:return
	elapsed += dt
	var distances := PackedFloat32Array()
	for lamp in lamps:
		distances.append(focus.distance_to(Vector2(lamp.position.x,lamp.position.z)))
	var ordered := distances.duplicate()
	ordered.sort()
	var limit := minf(13.0,ordered[3])
	for i in lamps.size():
		var lamp := lamps[i]
		var power := 1.-smoothstep(limit-2.8,limit,distances[i])
		lamp.visible = power>.002
		if lamp.visible:
			var flicker := 1.+.103*sin(elapsed*5.25+float(i))
			lamp.light_energy = float(lamp.get_meta("energy"))*power*flicker*lerpf(.65,1.32,twilight)

# One draw call for windblown leaves. Lower tiers can suppress it entirely.
var leaves:MultiMeshInstance3D
var dust:=ShaderMaterial.new()
var twilight:=0.
var previous_focus:=Vector2.ZERO
var gust:=0.
func autumn():
	var field:=MultiMesh.new()
	field.transform_format=MultiMesh.TRANSFORM_3D
	field.use_custom_data=true
	var quad:=QuadMesh.new()
	dust.shader=preload("res://city/leaves.gdshader")
	quad.material=dust
	field.mesh=quad
	field.instance_count=108
	field.custom_aabb=AABB(Vector3(-37,-1,-34),Vector3(74,8,68))
	var rng:=RandomNumberGenerator.new()
	rng.seed=417
	for i in field.instance_count:
		field.set_instance_transform(i,Transform3D.IDENTITY)
		field.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
	leaves=MultiMeshInstance3D.new()
	leaves.multimesh=field
	leaves.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(leaves)
	previous_focus=focus

func daylight(dark:float,gold:float,detail:int,dt:float):
	if leaves==null and detail>0:autumn()
	twilight=dark
	material.set_shader_parameter("dusk",dark)
	floor_material.set_shader_parameter("dusk",dark)
	floor_material.set_shader_parameter("sunset",gold)
	if not leaves:return
	leaves.visible=detail>0
	if not leaves.visible:return
	leaves.multimesh.visible_instance_count=108 if detail>=2 else 60
	gust=move_toward(gust,clampf(focus.distance_to(previous_focus)/maxf(.001,dt*3.6),0.,1.),dt*4.)
	previous_focus=focus
	dust.set_shader_parameter("breeze",gust)
	dust.set_shader_parameter("focus",focus)
	dust.set_shader_parameter("time_of_day",elapsed)
	dust.set_shader_parameter("dusk",dark)
