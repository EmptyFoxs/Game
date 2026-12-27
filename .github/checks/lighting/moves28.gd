extends "heroes28.gd"
# Three continuous takes per class. Run the normal pose controller at 24 Hz
# except in the second shot, where one full attack spans two screen seconds.
var shot:=OS.get_environment("VOYAGE")

func frame(target:Vector3,arm:Vector3):
	g.camera.global_position=target+arm
	g.camera.look_at(target)
	await process_frame
	if folder!="" and DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		var image:=root.get_texture().get_image()
		check(image.get_size()==Vector2i(960,540),"resolution")
		check(image.save_png(folder+"/%04d.png"%count)==OK,"save")
	count+=1

func portrait():
	g.town.last_position=Vector2(18.,1.25)
	g.spawn_stage(0,true)
	g.watch.elapsed=528.
	g.watch.tick(.001)
	g.tune_rendering()
	for i in 48:g.hero.pose(DT,"idle",0.)
	for i in 48:
		g.hero.pose(1./24.,"idle",0.)
		var t:=smoothstep(0.,47.,float(i))
		await frame(g.hero.global_transform*Vector3(.18-.13*t,1.28+.12*t,-.13),g.hero.global_basis*Vector3(2.12-2.87*t,.55,-1.41-1.5*t))

func contact():
	g.quest_taken=true
	g.watch.elapsed=528.
	g.spawn_stage(1)
	g.hero.position=Vector3(-.34,0,5.22)
	g.tune_rendering()
	g.begin_swing(g.xz(g.hero.position).direction_to(g.xz(g.foes[0].node.position)))
	var slice:float=g.length_sec/48.
	var caster:bool=g.cast
	var hit:=false
	var centre:Vector3
	var arm:Vector3
	for i in 48:
		g.step(slice)
		if i==0:
			centre=g.hero.global_transform*Vector3(0,1.19,-.97)
			arm=g.hero.global_basis*Vector3(4.55,1.10,-.91)
		if g.hero_hit.victims.has(g.foes[0].node):hit=true
		await frame(centre,arm)
	check(slice>0. and (caster or hit),"first attack")
	print("CONTACT28 ",shot," duration ",slice*48.," cast ",caster," hit ",hit)

func wheel():
	g.watch.elapsed=48.
	var w=g.wild
	w.travel_time=0.
	g.stable.ship=0
	w.enter(Vector2(-420.,16.))
	g.tune_rendering()
	var peak:=0.
	for i in 72:
		g.move_dir=Vector2.UP.rotated(smoothstep(.9,3.5,i/24.)*2.67)*.83
		g.step(1./24.)
		peak=maxf(peak,absf(w.sea.vessel.heel))
		check(w.sail() and g.hero._seated,"seated")
		if i<24:continue
		var t:=smoothstep(24.,71.,float(i))
		await frame(g.hero.global_transform*Vector3(0,.91,.11),g.hero.global_basis*Vector3(3.15+.21*t,1.38+.51*t,-1.8+2.91*t))
	check(peak>.02 and w.sea.wake.track.size()>=12,"banked turn")

func sequence():
	await portrait()
	await contact()
	await wheel()
	check(count==144,"frames")

func run():
	folder=OS.get_environment("VOYAGE_OUT")
	var job:=JOBS.find(shot)
	if job<0:
		quit(1)
		return
	seed(117)
	g=load("res://world.tscn").instantiate()
	g.save_path="user://moves28_%d.cfg"%Time.get_ticks_usec()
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
	await sequence()
	g.queue_free()
	await process_frame
	await process_frame
	print("MOVES28 ",shot," ",count," frames, ",errors," errors")
	quit(int(errors>0))
