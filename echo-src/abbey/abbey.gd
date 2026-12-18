extends Node3D

const ARCHITECTURE=preload("res://abbey/stone.res")
const AUTUMN=preload("res://abbey/trees.gd")
const RIVER=preload("res://abbey/river.gd")
const PAVING=preload("res://abbey/flagstones.gdshader")
const STONE=preload("res://abbey/masonry.gdshader")
const FLAME=preload("res://abbey/hearth.gdshader")
const BRAZIERS=[
	Vector2(-3.69,-5.86),Vector2(3.69,-5.86),Vector2(-3.69,5.86),Vector2(3.69,5.86),
	Vector2(-8.9,12.6),Vector2(8.9,15.38),Vector2(-7,-22.71),Vector2(7,-22.71),
	Vector2(-10.4,-14.3),Vector2(10.4,-14.3)
]
# Leave room in the per-mesh light list for the hero and spell effects.
const MAX_HEARTH_LIGHTS := 5
const FADE_WIDTH := 2.5
var lights:Array[OmniLight3D]=[]
var distances:=PackedFloat32Array()
var elapsed:=0.0
var cloud:=NoiseTexture2D.new()

func _ready():
	var noise:=FastNoiseLite.new()
	noise.seed=812
	noise.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency=.025
	noise.fractal_octaves=4
	cloud.width=256
	cloud.height=256
	cloud.noise=noise
	cloud.seamless=true
	cloud.generate_mipmaps=true
	var masonry:=MeshInstance3D.new()
	masonry.name="Аббатство"
	masonry.mesh=ARCHITECTURE
	add_child(masonry)
	var stone:=ShaderMaterial.new()
	stone.shader=STONE
	stone.set_shader_parameter("stone",preload("res://abbey/stone/mossy_rock_diff.webp"))
	stone.set_shader_parameter("stone_n",preload("res://abbey/stone/mossy_rock_nor_gl.webp"))
	stone.set_shader_parameter("stone_arm",preload("res://abbey/stone/mossy_rock_arm.webp"))
	stone.set_shader_parameter("brick",preload("res://abbey/stone/castle_brick_01_diff.webp"))
	stone.set_shader_parameter("brick_n",preload("res://abbey/stone/castle_brick_01_nor_gl.webp"))
	stone.set_shader_parameter("brick_arm",preload("res://abbey/stone/castle_brick_01_arm.webp"))
	for i in ARCHITECTURE.get_surface_count():
		var surface:=ARCHITECTURE.surface_get_name(i)
		match surface:
			"floor":
				var mat:=ShaderMaterial.new()
				mat.shader=PAVING
				mat.set_shader_parameter("paver",preload("res://abbey/stone/rock_tile_floor_diff.webp"))
				mat.set_shader_parameter("nmap",preload("res://abbey/stone/rock_tile_floor_nor_gl.webp"))
				mat.set_shader_parameter("crease_map",preload("res://abbey/stone/rock_tile_floor_arm.webp"))
				mat.set_shader_parameter("seal",preload("res://abbey/stone/rose.webp"))
				mat.set_shader_parameter("grain",preload("res://abbey/stone/mossy_rock_nor_gl.webp"))
				mat.set_shader_parameter("weather",cloud)
				mat.set_shader_parameter("broken",preload("res://abbey/stone/monastery_stone_floor_diff.webp"))
				mat.set_shader_parameter("fault",preload("res://abbey/stone/monastery_stone_floor_nor_gl.webp"))
				mat.set_shader_parameter("stone_arm",preload("res://abbey/stone/monastery_stone_floor_arm.webp"))
				masonry.set_surface_override_material(i,mat)
			"crystal","fire":
				var flame:=StandardMaterial3D.new()
				flame.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
				flame.albedo_color=Color("ed9e59") if surface=="crystal" else Color("ff7d20")
				masonry.set_surface_override_material(i,flame)
			_:
				var variant:=stone.duplicate() as ShaderMaterial
				var mode:int={"abbey":1,"ironwork":2,"drapes":3}.get(surface,0)
				variant.set_shader_parameter("surface_id",mode)
				masonry.set_surface_override_material(i,variant)
	add_child(AUTUMN.new())
	add_child(RIVER.new())
	make_hearths()

func make_hearths():
	distances.resize(BRAZIERS.size())
	var glow:=GradientTexture2D.new()
	glow.width=128
	glow.height=128
	glow.fill=GradientTexture2D.FILL_RADIAL
	glow.fill_from=Vector2(.5,.5)
	glow.fill_to=Vector2(1,.5)
	glow.gradient=Gradient.new()
	glow.gradient.offsets=PackedFloat32Array([0,.1,.23,.53,1])
	glow.gradient.colors=PackedColorArray([Color("fff3aadc"),Color("ffac4b94"),Color("ff862248"),Color("f451181a"),Color("eb430700")])
	var glow_mat:=StandardMaterial3D.new()
	glow_mat.albedo_texture=glow
	glow_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	glow_mat.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	glow_mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	glow_mat.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
	var halo:=QuadMesh.new()
	halo.material=glow_mat
	halo.size=Vector2(3.42,3.42)
	var quad:=QuadMesh.new()
	quad.size=Vector2(1.61,1.84)
	for i in BRAZIERS.size():
		var place:Vector2=BRAZIERS[i]
		var center:=Vector3(place.x,2.19,place.y)
		var flame:=ShaderMaterial.new()
		flame.shader=FLAME
		flame.set_shader_parameter("turbulence",cloud)
		flame.set_shader_parameter("offset",i*.613)
		var fire:=MeshInstance3D.new()
		fire.mesh=quad
		fire.material_override=flame
		fire.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fire.position=center+Vector3.UP*.27
		add_child(fire)
		var flare:=MeshInstance3D.new()
		flare.mesh=halo
		flare.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		flare.position=center
		add_child(flare)
		var lamp:=OmniLight3D.new()
		lamp.visible=false
		lamp.position=center
		lamp.light_color=Color("ff9243")
		lamp.omni_range=5.5
		lamp.omni_attenuation=1.23
		lamp.light_energy=3.0
		lamp.shadow_enabled=false
		lamp.distance_fade_enabled=true
		lamp.distance_fade_begin=24
		lamp.distance_fade_length=6
		lights.append(lamp)
		add_child(lamp)

func _process(delta:float):
	if not is_visible_in_tree():return
	var camera:=get_viewport().get_camera_3d()
	if not camera:return
	# Intersect the view axis with the paving. Distance from the camera
	# itself would favour lamps behind the player in this inclined view.
	var ray:=-camera.global_transform.basis.z
	if ray.y >= -.001:return
	var focus:=to_local(camera.global_position-ray*(camera.global_position.y/ray.y))
	var point:=Vector2(focus.x,focus.z)
	for i in lights.size():
		distances[i]=point.distance_to(BRAZIERS[i])
	var ranked:=distances.duplicate()
	ranked.sort()
	# The sixth nearest lamp determines the moving, continuous fade edge.
	# At a ranking tie both lamps are dark, so a camera pan never pops.
	var edge:=minf(15.0,ranked[MAX_HEARTH_LIGHTS])
	elapsed+=delta
	for i in lights.size():
		var active:=distances[i]<edge
		if lights[i].visible!=active:lights[i].visible=active
		if not active:continue
		var strength:=1.0-smoothstep(edge-FADE_WIDTH,edge,distances[i])
		var t:=elapsed*5.3+i*17.8
		lights[i].light_energy=strength*(3.06+.34*sin(t)+.21*cos(t*2.7))
