extends RefCounted

const Carver=preload("res://biome28/arcade.gd")
const Wheel=preload("res://craft24/mill.gd")
const Wall=preload("res://city/district.gdshader")
const Street=preload("res://districts/paving.gdshader")

var models:={}
var watermill:ShaderMaterial
var _river:ShaderMaterial

func _model(key:String,where:String,g,detail:int)->Mesh:
	if not models.has(key):
		if models.size()>=10:models.erase(models.keys()[0])
		models[key]=Carver.new().build(where,g,detail)
	return models[key]

func _layer(owner:Node3D,where:String,surface:ShaderMaterial,g,detail:int,key:String):
	if not is_instance_valid(owner) or owner.is_queued_for_deletion() or not surface:return
	surface.set_shader_parameter("craft24",detail)
	var node:=owner.get_node_or_null("Relief24") as MeshInstance3D
	if detail<2:
		if node:node.hide()
		return
	if not node:
		node=MeshInstance3D.new()
		node.name="Relief24"
		owner.add_child(node)
	node.show()
	node.material_override=surface
	node.mesh=_model("%s/%s/%d"%[where,key,detail],where,g,detail)
	node.visibility_range_end=44. if detail==3 else 36.
	node.visibility_range_end_margin=2.
	if where=="crossing":
		var wheel:=node.get_node_or_null("Mill") as MeshInstance3D
		if not wheel:
			wheel=Wheel.new()
			wheel.name="Mill"
			wheel.position=Carver.AXLE
			node.add_child(wheel)
		var id:="mill%d"%detail
		if not models.has(id):models[id]=Carver.new().wheel(detail)
		wheel.mesh=models[id]
		var spray:="spray%d"%detail
		if not models.has(spray):models[spray]=Carver.new().runoff(detail)
		wheel.configure(_river,models[spray],Carver.paddles(detail))
		wheel.visibility_range_end=node.visibility_range_end

func apply(g,detail:int):
	if g.in_city and is_instance_valid(g.town.root):
		var r=g.town.root
		r.floor_material.set_shader_parameter("craft24",detail)
		_layer(r,"gate",r.material,g,detail,"east")
	elif g.locals.active and is_instance_valid(g.locals.root):
		var l=g.locals
		if l.kind=="dungeon" and l.hollows and l.data.has("start"):
			var layout:="%s/%s"%[l.data.start,l.data.get("gate",Rect2())]
			_layer(l.root,"crypt",l.hollows._material,g,detail,layout)
			l.hollows.sluice_detail(detail)
		else:
			var facade:ShaderMaterial
			for node in l.root.get_children():
				if node is MeshInstance3D and node.material_override is ShaderMaterial:
					var mat:ShaderMaterial=node.material_override
					if mat.shader==Wall:facade=mat
					if mat.shader==Wall or mat.shader==Street:mat.set_shader_parameter("craft24",detail)
			if l.kind=="city" and facade:
				_facades(l,detail)
				_layer(l.root,"ward",facade,g,detail,str(l.region))
	elif g.wild.active:
		g.wild.places._material.set_shader_parameter("craft24",detail)
		g.wild.gates.detail(g.wild,detail)
	elif is_instance_valid(g.abbey) and g.abbey.visible:
		for label in ["River","Meadow","HuntingGrounds"]:
			var node=g.abbey.find_child(label,true,false)
			if node is MeshInstance3D and node.material_override is ShaderMaterial:
				node.material_override.set_shader_parameter("craft24",detail)
				if label=="River":_river=node.material_override
		if not watermill:
			watermill=preload("res://wild/places.gd").new()._material
			watermill.set_shader_parameter("focus",Vector2(131,155))
		_layer(g.abbey,"crossing",watermill,g,detail,"river")
		g.wheel34.quality(g,detail)

const Roof=preload("res://craft24/roofs.gd")
const Market=preload("res://craft24/market.gd")
const Wards=preload("res://districts/wards.gd")
const BUILDINGS={"Front_house":"house","Front_inn":"inn","Front_stable":"stable","Front_cellar":"cellar","Front_forge":"smithy"}
const REGION_ROOFS=[0,7,8,9,10,11,12,15,20,21,22,25]

# Keep variants with the loaded district. Discarding its scene releases
# them together, including the baseline meshes for the two lower presets.
func _facades(l,detail:int):
	for key:String in BUILDINGS.keys()+["Procession"]:
		var node=l.root.get_node_or_null(key)
		if node is not MeshInstance3D:continue
		if key=="Procession":
			if l.region not in [0,7,15,34]:continue
		elif l.region not in REGION_ROOFS:continue
		if not node.has_meta("levels24"):
			if detail<2:continue
			node.set_meta("levels24",{0:node.mesh})
		var variants:Dictionary=node.get_meta("levels24")
		var tier:=detail if detail>1 else 0
		if tier not in variants:
			if key=="Procession":
				var market=Market.new()
				market.fine=tier==3
				var model=market.build_street(l.region)
				variants[tier]=model
			else:
				var house=Roof.new()
				house.province=l.region
				house.fine=tier==3
				variants[tier]=house.build(Wards.LIST[l.region][1],Wards.LIST[l.region][3],BUILDINGS[key])
		node.mesh=variants[tier]
