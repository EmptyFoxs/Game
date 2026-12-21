extends SceneTree

const Streets=preload("res://districts/streets.gd")
const Plans=preload("res://districts/plans.gd")
const Navigation=preload("res://journey/navigation.gd")
var errors:=0
var checks:=0
var region:=0
var seen:={}
var moving:=0
var peak:=0
var streets:=Streets.new()
var nav:=Navigation.new()

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("_test")

func check(ok:bool,what:String):
	checks+=1
	if ok:return
	errors+=1
	push_error("Province %s / %s"%[region,what])

# Do not count lighting, placement or colours as unique architecture.
func distinct(label:String,node:MeshInstance3D):
	if not seen.has(label):seen[label]={}
	var vertices:PackedVector3Array=node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var signature:=hash(vertices)
	check(not seen[label].has(signature),"same "+label+" as "+str(seen[label].get(signature,-1)))
	seen[label][signature]=region
	check(node.mesh.get_surface_count()==1,"one surface for "+label)

func inspect():
	var scene:=Node3D.new()
	root.add_child(scene)
	var city:=streets.city(scene,region)
	nav.setup(city)
	for label in Plans.FRONTS:distinct("Front_"+label,scene.get_node("Front_"+label))
	for label in ["Piazza","Procession","Landmark"]:distinct(label,scene.get_node(label))
	var paving:MeshInstance3D=scene.get_node("Piazza")
	check(paving.mesh.get_aabb().end.y<.085,"walkable surface")
	var mat:ShaderMaterial=paving.material_override
	check(mat.get_shader_parameter("district")==region,"correct materials")
	check(is_equal_approx(mat.get_shader_parameter("socket").x,Plans.PLANS[region][3]),"contact shade aligned")
	var venue:=scene.get_node("Procession")
	var old:=[]
	for item in venue.get_children():old.append(item.transform)
	check(not old.is_empty(),"living square")
	streets.tick(.391,city.start)
	for i in old.size():
		var state:Transform3D=venue.get_child(i).transform
		check(state.is_finite() and not state.is_equal_approx(old[i]),"animated element")
		moving+=1
	for site in city.sites:
		if site.has("node"):continue
		var path:=nav.plan(city.start,site.pos,.436)
		check(not path.is_empty() and path[-1].is_equal_approx(site.pos),"route to "+site.key)
	var faces:=0
	for obj in scene.get_children()+venue.get_children():
		if obj is MeshInstance3D and obj.mesh is ArrayMesh:faces+=int(obj.mesh.surface_get_array_index_len(0)/3)
	check(faces<165000,"street geometry with moving parts")
	peak=maxi(peak,faces)
	scene.free()

func _test():
	for n in Plans.PLANS.size():
		region=n
		inspect()
	for label in seen:check(seen[label].size()==36,"36 distinct "+label)
	print("Courts: 36 towns, ",seen.size()," independent geometry sets, ",moving," moving elements, peak ",peak," triangles incl. motion. ",checks," checks, ",errors," failures")
	quit(int(errors>0))
