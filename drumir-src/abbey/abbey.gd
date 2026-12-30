extends Node3D

const AUTUMN=preload("res://abbey/trees.gd")
const RIVER=preload("res://abbey/river.gd")
const TERRAIN=preload("res://abbey/wild/valley.gd")
const FLAME=preload("res://abbey/hearth.gdshader")
const BRAZIERS=[
	Vector2(-3.85,-5.31),Vector2(4.85,-5.31),Vector2(-3.85,5.31),Vector2(4.85,5.31),
	Vector2(-9.49,10.28),Vector2(-9.49,13.83),Vector2(-1.82,-24.29),Vector2(4.15,-24.29),
	Vector2(-11.49,-16.83),Vector2(-11.49,-10.05)
]
# Leave room in the per-mesh light list for the hero and spell effects.
const MAX_HEARTH_LIGHTS := 5
const FADE_WIDTH := 2.5
var lights:Array[OmniLight3D]=[]
var distances:=PackedFloat32Array()
var elapsed:=0.0
var daylight34:=1.
var glows34:Array[ShaderMaterial]=[]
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
	var hills:=TERRAIN.new()
	hills.build(cloud,BRAZIERS)
	add_child(hills)
	add_child(AUTUMN.new())
	add_child(RIVER.new())
	add_child(preload("res://bank34/bank.gd").new())
	add_child(preload("res://bank34/brink34.gd").new())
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
	var halo:=QuadMesh.new()
	halo.size=Vector2(2.94,2.94)
	var halo_shader:=preload("res://abbey/halo34.gdshader")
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
		var spread:=ShaderMaterial.new()
		spread.shader=halo_shader
		spread.set_shader_parameter("glow",glow)
		flare.material_override=spread
		glows34.append(spread)
		flare.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		flare.position=center
		add_child(flare)
		var lamp:=OmniLight3D.new()
		lamp.visible=false
		lamp.position=center
		lamp.light_color=Color("ff9243")
		lamp.omni_range=5.5
		lamp.omni_attenuation=.69
		lamp.light_energy=1.64
		lamp.light_specular=.14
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
		var distance:=camera.global_position.distance_to(lights[i].global_position)
		var near_fade:=smoothstep(2.,7.,distance)
		glows34[i].set_shader_parameter("strength",lerpf(.36,.71,1.-daylight34)*lerpf(.29,1.,near_fade))
		var active:=distances[i]<edge
		if lights[i].visible!=active:lights[i].visible=active
		if not active:continue
		var strength:=1.0-smoothstep(edge-FADE_WIDTH,edge,distances[i])
		var t:=elapsed*5.3+i*17.8
		var local_energy:=lerpf(1.68,1.04,daylight34)
		lights[i].light_energy=lerpf(.25,1.,near_fade)*strength*(local_energy+.16*sin(t)+.09*cos(t*2.7))
