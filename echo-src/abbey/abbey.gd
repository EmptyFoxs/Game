extends Node3D

# Vertices, normals and hand-coloured stone inlays are baked into eight surfaces.
# All of the static masonry shares one geometry resource.
const ARCHITECTURE = preload("res://abbey/stone.res")
const AUTUMN = preload("res://abbey/trees.gd")
const RIVER = preload("res://abbey/river.gdshader")
const BRAZIERS = [
	Vector2(-3.69, -5.86),Vector2(3.69, -5.86), Vector2(-3.69, 5.86),Vector2(3.69, 5.86),
	Vector2(-8.9, 12.6),Vector2(8.9, 15.38),Vector2(-7, -22.71),Vector2(7, -22.71),
	Vector2(-10.4, -14.3),Vector2(10.4, -14.3)
]
var flames: MultiMesh
var lights: Array[OmniLight3D] = []
var elapsed := 0.0

func _ready() -> void:
	var stone := MeshInstance3D.new()
	stone.name = "Abbey"
	stone.mesh = ARCHITECTURE
	add_child(stone)
	var weathered := StandardMaterial3D.new()
	weathered.cull_mode = BaseMaterial3D.CULL_DISABLED
	weathered.vertex_color_use_as_albedo = true
	weathered.vertex_color_is_srgb = true
	weathered.roughness = 0.89
	weathered.uv1_triplanar = true
	weathered.uv1_scale = Vector3.ONE * 0.24
	var noise := FastNoiseLite.new()
	noise.frequency = 0.087
	noise.fractal_octaves = 4
	var texture := NoiseTexture2D.new()
	texture.width = 256
	texture.height = 256
	texture.noise = noise
	texture.seamless = true
	var ramp := Gradient.new()
	ramp.colors = PackedColorArray([Color("64656c"), Color("cdc9bc"), Color("ffffff")])
	ramp.offsets = PackedFloat32Array([0.12,0.43,0.83])
	texture.color_ramp = ramp
	weathered.albedo_texture = texture
	for i in ARCHITECTURE.get_surface_count():
		var surface := ARCHITECTURE.surface_get_name(i)
		if surface == "fire" or surface == "crystal":
			var warm := surface == "fire"
			var enamel := StandardMaterial3D.new()
			enamel.vertex_color_use_as_albedo = true
			enamel.vertex_color_is_srgb = true
			enamel.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			enamel.emission_enabled = true
			enamel.emission = Color("ff8134") if warm else Color("27bebe")
			enamel.emission_energy_multiplier = 0.75
			stone.set_surface_override_material(i,enamel)
		else:
			stone.set_surface_override_material(i,weathered)
	var grove := AUTUMN.new()
	grove.name = "Autumn"
	add_child(grove)
	_create_water()
	_create_braziers()
	_animate_flames()

func _create_water() -> void:
	var noise := FastNoiseLite.new()
	noise.seed = 341
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.031
	noise.fractal_octaves = 3
	var field := NoiseTexture2D.new()
	field.width = 256
	field.height = 256
	field.noise = noise
	field.seamless = true
	var wet := ShaderMaterial.new()
	wet.shader = RIVER
	wet.set_shader_parameter("flow_texture", field)
	var waves := PlaneMesh.new()
	waves.size = Vector2(90,94)
	waves.subdivide_width = 92
	waves.subdivide_depth = 70
	var river := MeshInstance3D.new()
	river.name = "River"
	river.mesh = waves
	river.material_override = wet
	river.position.y = -2.2
	river.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(river)

func _create_braziers() -> void:
	var cone := CylinderMesh.new()
	cone.top_radius = 0.016
	cone.bottom_radius = 0.5
	cone.height = 1.0
	cone.radial_segments = 5
	cone.rings = 0
	var ember := StandardMaterial3D.new()
	ember.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ember.vertex_color_use_as_albedo = true
	cone.material = ember
	flames = MultiMesh.new()
	flames.transform_format = MultiMesh.TRANSFORM_3D
	flames.use_colors = true
	flames.mesh = cone
	flames.instance_count = BRAZIERS.size() * 9
	var glow := GradientTexture2D.new()
	glow.width=128
	glow.height=128
	glow.fill=GradientTexture2D.FILL_RADIAL
	glow.fill_from=Vector2(.5,.5)
	glow.fill_to=Vector2(1,.5)
	glow.gradient=Gradient.new()
	glow.gradient.offsets=PackedFloat32Array([0,.12,.31,.62,1])
	glow.gradient.colors=PackedColorArray([Color("fff198cc"),Color("ffb43991"),Color("ff7a2867"),Color("f6531826"),Color("eb430700")])
	var glow_mat:=StandardMaterial3D.new()
	glow_mat.albedo_texture=glow
	glow_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	glow_mat.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	glow_mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	glow_mat.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
	var halo:=QuadMesh.new()
	halo.material=glow_mat
	halo.size=Vector2(2.52,2.52)
	var effect := MultiMeshInstance3D.new()
	effect.multimesh = flames
	effect.name = "Fire"
	effect.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(effect)
	for place in BRAZIERS:
		for j in 9:
			var color := Color("ffc24a") if j < 5 else Color("ffda86")
			if j == 0:
				color = Color("fff3a9")
			flames.set_instance_color(BRAZIERS.find(place)*9+j, color)
		var flare:=MeshInstance3D.new()
		flare.mesh=halo
		flare.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		flare.position=Vector3(place.x,2.40,place.y)
		add_child(flare)
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(place.x,2.52,place.y)
		lamp.light_color = Color("ff9f44")
		lamp.omni_range = 5.6
		lamp.omni_attenuation = 1.35
		lamp.light_energy = 3.0
		lamp.shadow_enabled = false
		lamp.distance_fade_enabled = true
		lamp.distance_fade_begin = 26
		lamp.distance_fade_length = 5
		lights.append(lamp)
		add_child(lamp)

func _animate_flames() -> void:
	for i in BRAZIERS.size():
		var pt: Vector2 = BRAZIERS[i]
		var base := Vector3(pt.x,2.05,pt.y)
		var time := elapsed*5.3+i*17.8
		lights[i].light_energy = 2.6 + 0.31*sin(time) + 0.14*cos(time*2.7)
		for j in 9:
			var phase := time*1.6 + 1.7*j
			var outward := Vector3(cos(j*1.59),0,sin(j*1.59))
			var width := 0.28 if j>0 else 0.44
			var height := (0.42 if j>0 else 0.62) + 0.16*sin(phase)
			var origin := base + outward*(0.195 if j>0 else 0.0) + Vector3.UP*height*0.5
			if j>4:
				var t := fposmod(elapsed*1.19 + i*0.19 + j*0.249,1.0)
				width = 0.055*(1.0-t)
				height = width*1.4
				origin += Vector3(0.28,t*1.3,0.2*cos(phase))
			var basis := Basis(Vector3.FORWARD,0.19*sin(phase)+0.135) * Basis.from_scale(Vector3(width,height,width))
			flames.set_instance_transform(i*9+j,Transform3D(basis,origin))

func _process(delta: float) -> void:
	elapsed += delta
	_animate_flames()
