extends SceneTree
# Run this same script on both revisions. Only the optional conversation
# uses the live UI camera. All paired shots use the same lens and clock.
const JOBS:=["guard","mage","duelist"]
const DT:=1./60.
const SIZE:=Vector2i(1152,648)
var folder:=OS.get_environment("LENS34")
var g
var count:=0
var failed:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	run.call_deferred()

func check(ok:bool,label:String):
	if ok:return
	failed+=1
	push_error(label)

func capture(key:String):
	for i in 3:
		await process_frame
		if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
	var env=g.camera.environment if g.camera.environment else g.get_world_3d().environment
	print("PAIR33 ",key," ",JSON.stringify([str(g.camera.transform),g.camera.fov,g.sun.light_energy,str(g.sun.rotation),env.tonemap_exposure,env.tonemap_white,g.detail_quality(),g.display16.shadow_mode]))
	if folder!="" and DisplayServer.get_name()!="headless":
		var image:=root.get_texture().get_image()
		check(image!=null and not image.is_empty(),"empty "+key)
		if image and not image.is_empty():
			check(image.get_size()==SIZE,"resolution "+key)
			check(image.save_webp(folder+"/"+key+".webp",false,.97)==OK,"save "+key)
	count+=1

func noon():
	g.watch.elapsed=528.-g.wild.travel_time
	g.watch.tick(.001)
	if g.stage==1:
		g.bridge28._forecast(0.,true)
		g.bridge28._follow()
	g.tune_rendering()

func create(job:int):
	seed(117)
	g=load("res://world.tscn").instantiate()
	g.save_path="user://gates33_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.job=job
	g.draft.preset()
	g.draft.race=0
	g.draft.dye=job
	g.command("enter")
	g.display16.adaptive=false
	g.display16.shadow_mode=2
	g.quality=3
	g.display16.reset()
	noon()
	await process_frame

func dispose():
	g.queue_free()
	await process_frame
	await process_frame

func parry():
	# Use the actual wind-up, swept contact and a fresh press on both builds.
	await create(0)
	g.quest_taken=true
	g.spawn_stage(1)
	g.panel("")
	g.hero.position=Vector3.ZERO
	g.gift=-1
	g.hud.touch=true
	for i in g.foes.size():
		var foe=g.foes[i]
		foe.node.position=Vector3(0,0,4.+i*1.6)
		foe.hp=500
		foe.maximum=500
		foe.stun=8.
	var f=g.foes[0]
	f.node.position=Vector3.FORWARD*1.22
	f.stun=0.
	g.update_camera(1.)
	g.windup(f,Vector2.DOWN)
	for i in 75:
		if f.wind<=f.duration*.42 and g.state=="idle":g.action(1,Vector2.UP)
		g.step(DT)
		if f.connected:break
	check(f.connected and g.state=="block" and g.hp==g.max_hp,"sword parried")
	for i in 8:g.step(DT)
	g.update_camera(1.)
	await probe("complete")
	# Do not move the lens, repeat the attack or advance the AI.
	g.set_meta(&"legacy_light34",true)
	noon()
	await probe("material")
	g.remove_meta(&"legacy_light34")
	noon()
	var river=g.abbey.find_child("River",true,false)
	river.hide()
	await probe("no_river")
	river.show()
	var trees=g.abbey.get_node("Riverbank34")
	for n in trees.get_children():
		if n.name!="Rift":n.hide()
	await probe("no_leaves")
	for n in trees.get_children():n.show()
	var spray=g.abbey.get_node("Relief24/Mill/Runoff")
	spray.set_meta(&"dry34",true)
	await probe("no_spray")
	spray.set_meta(&"dry34",false)
	g.display16.shadow_mode=0
	g.tune_rendering()
	await probe("no_shadow")
	g.display16.shadow_mode=2
	g.tune_rendering()
	var fx=g.hud.get_parent().get_child(0)
	fx.hide()
	await probe("no_effects")
	fx.show()
	g.action(0,Vector2.UP)
	for i in 15:g.step(DT)
	g.update_camera(1.)
	await probe("answer")
	await dispose()


func probe(key:String):
	await capture(key)
	var stamp:=Time.get_ticks_usec()
	for i in 4:
		await process_frame
		await RenderingServer.frame_post_draw
	var ms:float=(Time.get_ticks_usec()-stamp)/4000.
	print("LENS34 ",key," ",JSON.stringify({
		"ms_per_frame_software":ms,
		"objects":Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
		"calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		"primitives":Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
		"static_bytes":Performance.get_monitor(Performance.MEMORY_STATIC),
		"texture_bytes":Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)}))

func run():
	if folder!="":check(DirAccess.make_dir_recursive_absolute(folder)==OK,"output folder")
	await parry()
	check(count==8,"all passes")
	print("LENS34 DONE ",failed)
	quit(int(failed>0))
