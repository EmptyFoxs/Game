extends SceneTree
# Run this same script on both revisions. Only the optional conversation
# uses the live UI camera. All paired shots use the same lens and clock.
const JOBS:=["guard","mage","duelist"]
const DT:=1./60.
const SIZE:=Vector2i(1152,648)
var folder:=OS.get_environment("SHOTS33")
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

func camera(key:String,focus:Vector3,offset:Vector3):
	g.camera.fov=32.
	g.camera.global_position=focus+offset
	g.camera.look_at(focus)
	await capture(key)

func portrait(key:String,focus:Vector3,offset:Vector3):
	await camera(JOBS[g.build.job]+"-"+key,g.hero.global_transform*focus,g.hero.global_basis*offset)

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

func poses(job:int):
	await create(job)
	g.hud.get_parent().hide()
	g.town.last_position=Vector2(18.,1.25)
	g.spawn_stage(0,true)
	noon()
	for i in 48:g.hero.pose(DT,"idle",0.)
	check(g.hero._job==job and g.in_city and g.detail_quality()==3,"class and gate")
	var height:=1.16 if job==2 else 1.00
	await portrait("cape",Vector3(0.,height,.31),Vector3(-1.06,.39,2.77))
	await portrait("front",Vector3(.06,1.42,-.11),Vector3(1.69,.325,-1.96))
	if job==1:
		# The drain and street edge are in front of the NPC, looking east.
		var focus:=Vector3(20.24,.66,-1.04)
		var offset:=Vector3(-2.85,2.1,2.5)
		g.hero.hide()
		await camera("gate",focus,offset)
		g.quality=0
		g.tune_rendering()
		await camera("retro",focus,offset)
		g.quality=3
		g.quest_taken=true
		g.spawn_stage(1)
		noon()
		# Deck row 22, then the right-hand bank using the 0.28 framing.
		await camera("bridge",Vector3(2.18,.015,.454),Vector3(-1.05,1.27,1.68))
		await camera("bank",Vector3(3.46,.44,2.3),Vector3(3.25,2.34,4.6))
	await dispose()

func talk_frame(key:String,ticks:int):
	for i in ticks:g._process(DT)
	g.hud.queue_redraw()
	await capture(key)

func conversation():
	# A fresh profile with the original spawn position. Do not patch the
	# guard, route or dialogue state on either side of the comparison.
	await create(1)
	g.town.visit("guard")
	for i in 400:
		if g.page!="":break
		g.step(DT)
		if g.page=="":g.update_camera(DT)
	check(g.page=="talk" and g.town.speaker=="guard","ordinary guard visit")
	if g.page=="talk":
		await talk_frame("intro",54)
		if g.hud.zones.has("hear33_pipe"):
			g.command("hear33_pipe")
			await talk_frame("pipe",66)
			await talk_frame("close",180)
	await dispose()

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
	await capture("parry")
	g.action(0,Vector2.UP)
	for i in 15:g.step(DT)
	g.update_camera(1.)
	await capture("answer")
	await dispose()

func run():
	if folder!="":check(DirAccess.make_dir_recursive_absolute(folder)==OK,"output folder")
	for j in 3:await poses(j)
	await conversation()
	await parry()
	check(count==13 or count==15,"complete frames")
	print("GATES33 ",count," frames, ",failed," errors")
	quit(int(failed>0))
