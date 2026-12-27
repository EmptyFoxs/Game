extends RefCounted

# Keep one surface per landmark. When the cell streams back in, reuse both
# the finished mesh and its distance LOD. The district material follows the
# player for wall cutaways. Small route clues need a stable, distant focus.
const Form=preload("res://wander28/log_yard_form.gd")
const NAMES=["CharredHearth","Boatwright","CopperFish","EmbroideredSail","PinCart"]
static var _models:={}
static var _markers:={}
var district:ShaderMaterial

func _material(quality:int,kind:int)->ShaderMaterial:
	if district and kind<2:return district
	if not _markers.has(quality):
		var mat:=ShaderMaterial.new()
		mat.shader=preload("res://city/district.gdshader")
		mat.set_shader_parameter("stone",preload("res://abbey/stone/castle_brick_01_diff.webp"))
		mat.set_shader_parameter("relief",preload("res://abbey/stone/castle_brick_01_nor_gl.webp"))
		mat.set_shader_parameter("plank",preload("res://abbey/wild/weathered_planks_diff.webp"))
		mat.set_shader_parameter("pores",preload("res://abbey/stone/rock_tile_floor_diff.webp"))
		mat.set_shader_parameter("focus",Vector2(10000.,10000.))
		mat.set_shader_parameter("craft24",quality)
		_markers[quality]=mat
	return _markers[quality]

func build(parent:Node3D,quality:int,kind:int)->MeshInstance3D:
	assert(kind>=0 and kind<NAMES.size())
	if not _models.has(kind):_models[kind]=Form.new().model(kind)
	var key:=kind+NAMES.size() if quality>=2 else kind
	if not _models.has(key):_models[key]=Form.new().model(kind,_models[kind])
	var item:=MeshInstance3D.new()
	item.name=NAMES[kind]
	item.mesh=_models[key]
	item.material_override=_material(quality,kind)
	item.visibility_range_end=50. if kind<=2 else 35.
	parent.add_child(item)
	return item
