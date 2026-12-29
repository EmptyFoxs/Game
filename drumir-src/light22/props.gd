extends RefCounted

# Geometry and finish are swapped as a pair. The owners of breakable props
# retain their original transforms, lifetimes, collision and tilt responses.
const Builder=preload("res://light22/props_mesh.gd")
const ORIGINAL:="ultra_props_original"
var changed:Array[WeakRef]=[]
var surfaces:={}
var finish:ShaderMaterial
var streets:MeshInstance3D
var _grade33:=1
var _canopy_level:=0

func shadows34(level:int):
	_canopy_level=level
	if finish:finish.set_shader_parameter("canopy_level",level)

func _mesh(key:String)->ArrayMesh:
	if not surfaces.has(key):
		if not finish:
			finish=ShaderMaterial.new()
			finish.shader=preload("res://light22/props.gdshader")
			finish.set_shader_parameter("canopy_level",_canopy_level)
			finish.set_shader_parameter("grade33",_grade33)
			finish.set_shader_parameter("board",preload("res://abbey/wild/weathered_planks_diff.webp"))
			finish.set_shader_parameter("fibers",preload("res://abbey/wild/weathered_planks_nor_gl.webp"))
			finish.set_shader_parameter("granite",preload("res://abbey/stone/rock_tile_floor_diff.webp"))
			finish.set_shader_parameter("grit",preload("res://abbey/stone/rock_tile_floor_nor_gl.webp"))
		surfaces[key]=Builder.new().build(key,finish)
	return surfaces[key]

func _swap(node:MeshInstance3D,key:String):
	if not is_instance_valid(node) or node.is_queued_for_deletion() or node.has_meta(ORIGINAL):return
	node.set_meta(ORIGINAL,[node.mesh,node.material_override])
	changed.append(weakref(node))
	node.mesh=_mesh(key)
	node.material_override=null

func _restore():
	for ref in changed:
		var node=ref.get_ref()
		if not node or not node.has_meta(ORIGINAL):continue
		var old:Array=node.get_meta(ORIGINAL)
		node.mesh=old[0]
		node.material_override=old[1]
		node.remove_meta(ORIGINAL)
	changed.clear()
	if is_instance_valid(streets):
		streets.hide()
		streets.queue_free()
		streets=null

func apply(g,enabled:bool):
	if not enabled:
		_restore()
		return
	_grade33=g.detail_quality()
	if finish:finish.set_shader_parameter("grade33",_grade33)
	if g.in_city and is_instance_valid(g.town.root):
		if not is_instance_valid(streets) or streets.get_parent()!=g.town.root:
			streets=MeshInstance3D.new()
			streets.name="EastGateStonework"
			streets.mesh=_mesh("City")
			g.town.root.add_child(streets)
		return
	if is_instance_valid(g.abbey) and g.abbey.visible:
		for key in ["BridgeBoards","Footbridge"]:
			_swap(g.abbey.get_node_or_null("GnollHill/"+key),key)
		if finish:
			finish.set_shader_parameter("canopy",g.abbey.cloud)
			if g.wheel34.art:
				g.wheel34.art.upper=finish
				finish.set_shader_parameter("breach34",g.wheel34.outcome in [g.wheel34.PEOPLE,g.wheel34.LOST])
	for item in g.elements.props.items:
		if item.kind in ["oil","water"]:_swap(item.node,item.kind)
	if changed.size()>24:
		for i in range(changed.size()-1,-1,-1):
			if not changed[i].get_ref():changed.remove_at(i)
