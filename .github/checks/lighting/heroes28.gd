extends SceneTree
# The same script runs against both exports. Use a fixed lens, light and
# actor-local composition, never bounds fitted to the mesh under test.
const JOBS:=["guard","mage","duelist"]
const DT:=1./60.
var folder:=OS.get_environment("SHOT_OUTPUT")
var g
var count:=0
var errors:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	run.call_deferred()

func check(ok:bool,label:String):
	if ok:return
	push_error(label)
	errors+=1

func take(view:String,focus:Vector3,arm:Vector3):
	var key:String=JOBS[g.build.job]+"-"+view
	var centre:Vector3=g.hero.global_transform*focus
	g.camera.global_position=centre+g.hero.global_basis*arm
	g.camera.look_at(centre)
	for i in 3:
		await process_frame
		if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
	var env=g.camera.environment if g.camera.environment else g.get_world_3d().environment
	print("PAIR28 ",key," ",JSON.stringify([str(g.camera.transform),g.camera.fov,g.sun.light_energy,str(g.sun.rotation),env.tonemap_exposure,env.tonemap_white,g.detail_quality(),g.display16.shadow_mode]))
	check(g.hero.is_visible_in_tree() and g.hero._job==g.build.job and g.hero._race==g.build.race,"hero "+key)
	check(g.hero.cape28!=null and g.detail_quality()==3 and g.display16.shadow_mode==2,"detail "+key)
	if folder!="" and DisplayServer.get_name()!="headless":
		var image:=root.get_texture().get_image()
		check(image.get_size()==Vector2i(1152,648),"size "+key)
		check(image.save_png(folder+"/"+key+".png")==OK,"save "+key)
	count+=1

func gates():
	g.town.last_position=Vector2(18.,0.)
	for race in 3:
		g.build.race=race
		g.spawn_stage(0,true)
		g.watch.elapsed=528.
		g.watch.tick(.001)
		g.tune_rendering()
		check(g.in_city and g.town.can_stand(g.xz(g.hero.position),.36),"city gate")
		for i in 48:g.hero.pose(DT,"idle",0.)
		if race==0:
			await take("gate",Vector3(.08,1.14,-.12),Vector3(1.71,.61,-4.52))
			await take("grip",Vector3(.38,1.15,-.245),Vector3(1.09,.38,-.46))
		else:
			var height:float=g.hero.STATURE[race].y
			await take("elf" if race==1 else "dwarf",Vector3(.013,1.515*height,-.10),Vector3(.62,.31,-2.27)*height)
	g.build.race=0

func strike():
	# Use the live attack controller with the starter kit. Each class
	# reaches the contact window on a different tick.
	g.quest_taken=true
	g.watch.elapsed=528.
	g.spawn_stage(1)
	g.hero.position=Vector3(0,0,6.65)
	g.tune_rendering()
	g.begin_swing(Vector2.DOWN)
	for i in 36:
		g.step(DT)
		if g.phase>=.47:break
	check(g.state=="attack" and g.combo==0 and g.phase>=.47 and g.phase<.54,"first attack")
	print("STRIKE28 ",g.hero._loadout," ",g.phase," ",g.hero._clip," ",g.hero.blade_points())
	await take("strike",Vector3(0,1.19,-.83),Vector3(3.93,1.05,-1.34))

func helm():
	var w=g.wild
	g.watch.elapsed=48.
	w.travel_time=0.
	g.stable.ship=0
	w.enter(Vector2(-420.,16.))
	g.tune_rendering()
	for i in 110:
		g.move_dir=Vector2.UP.rotated(smoothstep(.9,3.5,i*DT)*2.67)*.83
		g.step(DT)
	check(w.sail() and g.hero._seated and absf(w.sea.vessel.heel)>.02 and w.sea.wake.track.size()>=12,"banked turn")
	print("HELM28 ",w.pos()," heel ",w.sea.vessel.heel," rows ",w.sea.wake.track.size())
	await take("helm",Vector3(0,.79,.02),Vector3(3.06,1.52,-1.48))

func run():
	for job in 3:
		seed(117)
		g=load("res://world.tscn").instantiate()
		g.save_path="user://heroes28_%d.cfg"%Time.get_ticks_usec()
		root.add_child(g)
		g.set_process(false)
		g.set_physics_process(false)
		g.sound.set_enabled(false)
		g.draft.job=job
		g.draft.preset()
		g.draft.race=0
		g.draft.dye=job
		g.command("enter")
		g.hud.get_parent().hide()
		g.display16.adaptive=false
		g.display16.shadow_mode=2
		g.quality=3
		g.display16.reset()
		g.tune_rendering()
		await gates()
		await strike()
		await helm()
		g.queue_free()
		await process_frame
		await process_frame
	check(count==18,"missing shots")
	print("HEROES28 ",count," errors ",errors)
	quit(int(errors>0))
