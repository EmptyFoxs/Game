extends SceneTree

const Streets=preload("res://districts/streets.gd")
const Navigation=preload("res://journey/navigation.gd")

var failed:=0
var checks:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	_run.call_deferred()

func check(ok:bool,message:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(message)

func _preset(quality:int):
	set_meta(&"sculpt24",quality)
	call_group(&"sculpt24",&"refit_sculpt24")

func _room(kind:String):
	_preset(0)
	var place:=Node3D.new()
	root.add_child(place)
	var streets:=Streets.new()
	var data:=streets.city(place,0) if kind=="city" else streets.interior(place,0,kind)
	var layer:=place.get_node("Pigments34") as Node3D
	check(not layer.visible and not layer.get_child_count(),"Retro allocates no extra geometry")
	_preset(2)
	var model:=layer.get_node("Indigo") as MeshInstance3D
	check(layer.visible and layer.get_child_count()==1,"one batch for "+kind)
	check(model.mesh.get_surface_count()==1,"one surface")
	check(model.material_override==streets._material._material,"same lighting and cutaway")
	check(model.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"no extra shadow pass")
	var mesh:=model.mesh
	var arrays:=mesh.surface_get_arrays(0)
	var verts:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var uv:PackedVector2Array=arrays[Mesh.ARRAY_TEX_UV]
	var idx:PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
	var good:=true
	var finishes:={}
	for i in verts.size():
		good=good and verts[i].is_finite()
		finishes[roundi(uv[i].x)]=true
	check(good,"all vertices finite")
	check(idx.size()>3000 and idx.size()<=27000,"surface triangle budget")
	check(finishes.has_all([1,2,6]),"timber, metal and cloth")
	if kind=="city":check(4 in finishes,"night lamps")
	var nav:=Navigation.new()
	nav.setup(data)
	var sites:={}
	for site in data.sites:sites[site.key]=site.pos
	if kind=="city":
		for i in 90:streets.tick(1./30.,data.start)
		var moved:=false
		for site in data.sites:
			if site.key=="citizen2":
				moved=site.pos.distance_to(sites.citizen2)>.1
				check("Колодцев" in site.say,"resident links the well and the dye house")
		check(moved,"pedestrians still walk")
		check(model.mesh==mesh,"no geometry rebuilt while moving")
	var start:Vector2=data.start
	for key in (["landmark","inn","dungeon","exit"] if kind=="city" else ["inn","exit"]):
		var dest:Vector2=sites[key]
		var path:=nav.plan(start,dest,.35)
		check(not path.is_empty() and path[-1].is_equal_approx(dest),key+" unreachable")
		for point in path:
			check(nav.clear(start,point,.35),key+" cuts a corner")
			start=point
		var free:=true
		for v in verts:
			if v.y>.1 and v.y<2.06 and Vector2(v.x,v.z).distance_to(dest)<.47:
				free=false
				break
		check(free,key+" art inside interaction point")
	_preset(1)
	check(not layer.visible,"medium restores previous scene")
	_preset(3)
	check(layer.visible and model.mesh==mesh and layer.get_child_count()==1,"reuse geometry")
	_preset(0)
	check(not model.is_visible_in_tree(),"back to retro")
	print("DYES34 ",kind," triangles=",idx.size()/3," vertices=",verts.size())
	place.free()

func _run():
	_room("city")
	_room("inn")
	_preset(3)
	for region in [0,1]:
		var place:=Node3D.new()
		root.add_child(place)
		Streets.new().interior(place,region,"house" if region==0 else "inn")
		check(not place.has_node("Pigments34"),"other rooms unchanged")
		place.free()
	check(checks>=46,"both rooms tested")
	print("DYES34 checks=",checks," failed=",failed)
	quit(1 if failed else 0)
