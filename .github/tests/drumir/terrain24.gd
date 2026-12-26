extends SceneTree

const Geo=preload("res://wild/geo.gd")
const Terrain=preload("res://wild/scenery.gd")
const Carved=preload("res://craft24/field.gd")
var g
var failures:=[]
var checks:=0
func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,title:String):
	checks+=1
	if not ok:
		failures.append(title)
		push_error(title)

func quality(q:int):
	g.quality=q
	g.tune_rendering()
	check(g.detail_quality()==q,"tier %s"%q)

func scene24(owner:Node3D,key:String):
	var meshes:={}
	var street=owner.get_node_or_null("Procession")
	var base=street.mesh if street else null
	for q in [0,1,2,3,0,2]:
		quality(q)
		if street and key in ["ward0","ward15"]:check((base!=street.mesh)==(q>=2),"market geometry swap "+key)
		var overlay=owner.get_node_or_null("Relief24")
		check((overlay!=null and overlay.visible)==(q>=2),"visibility %s %d"%[key,q])
		if key=="bridge":
			var river:=owner.find_child("River",true,false) as MeshInstance3D
			check(river!=null and river.material_override.get_shader_parameter("craft24")==q,"river quality %d"%q)
			if overlay:check(overlay.get_node("Mill").is_visible_in_tree()==(q>=2),"water wheel visibility")
		if q<2 or not overlay:continue
		check(overlay.mesh!=null and overlay.mesh.get_surface_count()==1,"draw limit "+key)
		check(overlay.material_override.get_shader_parameter("craft24")==q,"surface "+key)
		check(overlay.visibility_range_end>=30 and overlay.visibility_range_end<=45,"visibility distance "+key)
		if meshes.has(q):check(meshes[q]==overlay.mesh,"geometry reuse "+key)
		meshes[q]=overlay.mesh
	if meshes.size()==2:
		var high=meshes[2].surface_get_array_index_len(0)/3
		var ultra=meshes[3].surface_get_array_index_len(0)/3
		print(key," detail ",high," / ",ultra)
		check(high<ultra and ultra<46000,"triangle limit "+key)

func streamed():
	var terrain:=Terrain.new()
	var geo:=Geo.new()
	terrain.is_land=geo.land
	var coarse:={}
	var low:=0
	for area in [7,10,15,4]:
		var chunks:={}
		var c:=geo.center(area)
		for q in [0,1,2,3,0]:
			terrain.quality=q
			terrain.update_detail(chunks)
			var cell:=Node3D.new()
			cell.position=Vector3(c.x,0.,c.y)
			terrain.build(Geo.BIOMES[area],9281+area,cell,false,[Vector2(5,5),Vector2(-9,-11)],area)
			chunks[chunks.size()]={"root":cell}
			for entry in chunks.values():
				var soil=entry.root.get_node("Soil")
				check(soil.material_override.get_shader_parameter("craft24")==q,"ground in existing and new chunks")
				for item in entry.root.get_children():
					if item is not MultiMeshInstance3D:continue
					var key:=str(item.name)
					if key not in Carved.ACTIVE:continue
					var mesh:Mesh=item.multimesh.mesh
					check(mesh==terrain._meshes[key],"batch mesh reuse "+key)
					check(item.material_override.get_shader_parameter("craft24")==q,"stream material "+key)
					if q<2:
						if not coarse.has(key):coarse[key]=mesh
						check(coarse[key]==mesh and not mesh.has_meta("detail24"),"original model "+key)
					else:
						low+=1
						check(mesh.get_meta("detail24")==q,"new shape "+key)
						var far=mesh.get_meta("far24")
						check(far>0 and far<=mesh.surface_get_array_index_len(0)/3,"LOD "+key)
		for entry in chunks.values():entry.root.free()
	check(low>20,"regional shapes reached")
	for key in ["Field_saguaro","Field_witch","Field_fir","Field_willow","Field_shale","Field_hoodoo"]:
		check(coarse.has(key),"biology "+key)
	# Sandstone batches are built lazily in the gorge, outside the central settlement.
	for x in [-2,-1,1,2]:
		var section:=Node3D.new()
		var anchor=geo.center(10)+Vector2(x*48.,0)
		section.position=Vector3(anchor.x,0,anchor.y)
		terrain.build(Geo.BIOMES[10],1947+x,section,false,[],10)
		section.free()
	for key in Carved.ACTIVE:
		check(terrain._meshes.has(key),"registered "+key)
		if not terrain._meshes.has(key):continue
		var model=Carved.new().make(key,terrain._meshes[key],3)
		var arr=model.surface_get_arrays(0)
		check(arr[Mesh.ARRAY_VERTEX].size()==arr[Mesh.ARRAY_TEX_UV].size(),"uv count "+key)
		check(model.get_aabb().has_volume(),"shape bounds "+key)
		for n in arr[Mesh.ARRAY_NORMAL]:
			if not n.is_finite():
				check(false,"normal "+key)
				break

func run():
	streamed()
	g=load("res://world.tscn").instantiate()
	g.save_path="user://terrain24_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	scene24(g.town.root,"east")
	g.spawn_stage(1)
	scene24(g.abbey,"bridge")
	for region in [0,7,10,15]:
		g.locals.enter(region,"city")
		scene24(g.locals.root,"ward"+str(region))
	g.locals.enter(0,"dungeon",0)
	scene24(g.locals.root,"vault")
	g.wild.enter(g.wild.START)
	for q in [0,1,2,3,0]:
		quality(q)
		check(g.wild.scenery.quality==q,"live stream quality")
		check(g.wild.places._material.get_shader_parameter("craft24")==q,"town finish")
		for item in g.wild.chunks.values():
			var soil=item.root.get_node_or_null("Soil")
			if soil:check(soil.material_override.get_shader_parameter("craft24")==q,"live ground")
		await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.queue_free()
	await process_frame
	print("TERRAIN24  ",checks," checks, ",failures.size()," failures ",failures.slice(0,10))
	quit(0 if failures.is_empty() else 1)
