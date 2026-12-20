extends SceneTree

const Streets=preload("res://districts/streets.gd")
const Plans=preload("res://districts/plans.gd")
const Places=preload("res://wild/places.gd")
const Navigation=preload("res://journey/navigation.gd")
const Shops=preload("res://market/shops.gd")
var streets:=Streets.new()
var places:=Places.new()
var nav:=Navigation.new()
var outer:={}
var fronts:={}
var interiors:={}
var workshops:={}
var profiles:={}
var roads:={}
var footprints:={}
var animated:=0
var parts:=0
var total:=0
var failures:=0
var district:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("_run")

func check(value:bool,label:String):
	total+=1
	if not value:
		failures+=1
		push_error("Quarter %d: "%district+label)

# Compare vertex positions only. Material, colour, name, shader changes,
# translations and headings cannot turn a repeated model into a new one.
func _distinct(model:MeshInstance3D,seen:Dictionary):
	check(model.mesh.get_surface_count()==1,"single surface")
	var vertices:PackedVector3Array=model.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var key:=hash(vertices)
	check(not seen.has(key),"repeated "+str(model.name)+" from "+str(seen.get(key,-1)))
	seen[key]=district

func _city(n:int):
	var node:=Node3D.new()
	root.add_child(node)
	var city:=streets.city(node,n)
	nav.setup(city)
	var ensemble:MeshInstance3D=node.get_node("Procession")
	_distinct(ensemble,profiles)
	_distinct(node.get_node("Front_market"),fronts)
	var street:ShaderMaterial=node.get_node("Paving").material_override
	roads[street.get_shader_parameter("street")]=true
	var lots:Array=[]
	for key in Plans.FRONTS:
		var at:Vector3=node.get_node("Front_"+key).position
		lots.append(Vector2i(roundi(at.x/3.),roundi(at.z/3.)))
	# Ignore the names of the services as well as small offsets.
	lots.sort()
	check(not footprints.has(str(lots)),"repeated street plan")
	footprints[str(lots)]=n
	check(nav.valid(city.start,.55),"arrival clearance")
	for site in city.sites:
		if site.has("node"):continue
		var route:=nav.plan(city.start,site.pos,.436)
		check(not route.is_empty() and route[-1].is_equal_approx(site.pos),"unreachable "+site.key)
		if site.key=="market":check(site.title==Shops.sign(n),"local market sign")
	var snapshots:=[]
	for child in ensemble.get_children():snapshots.append(child.transform)
	streets.tick(.427,city.start)
	if not snapshots.is_empty():animated+=1
	for i in snapshots.size():
		var after:Transform3D=ensemble.get_child(i).transform
		check(after.is_finite() and not after.is_equal_approx(snapshots[i]),"moving part")
		parts+=1
	node.free()

func _market(n:int):
	var node:=Node3D.new()
	root.add_child(node)
	var room:=streets.interior(node,n,"market")
	nav.setup(room)
	var counter:MeshInstance3D=node.get_node("Specialty")
	_distinct(counter,interiors)
	var display:MeshInstance3D=node.get_node("Workshop")
	_distinct(display,workshops)
	var extent:=display.mesh.get_aabb().size
	check(extent.x<3.71 and extent.y<3.49 and extent.z<2.25,"display too large "+str(extent))
	check(counter.mesh.get_aabb().size.y<3.35,"shopkeeper sightline")
	check(streets._motion.is_empty(),"street animation released")
	for site in room.sites:
		check(not nav.plan(room.start,site.pos,.4).is_empty(),"shop service")
	node.free()

func _outskirts(n:int):
	var node:=Node3D.new()
	var obstacles:=places.build(n,node)
	check(obstacles.size()>3,"village geometry")
	check(node.has_node("Arrival"),"paved arrival")
	check(node.has_node("CivicSigns")==Places.CITIES.has(n),"roadside emblems")
	var counter:=Node3D.new()
	node.add_child(counter)
	places.prop("market",counter)
	_distinct(counter.get_node("StreetCounter"),outer)
	var second:=Node3D.new()
	node.add_child(second)
	places.prop("market",second)
	check(counter.get_child(0).mesh==second.get_child(0).mesh,"streamed market cache")
	node.free()

func _run():
	check(Plans.PLANS.size()==36,"all plans")
	for n in Plans.PLANS.size():
		district=n
		_city(n)
		_market(n)
		_outskirts(n)
	check(roads.size()==8,"all road types")
	check(animated>=9 and parts>=13,"kinetic assemblies")
	print("Quarters: ",profiles.size()," ensembles, ",footprints.size()," layouts, ",roads.size()," street patterns, ",animated," kinetic scenes / ",parts," moving parts, ",fronts.size()," markets, ",interiors.size()," counters, ",outer.size()," roadside stalls. ",total," checks, ",failures," failures")
	quit(int(failures>0))
