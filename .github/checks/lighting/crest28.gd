extends "heroes28.gd"
# The same clock, world lighting, attack phase and lens on dev12 and release.
# All poses use the live town and hunt actors. No substitute portrait meshes.
func frame(key:String,model:Node3D,centre:Vector3,arm:Vector3):
	var at:=model.to_global(centre)
	g.camera.global_position=at+model.global_basis*arm
	g.camera.look_at(at)
	for i in 3:
		await process_frame
		if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
	check(model.is_visible_in_tree() and g.detail_quality()==3,key+" visible")
	var env=g.camera.environment if g.camera.environment else g.get_world_3d().environment
	print("SHOT28 ",key," ",JSON.stringify([str(g.camera.global_transform),g.camera.fov,g.sun.light_energy,str(g.sun.rotation),env.tonemap_exposure,g.detail_quality(),g.display16.shadow_mode]))
	if not folder.is_empty() and DisplayServer.get_name()!="headless":
		var image:=root.get_texture().get_image()
		check(image.get_size()==Vector2i(1152,648),"size "+key)
		check(image.save_png(folder+"/"+key+".png")==OK,"save "+key)
	count+=1

func run():
	seed(117)
	g=load("res://world.tscn").instantiate()
	g.save_path="user://crest28_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.job=0
	g.draft.preset()
	g.command("enter")
	g.hud.get_parent().hide()
	g.display16.adaptive=false
	g.display16.shadow_mode=2
	g.quality=3
	g.display16.reset()
	g.town.last_position=Vector2(17.,1.)
	g.spawn_stage(0,true)
	g.watch.elapsed=528.
	g.watch.tick(.001)
	g.tune_rendering()
	for role in ["merchant","smith","guard"]:
		var npc=g.town.npcs[role]
		npc.set_process(false)
		npc.distant=false
		npc._time=2.4
		npc.attend(.14,true,false,"")
		for i in 25:npc._process(DT)
		check(npc.sculpt24.detail!=null,"costume "+role)
		await frame(role,npc,Vector3(0,1.56*npc._height,.07),Vector3(.33,.15,1.43))
	g.quest_taken=true
	g.spawn_stage(1)
	g.tune_rendering()
	for other in g.foes:other.node.free()
	g.foes.clear()
	for kind in ["frost","drake","mantis","shade","bison"]:
		var f=g.spawn_enemy("knight",0.,2.4)
		g.trail.ai.configure(f,kind,5)
		var model=f.node
		var body=model.creature
		body._clock=1.7
		body._travel=.37
		g.aim(model,Vector2.DOWN)
		model.pose(DT,"attack",.45)
		check(body._species==kind and body._quality24==3,"model "+kind)
		await frame(kind,model,Vector3(0.,body._height+.11,-.12),Vector3(-2.62,1.33,-3.63))
		model.free()
		g.foes.clear()
	g.queue_free()
	await process_frame
	await process_frame
	check(count==8,"missing shots")
	print("CREST28 ",count," errors ",errors)
	quit(int(errors>0))
