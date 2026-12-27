extends "heroes28.gd"

# Same authored camera path on both revisions. Only the hero's collision
# centre is tracked. Never aim at an animated bone or chase a lost companion.
const NAMES:=["master","mel"]
const PASSAGE:=Vector2(-48.,80.)
var film:=OS.get_environment("PARTY_FILM")
var old:=OS.get_environment("SAMPLE")=="before"
var t
var c

func setup(chapter:int):
	seed(386)
	g=load("res://world.tscn").instantiate()
	g.save_path="user://party28-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	g.hud.get_parent().hide()
	g.display16.adaptive=false
	g.display16.shadow_mode=2
	g.quality=3
	g.display16.reset()
	t=g.trail
	c=t.company
	t.index=chapter-1
	t.decisions[0]=1
	if chapter>6:t.decisions[5]=1
	c.party=[0,1]
	if chapter==1:
		t.decisions[0]=0
		t.index=12
		t.voyage._launch(t,0,true)
	else:t.begin()
	g.watch.elapsed=528.
	g.watch.tick(.001)
	g.tune_rendering()
	g.notice_time=0.
	g.hero.pose(DT,"idle",0.)

func finish():
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	t.set_area(false)
	g.queue_free()
	t=null
	c=null
	g=null
	await process_frame
	await process_frame

func step():
	c.tick(t,DT)
	# In dev8 a resident receives its animation clock from _process. Use
	# one tick per simulated frame, even when no image is requested.
	if old:
		var npc=c.march.members[0].node
		npc.set_process(false)
		npc._process(DT)

func frame(key:String,target:=Vector3.ZERO,arm:=Vector3.ZERO):
	if not arm.is_zero_approx():
		g.camera.global_position=target+arm
		g.camera.look_at(target)
	if not film.is_empty():key="%04d"%count
	for j in (3 if film.is_empty() else 1):
		await process_frame
		if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
	var env=g.camera.environment if g.camera.environment else g.get_world_3d().environment
	print("PAIR28 ",key," ",JSON.stringify([str(g.hero.global_position),str(g.camera.global_transform),g.camera.fov,g.sun.light_energy,str(g.sun.rotation),env.tonemap_exposure,env.tonemap_white,g.detail_quality(),g.display16.shadow_mode,g.wild.sail()]))
	check(g.detail_quality()==3 and g.display16.shadow_mode==2 and g.page=="","settings "+key)
	check(c.march.members.size()==2 and g.hero.is_visible_in_tree(),"party "+key)
	if not folder.is_empty() and DisplayServer.get_name()!="headless":
		var pic:=root.get_texture().get_image()
		check(pic.get_size()==(Vector2i(1152,648) if film.is_empty() else Vector2i(960,540)),"size")
		check(pic.save_png(folder+"/"+key+".png")==OK,"write "+key)
	count+=1

func gate():
	setup(1)
	var axis:=Vector2(1,-1).normalized()
	var end:=PASSAGE+axis*8.
	g.hero.position=g.floor_pos(PASSAGE-axis*8.)
	g.face=axis
	g.lens=.76
	g.zoom_to=.76
	g.camera_target=g.hero.position
	var lag:=0.
	var together:=INF
	for k in 300:
		var at:Vector2=g.xz(g.hero.position)
		var aim:=end if k<225 else PASSAGE+axis*5.2
		var d:=at.move_toward(aim,DT*5.)-at
		if d.length()>.001:
			g.face=d.normalized()
			g.aim(g.hero,g.face)
		g.move_unit(g.hero,d)
		g.hero.pose(DT,"run" if d.length()>.001 else "idle",0.)
		t.voyage.land.focus(g.xz(g.hero.position))
		step()
		var a:Vector3=c.march.members[0].node.position
		var b:Vector3=c.march.members[1].node.position
		if k<=190:lag=maxf(lag,maxf(a.distance_to(g.hero.position),b.distance_to(g.hero.position)))
		together=minf(together,a.distance_to(b))
		var centre:Vector3=g.hero.position+Vector3.UP*.69-Vector3(axis.x,0.,axis.y)*1.4
		if film.is_empty():
			g.update_camera(DT)
			if k==81:await frame("master-road")
			if k==124:await frame("mel-road")
			if k==237:await frame("master-turn",centre,Vector3(1.71,7.56,6.17))
			if k==299:await frame("mel-turn",g.hero.position+Vector3.UP*.86,Vector3(2.07,8.29,6.51))
		elif k%2==0:
			var reverse:=smoothstep(193.,259.,float(k))
			await frame("",centre+Vector3(axis.x,0.,axis.y)*reverse*2.7,Vector3(-3.06,10.22,4.23))
	print("GATE28 ",lag," minimum gap ",together)
	check(lag>12. if old else lag<3.65,"gate regression")
	await finish()

