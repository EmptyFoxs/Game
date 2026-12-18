extends Node3D

const WATER := preload("res://abbey/river.gdshader")
# Numeric texture baked from the base masonry at y = -2.2, spanning 64 m.
# R = distance to shoreline / 3 m, G = downstream wake, B = flow deflection.
const SHORE := preload("res://abbey/shore.png")

func _ready() -> void:
	var noise := FastNoiseLite.new()
	noise.seed = 341
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.026
	noise.fractal_octaves = 4
	noise.fractal_gain = 0.43
	var turbulence := NoiseTexture2D.new()
	turbulence.width = 256
	turbulence.height = 256
	turbulence.noise = noise
	turbulence.seamless = true
	turbulence.generate_mipmaps = true
	var water := ShaderMaterial.new()
	water.shader = WATER
	water.set_shader_parameter("noise_map", turbulence)
	water.set_shader_parameter("shore_map", SHORE)

	var waves := PlaneMesh.new()
	waves.size = Vector2(92.0, 96.0)
	waves.subdivide_width = 71
	waves.subdivide_depth = 71
	var river := MeshInstance3D.new()
	river.name = "River"
	river.mesh = waves
	river.material_override = water
	river.position.y = -2.2
	river.extra_cull_margin = 0.2
	river.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(river)
