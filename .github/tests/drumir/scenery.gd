extends SceneTree
const Fields=preload("res://wild/scenery/landmarks.gd")
const Terrain=preload("res://wild/scenery.gd")
const Geo=preload("res://wild/geo.gd")
var capture:=OS.get_environment("CAPTURE")
var checks:=0
var problems:=[]
func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		problems.append(label)
		push_error(label)

# Headless rendering has no instance buffer. Read exactly the transforms
# queued for the renderer before the streaming cache discards them.
class Sample extends Terrain:
	var transforms:={}
	func _commit(parent:Node3D):
		transforms=_instances.duplicate()
		super(parent)

func test_shapes():
	var terrain:=Sample.new()
	var regions:={}
	var g:=Geo.new()
	terrain.is_land=g.land
	var reserved:=[Vector2(5,5),Vector2(-9,-11)]
	for i in Geo.CELLS.size():
		var signature:String=Fields.PROPS[i][0]
		check(not regions.has(signature),"regional forms "+signature)
		regions[signature]=true
		var baseline:=[]
		for quality in [0,2]:
			var parent:=Node3D.new()
			var c:Vector2=g.center(i)
			parent.position=Vector3(c.x,0,c.y)
			terrain.quality=quality
			var blocks:=terrain.build(Geo.BIOMES[i],9281+i,parent,false,reserved,i)
			if quality==0:baseline=blocks
			else:check(baseline==blocks,"stable paths %d"%i)
			var batches:=0
			var triangles:=0
			for node in parent.get_children():
				if not str(node.name).begins_with("Field_"):continue
				batches+=1
				var group:MultiMesh=node.multimesh
				triangles+=group.instance_count*group.mesh.surface_get_array_index_len(0)/3
				check(group.mesh==terrain._meshes[str(node.name)],"reused "+str(node.name))
				check(group.mesh.get_surface_count()==1 and group.mesh.get_aabb().size.y>.35,"visible "+str(node.name))
				for j in group.instance_count:
					var p:Vector3=terrain.transforms[str(node.name)][j].origin
					var foot:=c+Vector2(p.x,p.z)
					check(g.land(foot) and absf(p.y-terrain.elevation(foot))<.002,"ground contact %d"%i)
					check(minf(absf(p.x),absf(p.z))>=2.65,"road %d"%i)
					for spot in reserved:check(spot.distance_to(Vector2(p.x,p.z))>(1.89 if node.name in terrain.SMALL else 3.1),"protected point %d"%i)
					if i==10:check(absf(p.z-sin(.076*p.x)*3.-sin(.146*p.x)*1.4)>4.,"canyon path")
			check(triangles<({7:30000,10:18000,15:60000}.get(i,5000)),"triangle budget %d"%i)
			check(batches>0 and batches<={7:5,10:4,15:6}.get(i,2),"batch budget %d"%i)
			if i==15:
				for key in ["witch","willow","fir"]:check(parent.has_node("Field_"+key),"blackwood "+key)
			if i==7:
				for key in ["saguaro","ribs","prickly","ochre"]:check(parent.has_node("Field_"+key),"desert "+key)
			if i==10:
				for key in ["trail","hoodoo","shale"]:check(parent.has_node("Field_"+key),"canyon "+key)
			parent.free()

func photos():
	var game=load("res://world.tscn").instantiate()
	game.save_path="user://scenery_%d.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.sound.set_enabled(false)
	game.draft.preset()
	game.command("enter")
	var w=game.wild
	for i in [15,7,10,4,20,33,35]:
		var offset:=Vector2(-48,0)
		if w.region(w.center(i)+offset)!=i or not w.data.land(w.center(i)+offset):offset=-offset
		var c:Vector2=w.center(i)+offset
		w.travel_time=56.
		w.enter(c)
		var tile=w.chunks[Vector2i(c/48.)].root
		var node=tile.get_node_or_null("Field_"+Fields.PROPS[i][0])
		var pos:=c
		if node:
			var at:Vector3=node.multimesh.get_instance_transform(0).origin
			pos+=Vector2(at.x,at.z)+Vector2(3.08,3.87)
			w.enter(pos)
		for j in 10:game.step(1./60.)
		game.update_camera(1.)
		game.hud.queue_redraw()
		for n in 3:await process_frame
		await RenderingServer.frame_post_draw
		check(root.get_texture().get_image().save_png(capture+"/wild_%d.png"%i)==OK,"snapshot")
	game.queue_free()
	await process_frame

func run():
	if capture.is_empty() or DisplayServer.get_name()=="headless":test_shapes()
	else:await photos()
	print("SCENERY  ",checks," checks, ",problems.size()," failures  ",problems.slice(0,8))
	quit(int(not problems.is_empty()))