func portrait(i:int):
	var label:String=NAMES[i]
	# Both are recruited in the normal ledger. Stage the hero by the
	# first wire of chapter 32, or at the starting stones of chapter 6.
	setup(32 if i==0 else 6)
	var origin:Vector2=g.xz(g.hero.position)
	if i==0:
		origin=t.traps[0].at+Vector2(0.,2.85)
		g.hero.position=g.floor_pos(origin)
	g.face=Vector2.UP
	var seat:Vector3=g.floor_pos(origin+Vector2(1.28 if i else -1.28,1.60))
	for k in 83:
		step()
		if k==0:check(c.delay[i]>0.,"missing assistance")
		if k==39:
			print("WORK28 ",label," ",c.march.members[i].node.transform," seat ",seat)
			if not old:check(c.march.members[i].act>0. and not c.march.members[i].reply,"wrong gesture")
		if not film.is_empty() or k==39:
			var u:=smoothstep(0.,82.,float(k))
			var view:=Vector3(3.01,.60,-1.28) if i else Vector3(-3.61,1.13,-1.64)
			var centre:=seat+(Vector3(.1,1.32,-.19) if i else Vector3(.10,.99,-.23))
			await frame(label+"-work",centre,view.rotated(Vector3.UP,(u-.5)*.49))
	await finish()
	# The same stationary company at the beginning of a quiet street.
	setup(1)
	g.face=Vector2.UP
	g.hero.position=g.floor_pos(Vector2(-64,96))
	t.voyage.land.focus(g.xz(g.hero.position))
	seat=g.hero.position+Vector3(1.28 if i else -1.28,0.,1.60)
	for k in 82:step()
	var side:=1. if i else -1.
	for k in 45:
		step()
		if not film.is_empty() or k==24:
			var u:=smoothstep(0.,44.,float(k))
			var view:=Vector3(2.92*side,.59,.19 if i else -.56).rotated(Vector3.UP,side*(u-.5)*.71)
			await frame(label+"-tools",seat+Vector3.UP*1.52,view)
	g.panel("pause")
	g.command("company23")
	g.command("company23_view"+str(i))
	g.command("company23_talk%d_0"%i)
	g.command("company23_back")
	g.panel("")
	check(c.requests[i]==1,"accept "+label)
	for k in 82:
		step()
		if k==42:
			print("REPLY28 ",label," ",c.march.members[i].node.transform," seat ",seat," ",g.notice)
			if not old:check(c.march.members[i].act>0. and c.march.members[i].reply,"no answer "+label)
		if not film.is_empty() or k==42:
			var u:=smoothstep(0.,81.,float(k))
			var view:=Vector3(-.48*side,.64,-3.35).rotated(Vector3.UP,side*(u-.5)*.41)
			await frame(label+"-talk",seat+Vector3(0.,1.36,-.09),view)
	await finish()

func run():
	if film.is_empty() or film=="gate":await gate()
	for i in 2:
		if film.is_empty() or film==NAMES[i]:await portrait(i)
	check(count==(10 if film.is_empty() else (150 if film=="gate" else 210)),"frame count")
	print("PARTY28 ",count," errors ",errors)
	quit(int(errors>0))
