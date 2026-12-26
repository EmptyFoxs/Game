extends SceneTree
## Run this identical file against both source trees. No changes to exposure,
## lighting, materials, animations or lens between the two sides of a pair.
var g
var q:=int(OS.get_environment("SHOT_PRESET"))
var folder:=OS.get_environment("SHOT_OUTPUT")
var failures:=0
var counts:=0
var bench:=OS.get_environment("SHOT_BENCH")=="yes"

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("go")

func photo(id:String,center:Vector3,offset:Vector3,hour:int=12):
	g.watch.elapsed=fposmod(hour*20.-192.-g.wild.travel_time,480.)
	g.watch.tick(.001)
	if g.wild.active:g.wild.climate._forecast(0.,true)
	g.elements.props.step(.016)
	g.camera.position=center+offset
	g.camera.look_at(center)
	g.hero.pose(.016,"idle",0.)
	g.tune_rendering()
	if g.detail_quality()!=q:failures+=1
	for i in 4:
		await process_frame
		if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
	# Software rendering on CI is not comparable to a phone's GPU.
	if folder!="":
		var pic:=root.get_texture().get_image()
		if pic.save_webp(folder+"/"+id+".webp",false,.93)!=OK:failures+=1
		if not bench and pic.save_webp(folder+"/"+id+"-web.webp",true,.91)!=OK:failures+=1
	var e:Environment=g.camera.environment if g.camera.environment else g.get_world_3d().environment
	var signature:=[str(g.camera.transform),g.camera.fov,g.sun.light_energy,str(g.sun.rotation),e.tonemap_exposure,e.tonemap_white,str(g.camera.environment!=null),g.wild.travel_time]
	print("MATCH24 ",id," ",JSON.stringify(signature))
	counts+=1

func portrait(job:int):
	g.draft.job=job
	g.draft.race=0
	g.draft.dye=0
	g.hero.outfit(0,job,0)
	g.aim(g.hero,Vector2(.18,1.))
	var anchor:Vector3=g.hero.position+Vector3.UP*1.28
	await photo(["hero","mage","duelist"][job],anchor,Vector3(1.36,.37,3.16))

func perf():
	var times:=[]
	var begin:=Time.get_ticks_msec()
	var anchor:Vector3=g.hero.position+Vector3(0.,.72,-1.4)
	var last:=Time.get_ticks_usec()
	var mem:=0
	var calls:=0
	var faces:=0
	var nodes:=0
	while Time.get_ticks_msec()-begin<60000 or times.size()<60:
		var time:=float(times.size())/60.
		g.camera.position=anchor+Vector3(6.+sin(time*.57)*1.8,7.7,10.5)
		g.camera.look_at(anchor)
		g.hero.pose(.016,"run",fmod(time,.86))
		await process_frame
		if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
		var now:=Time.get_ticks_usec()
		times.append((now-last)*.001)
		last=now
		mem=maxi(mem,OS.get_static_memory_usage())
		nodes=maxi(nodes,int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)))
		calls=maxi(calls,int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		faces=maxi(faces,int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
	times.sort()
	print("PERF24 ",JSON.stringify({"level":q,"frames":times.size(),"seconds":(Time.get_ticks_msec()-begin)/1000.,"median_ms":snappedf(times[times.size()>>1],.01),"p95_ms":snappedf(times[int(times.size()*.95)],.01),"godot_mib":snappedf(mem/1048576.,.1),"calls_max":calls,"faces_max":faces,"nodes_max":nodes}))

func go():
	seed(793)
	g=load("res://world.tscn").instantiate()
	g.save_path="user://compare-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.draft.job=0
	g.draft.preset()
	g.command("enter")
	g.set_process(false)
	g.set_physics_process(false)
	g.hud.get_parent().hide()
	g.sound.set_enabled(false)
	g.display16.adaptive=false
	g.display16.shadow_mode=2
	g.quality=q
	g.tune_rendering()
	g.quest_taken=true
	g.spawn_stage(1)
	g.hero.position=Vector3(0,0,3.6)
	g.aim(g.hero,Vector2(.18,1.))
	if bench:
		await photo("bridge",Vector3(1.5,.55,.8),Vector3(6.,7.5,10.))
		await perf()
	else:
		await photo("bridge",Vector3(1.5,.55,.8),Vector3(6.,7.5,10.))
		await photo("bank",Vector3(3.46,.44,2.3),Vector3(3.25,2.34,4.6),18)
		for job in 3:await portrait(job)
		g.town.last_position=Vector2(16.,1.)
		g.spawn_stage(0,true)
		await photo("gate",g.hero.position+Vector3(1.,1.,-1.3),Vector3(6.,7.9,10.7))
		for area in [4,7,10,15,25]:
			seed(113+area)
			g.wild.enter(g.wild.center(area)+Vector2(3.,9.))
			await photo("zone"+str(area),g.hero.position+Vector3(0.,1.,-2.3),Vector3(6.,8.15,10.5))
		g.locals.enter(13,"dungeon",0)
		await photo("vault",g.hero.position+Vector3(0.,.7,-1.7),Vector3(6.,8.15,10.5))
	g.queue_free()
	await process_frame
	await process_frame
	print("FRAMES24 ",counts," errors ",failures)
	quit(int(failures>0))
