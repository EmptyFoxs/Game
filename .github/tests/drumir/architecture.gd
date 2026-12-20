extends SceneTree

const Streets=preload("res://districts/streets.gd")
const Patterns=preload("res://districts/patterns.gd")
const Wards=preload("res://districts/wards.gd")
const Required=["Piazza","Drift","Verges","Landmark","Paving","ClanStandard",
	"Front_portal","Front_castle","Front_inn","Front_house","Front_forge",
	"Front_stable","Front_market","Front_temple","Front_dungeon","Front_cellar"]
var checks:=0
var failures:=0
var index:=0
var peak_faces:=0
var peak_batches:=0
var tags:={}
var streets:=Streets.new()
var panels:={}
var roofs:={}
var frames:={}

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("_test")

func check(value:bool,what:String):
	checks+=1
	if not value:
		failures+=1
		push_error("%d / %s"%[index,what])

func geometry(place:Node3D):
	var lamps:=0
	var batches:=0
	var triangles:=0
	for child in place.get_children():
		if child is OmniLight3D:
			lamps+=1
			check(not child.shadow_enabled,"no point shadow maps")
		if not child is MeshInstance3D:continue
		if child.name=="Paving":continue
		if not child.mesh is ArrayMesh:continue
		var m:ArrayMesh=child.mesh
		check(m.get_surface_count()==1,"one batch per piece")
		check(m.get_aabb().size.is_finite(),"finite bounds")
		batches+=1
		triangles+=m.surface_get_array_index_len(0)/3
	peak_faces=maxi(peak_faces,triangles)
	peak_batches=maxi(peak_batches,batches)
	check(lamps<=3,"local lights")
	check(batches<=64,"direct mesh budget")
	check(triangles<210000,"scene triangle budget")
	for label in Required:
		check(place.has_node(label),"missing "+label)
		if place.has_node(label):
			var node:MeshInstance3D=place.get_node(label)
			check(node.mesh!=null and node.material_override!=null,"renderable "+label)

func _test():
	check(Patterns.STYLES.size()==Wards.LIST.size(),"one design for every city")
	for n in Wards.LIST.size():
		index=n
		var style:Array=Patterns.STYLES[n]
		check(not tags.has(str(style)),"unique visual identity")
		tags[str(style)]=true
		var map:=Node3D.new()
		root.add_child(map)
		var data:=streets.city(map,n)
		streets.present({"owner":1,"emblem":n%8,"color":Color("4b8990"),"clan":"Дозор","damage":87,"siege":true})
		geometry(map)
		var portal:MeshInstance3D=map.get_node("Front_portal")
		check(portal.get_child_count()==1,"portal layer")
		var veil:ShaderMaterial=portal.get_child(0).material_override
		var focus:=Vector2(-1.18,7.23)
		streets.tick(.05,focus)
		check(veil.get_shader_parameter("focus").is_equal_approx(focus),"portal cutaway follows hero")
		frames[style[2]]=true
		var plaza:ArrayMesh=map.get_node("Piazza").mesh
		var house:ArrayMesh=map.get_node("Front_house").mesh
		panels[hash(plaza.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])]=true
		roofs[hash(house.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])]=true
		check(plaza.get_aabb().end.y<.085,"walkable mosaic")
		check(data.sites.size()>=19,"sites preserved")
		map.free()
		var room:=Node3D.new()
		root.add_child(room)
		streets.interior(room,n,"house")
		streets.tick(.04,Vector2.ZERO)
		check(not room.has_node("Drift"),"weather remains outdoors")
		check(room.has_node("HouseTray"),"home upgrade retained")
		room.free()
	check(panels.size()>=17,"distinct square meshes")
	check(roofs.size()>=13,"distinct building profiles")
	check(frames.size()>=7,"portal frames")
	print("Architecture: ",tags.size()," cities, ",panels.size()," mosaic meshes, ",roofs.size()," house meshes, ",frames.size()," portal frames. Peak ",peak_faces," triangles in ",peak_batches," batches. ",checks," checks, ",failures," failures")
	quit(1 if failures>0 else 0)
