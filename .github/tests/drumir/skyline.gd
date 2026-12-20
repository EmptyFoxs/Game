extends SceneTree

# Vertex positions only. Recolouring the same entrance or moving the same
# castle to another street must not count as new local architecture.
const Streets=preload("res://districts/streets.gd")
const Plans=preload("res://districts/plans.gd")
const Places=preload("res://wild/places.gd")
const Labels=["Horizon","Rampart","CityArch","Front_castle","Front_house","Front_inn","Procession"]
var checks:=0
var failures:=0
var region:=0
var seen:={}
var peak:=0
var streets:=Streets.new()
var places:=Places.new()

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("_run")

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failures+=1
		push_error("District %d %s"%[region,what])

func distinct(node:MeshInstance3D,label:String):
	check(node.mesh.get_surface_count()==1,"one surface per "+label)
	var vertices:PackedVector3Array=node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var code:=hash(vertices)
	if not seen.has(label):seen[label]={}
	check(not seen[label].has(code),"repeated "+label+" from "+str(seen[label].get(code,-1)))
	seen[label][code]=region

func _inspect():
	var scene:=Node3D.new()
	root.add_child(scene)
	var city:=streets.city(scene,region)
	var count:=0
	for node in scene.get_children():
		if node is MeshInstance3D and node.mesh is ArrayMesh:
			count+=int(node.mesh.surface_get_array_index_len(0)/3)
	peak=maxi(peak,count)
	check(count<210000,"mobile triangle budget")
	for label in Labels:
		var piece:MeshInstance3D=scene.get_node(label)
		distinct(piece,label)
		check(piece.mesh.get_aabb().size.is_finite(),"finite "+label)
	check(scene.get_node("Piazza").mesh.get_aabb().end.y<.085,"clear square")
	var gate:MeshInstance3D=scene.get_node("CityArch")
	var passage:=true
	for point in gate.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		if absf(point.x)<1.93 and point.y<2.59:
			passage=false
			break
	check(passage or region==2,"headroom under civic gate")
	var floor_mat:ShaderMaterial=scene.get_node("Paving").material_override
	check(floor_mat.get_shader_parameter("district")==region,"local ground")
	check(city.sites.size()==19,"site count unchanged")
	scene.free()
	var village:=Node3D.new()
	places.build(region,village)
	var emblem:MeshInstance3D=village.get_node("CivicSigns" if region in Places.CITIES else "Arrival")
	distinct(emblem,"roadside")
	if region!=0:check(emblem.mesh.get_aabb().end.y>3.,"roadside silhouette")
	village.free()

func _run():
	for n in Plans.PLANS.size():
		region=n
		_inspect()
	for label in seen:check(seen[label].size()==36,label+" across all provinces")
	print("Skyline: ",seen.size()," independent sets of 36 shapes, peak ",peak," triangles. ",checks," checks, ",failures," failures")
	quit(int(failures>0))
