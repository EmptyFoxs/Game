extends RefCounted

const Form=preload("res://wander28/falls_form.gd")
const ROCK=preload("res://wander28/falls_stone.gdshader")
const FLOW=preload("res://wander28/falls_water.gdshader")
const FAR=Vector3(999.,999.,999.)
var _solid:MeshInstance3D
var _sheet:MeshInstance3D
var _stone:ShaderMaterial
var _flow:ShaderMaterial
var _origin:Vector2
var _detail:=false
var _distance:=false
var _initialized:=false
var _tilt:=0.
var _lid:=0.
var _levels:=Vector4(-1.,0.,0.,0.)
var _running:=false
var _sky:=Vector3.ONE
var _last:=FAR
# Two immutable mesh pairs can serve every visit, including a quick return
# while the previous section is still waiting for its end-of-frame free.
static var _pairs:={}

func build(w,parent:Node3D,origin:Vector2,angle:float):
	if is_instance_valid(_solid):_solid.queue_free()
	if is_instance_valid(_sheet):_sheet.queue_free()
	_origin=origin
	_initialized=false
	_stone=ShaderMaterial.new()
	_stone.shader=ROCK
	_stone.set_shader_parameter("rock",preload("res://abbey/stone/mossy_rock_diff.webp"))
	_stone.set_shader_parameter("ridges",preload("res://abbey/stone/mossy_rock_nor_gl.webp"))
	_stone.set_shader_parameter("plank",preload("res://abbey/wild/weathered_planks_diff.webp"))
	_flow=ShaderMaterial.new()
	_flow.shader=FLOW
	_flow.set_shader_parameter("grain",w.scenery.grain())
	_solid=MeshInstance3D.new()
	_solid.name="Hollow28"
	_solid.material_override=_stone
	_sheet=MeshInstance3D.new()
	_sheet.name="Waterfall28"
	_sheet.material_override=_flow
	_sheet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for part:MeshInstance3D in [_solid,_sheet]:
		part.rotation.y=angle
		part.visibility_range_end=44.
		parent.add_child(part)

func _select(detailed:bool):
	_detail=detailed
	if not _pairs.has(detailed):
		_pairs[detailed]=[Form.new().outcrop(detailed),Form.new().current(detailed)]
	_solid.mesh=_pairs[detailed][0]
	_sheet.mesh=_pairs[detailed][1]
	_stone.set_shader_parameter("close_view",detailed)
	_flow.set_shader_parameter("close_view",detailed)

func tick(w,dt:float,opened:bool,looted:bool,small:=0,large:=0):
	if not is_instance_valid(_solid) or _solid.is_queued_for_deletion():return
	var d2:float=w.pos().distance_squared_to(_origin)
	if d2>46.*46. and _initialized:return
	var near:bool=d2<(26.*26. if _distance else 22.*22.)
	_distance=near
	var detailed:bool=near and w.g.detail_quality()>=2
	if not _initialized or detailed!=_detail:_select(detailed)
	var target:Vector3=w.g.hero.position+Vector3.UP*.94 if w.g.hero.visible and near else FAR
	if not _initialized or target!=_last:
		_last=target
		_stone.set_shader_parameter("focus",target)
		_flow.set_shader_parameter("focus",target)
	var sky:Vector3=w.sea.style.get_shader_parameter("sea_light")
	if not _initialized or sky!=_sky:
		_sky=sky
		_flow.set_shader_parameter("sky",sky)
	var runs:bool=w.g.watch.night() or w.climate._rain>.35
	if not _initialized or runs!=_running:
		_running=runs
		_stone.set_shader_parameter("running",runs)
	var u:=1. if opened else 0.
	var v:=1. if looted else 0.
	_tilt=move_toward(_tilt,u,dt*1.6) if _initialized else u
	_lid=move_toward(_lid,v,dt*1.9) if _initialized else v
	var levels:=Vector4(smoothstep(0.,1.,_tilt),smoothstep(0.,1.,_lid),small/3.,large/5.*(1.-_tilt))
	if not _initialized or levels!=_levels:
		_levels=levels
		_stone.set_shader_parameter("mechanism",levels)
		_flow.set_shader_parameter("aperture",levels.x)
	_initialized=true
