extends RefCounted

# A small RG atlas per map. Red is a path, green contact shade. Unlike
# superimposed road strips the surface never flickers at junctions.
const GROUND = preload("res://districts/paving.gdshader")
const ROCK = preload("res://abbey/wild/aerial_grass_rock_diff.webp")
const SOIL = preload("res://abbey/wild/forest_floor_diff.webp")
const GRASS = preload("res://abbey/wild/grass_path_3_diff.webp")
const WOOD = preload("res://abbey/wild/weathered_planks_diff.webp")
const WOOD_N = preload("res://abbey/wild/weathered_planks_nor_gl.webp")
const STONE = preload("res://abbey/stone/monastery_stone_floor_diff.webp")
const STONE_N = preload("res://abbey/stone/monastery_stone_floor_nor_gl.webp")
const TILES = preload("res://abbey/stone/rock_tile_floor_diff.webp")
const TILES_N = preload("res://abbey/stone/rock_tile_floor_nor_gl.webp")
const TINT = {
	"city":["99a66b","eed9bb"], "steppe":["d59862","ffca89"],
	"bones":["aa8e81","b3a5a2"], "ruins":["86805a","daaf9a"],
	"shade":["556350","938ca8"], "wood":["74a248","ecbe82"],
	"clay":["be5939","cd8960"], "mine":["80605a","d0a589"],
	"ice":["f3faff","bbcfe9"], "ash":["4b3640","936660"],
	"dock":["ba9b69","c99b7c"], "jade":["73af89","a9dbca"],
	"crystal":["6c6d9a","acc6d9"],"fort":["817a6e","afa8b3"],
	"temple":["c7ab73","ffe6b4"]
}
const RES = 5
var _center: Vector2
var _mask: Image

func _patch(p:Vector2,size:Vector2,c:Color):
	var corner:=Vector2i(((p+_center-size*.5)*RES).round())
	var area:=Rect2i(corner,Vector2i((size*RES).ceil()))
	_mask.fill_rect(area.intersection(Rect2i(Vector2i.ZERO,_mask.get_size())),c)

func _route(a:Vector2,b:Vector2):
	var steps:=ceili(a.distance_to(b)*3.)
	for i in steps+1:
		_patch(a.lerp(b,float(i)/maxi(1,steps)),Vector2(2.2,2.2),Color.RED)

func lay(parent:Node3D,map:Dictionary,theme:String,room:String):
	_center=map.bounds.size*.5+Vector2.ONE*.11
	_mask=Image.create_empty(ceilf(_center.x*2*RES),ceilf(_center.y*2*RES),false,Image.FORMAT_RG8)
	var timber:=room in ["inn","market","house"] or (room.is_empty() and theme=="dock")
	var slate:=room in ["cellar","forge"] or theme in ["ice","crystal","ash","fort","shade","bones"]
	if room.is_empty():
		for site in map.sites:
			if not site.has("node"):
				var dest:Vector2=site.pos
				var turn:=Vector2(dest.x*.44,dest.y*.74)
				_route(Vector2.ZERO,turn)
				_route(turn,dest)
		# Join the arterial roads into a ring, avoiding dead ends behind kiosks.
		var corners:=[Vector2(6,8),Vector2(-6,8),Vector2(-6,-8),Vector2(6,-8)]
		for i in corners.size():_route(corners[i-1],corners[i])
	for rect in map.walls:
		for i in 4:
			var pad:=.21*(4-i)
			_patch(rect.get_center()+Vector2(-.12,.06),rect.size+Vector2.ONE*pad,Color(.45,.2+i*.24,0))
	_mask.resize(_mask.get_width()/3,_mask.get_height()/3,Image.INTERPOLATE_LANCZOS)
	var mat:=ShaderMaterial.new()
	mat.shader=GROUND
	mat.set_shader_parameter("climate",{"ice":1,"ash":2,"shade":3,"bones":3,"crystal":4}.get(theme,0) if room.is_empty() else 0)
	mat.set_shader_parameter("boardwalk",timber)
	mat.set_shader_parameter("tint",Color(TINT[theme][0]))
	mat.set_shader_parameter("dust",Color(TINT[theme][1]) if room.is_empty() else Color("daab86" if timber else "d3c4ae"))
	mat.set_shader_parameter("field", SOIL if theme in ["wood","steppe","mine","clay","ash"] else (GRASS if theme=="city" else ROCK))
	mat.set_shader_parameter("flags",WOOD if timber else (TILES if slate else STONE))
	mat.set_shader_parameter("bumps",WOOD_N if timber else (TILES_N if slate else STONE_N))
	mat.set_shader_parameter("plot",ImageTexture.create_from_image(_mask))
	mat.set_shader_parameter("room",0. if room.is_empty() else 1.)
	var plane:=PlaneMesh.new()
	plane.size=_center*2.
	var inst:=MeshInstance3D.new()
	inst.name="Paving"
	inst.mesh=plane
	inst.material_override=mat
	inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(inst)
