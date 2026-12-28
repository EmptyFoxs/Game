extends MeshInstance3D

# The rotor, its runoff and the trace on the river share one clock.  Hidden
# scenes and the two inexpensive presets do not update any shader parameters.
const TIMBER=preload("res://craft24/mill34.gdshader")
const RUNOFF=preload("res://craft24/spill34.gdshader")
const RATE:=.364
var drive:=1.
var speed:=1.
var foam:=1.
var water:ShaderMaterial
var _drips:MeshInstance3D
var _angle:=0.
var _pitch:=0.

func configure(river:ShaderMaterial,spray:Mesh,blades:int):
	water=river
	_pitch=TAU/blades
	if not _drips:
		var timber:=ShaderMaterial.new()
		timber.shader=TIMBER
		timber.set_shader_parameter("oak",preload("res://abbey/wild/weathered_planks_diff.webp"))
		material_override=timber
		_drips=MeshInstance3D.new()
		_drips.name="Runoff"
		_drips.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var liquid:=ShaderMaterial.new()
		liquid.shader=RUNOFF
		_drips.material_override=liquid
		_drips.custom_aabb=AABB(Vector3(-2.7,-2.7,-.85),Vector3(5.4,5.4,1.7))
		_drips.visibility_range_end=26.
		add_child(_drips)
	_drips.mesh=spray
	_sync()

func _sync():
	if not _drips or not water:return
	_drips.visible=speed>.01 and not _drips.get_meta(&"dry34",false)
	_drips.material_override.set_shader_parameter("spin",speed)
	var pulse:=.5+.5*cos((_angle+.96)*TAU/_pitch)
	water.set_shader_parameter("wheel",Vector4(position.x,position.z,foam,pulse))

func _process(dt:float):
	if not is_visible_in_tree():return
	speed=move_toward(speed,clampf(drive,0.,1.),dt*1.7)
	foam=move_toward(foam,speed,dt*.63)
	_angle=fposmod(_angle+RATE*speed*dt,TAU)
	rotation.z=_angle
	_sync()
