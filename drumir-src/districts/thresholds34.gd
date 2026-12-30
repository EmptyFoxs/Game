extends Node3D

# One batch per visible room, including the entire street. All upright pieces
# stand in the footprint of existing furniture. Traces have no collision.
const Carver=preload("res://districts/insignia34.gd")
var region:int
var room:String
var surface:ShaderMaterial
var doors:={}
var detail:MeshInstance3D
var theme:String
var palette:Array
var floor_material:ShaderMaterial
var dust:Color
var original:Color

func install(parent:Node3D,id:int,kind:String,paint:ShaderMaterial,colours:Array,biome:String):
	name="Thresholds34"
	region=id
	room=kind
	theme=biome
	palette=colours
	surface=paint
	if room=="city":
		for key in preload("res://districts/plans.gd").FRONTS:
			doors[key]=parent.get_node("Front_"+key).transform
	else:
		floor_material=parent.get_node("Paving").material_override
		original=floor_material.get_shader_parameter("dust")
		dust=original
		# Base paving on the two lower tiers lacks both the soot wash and
		# damp masonry. Do not raise its reflectance above the lit worktop.
		if room=="forge":dust=dust.lerp(Color("655858"),.52)
		if room=="cellar":dust=dust.lerp(Color("53626b"),.55)
	parent.add_child(self)

func _ready():
	add_to_group(&"sculpt24")
	refit_sculpt24()

func refit_sculpt24():
	visible=int(get_tree().get_meta(&"sculpt24",1))>=2
	if visible and not detail:
		detail=MeshInstance3D.new()
		detail.name="Marks"
		detail.mesh=Carver.new().build(self)
		detail.material_override=surface
		detail.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(detail)
	if floor_material:
		# Carry the exterior's local masonry into the work room. The
		# underlying floor keeps its normal map, contact shade and grain.
		var stone:=Color(palette[0])
		var timber:Color=Carver.LIVERY[room]
		var tint:=original.lerp(stone,.31).lerp(timber,.36)
		if room=="forge":tint=tint.lerp(Color("635858"),.35)
		if room=="temple":tint=tint.lerp(Color(palette[3]),.19)
		if room=="cellar":tint=tint.lerp(Color("637078"),.42)
		floor_material.set_shader_parameter("dust",tint if visible else dust)
