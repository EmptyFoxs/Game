extends SceneTree
# Same source script, same seed and poses in both checkouts. Time of day,
# focus and exposure are recorded for pairwise checks after download.
var g
var output:=OS.get_environment("SHOT_OUTPUT")
var count:=0
var bad:=0
var mode:=3

func _initialize():
	OS.set_environment("ECHO_QA","1")
	run.call_deferred()

func take(id:String,center:Vector3,offset:Vector3,ui:=false):
	if not ui:
		g.watch.elapsed=fposmod(240.-192.-g.wild.travel_time,480.)
		g.watch.tick(.001)
		if g.wild.active:g.wild.climate._forecast(0.,true)
		g.camera.position=center+offset
		g.camera.look_at(center)
		g.tune_rendering()
	for i in 3:
		await process_frame
		if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
	var env=g.camera.environment if g.camera.environment else g.get_world_3d().environment
	if output!="":
		var frame:=root.get_texture().get_image()
		if frame.save_webp(output+"/"+id+".webp",false,.94)!=OK:bad+=1
	print("PAIR28 ",id," ",JSON.stringify([str(g.camera.transform),g.camera.fov,g.sun.light_energy,str(g.sun.rotation),env.tonemap_exposure,env.tonemap_white,g.detail_quality(),g.display16.shadow_mode]))
	print("COST28 ",id," ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," ",OS.get_static_memory_usage())
	count+=1

func run():
	seed(878)
	g=load("res://world.tscn").instantiate()
	g.save_path="user://gallery28_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.job=0
	g.draft.preset()
	g.draft.race=0
	g.draft.dye=0
	g.command("enter")
	g.hud.get_parent().hide()
	g.display16.adaptive=false
	g.display16.shadow_mode=2
	g.quality=mode
	g.display16.reset()
	g.tune_rendering()
	g.quest_taken=true
	g.spawn_stage(1)
	g.hero.position=Vector3(0,0,6.65)
	g.aim(g.hero,Vector2(.08,1.))
	for k in 6:g.hero.pose(.016,"idle",0.)
	var center:Vector3=g.hero.position+Vector3.UP*1.1
	await take("hero",center,Vector3(1.33,.32,4.32))
	await take("cape",center,Vector3(-1.88,.52,-4.13))
	await take("bank",Vector3(3.46,.44,2.3),Vector3(3.25,2.34,4.6))
	g.spawn_stage(0)
	for id in [0,2]:
		var f=g.foes[id].node
		g.aim(f,Vector2(.05,1.))
		f.pose(.016,"idle",0.)
		await take("scout" if id==0 else "archer",f.position+Vector3.UP*1.05,Vector3(1.18,.5,4.27))
	g.spawn_stage(3)
	var b=g.foes[0].node
	g.aim(b,Vector2(.05,1.))
	b.pose(.016,"idle",0.)
	await take("boss",b.position+Vector3.UP*1.45,Vector3(2.,.65,5.75))
	g.town.last_position=Vector2(16.,1.)
	g.spawn_stage(0,true)
	await take("gate",Vector3(16,1.25,-2.65),Vector3(3.,4.7,9.3))
	seed(117)
	g.wild.enter(g.wild.center(4)+Vector2(-48,0))
	await take("forest",g.hero.position+Vector3(0,1.,-2.),Vector3(4.,4.1,7.3))
	await take("meadow",g.hero.position+Vector3(.2,.8,-1.23),Vector3(1.58,1.45,4.21))
	if "wander" in g.wild:
		g.wild.enter(Vector2(-25.5,2.))
		g.hud.get_parent().show()
		g.command("world_map")
		await take("chart",Vector3.ZERO,Vector3.ZERO,true)
		g.command("wander28_open")
		await take("walk",Vector3.ZERO,Vector3.ZERO,true)
		g.command("wander28_fire")
		await take("camp",Vector3.ZERO,Vector3.ZERO,true)
		g.command("wander28_wait")
		await take("night",Vector3.ZERO,Vector3.ZERO,true)
	g.queue_free()
	await process_frame
	await process_frame
	print("VIEWS28 ",count," errors ",bad)
	quit(int(bad>0))
