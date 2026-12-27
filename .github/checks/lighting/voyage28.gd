extends SceneTree
# Silent in-engine footage. Show the first landing from the water, a
# sustained turn under power, and decay at anchor. Use the normal movement
# controller and the normal streaming radius, with only the camera detached.
const RATE:=24
const DT:=1./RATE
const PORT:=Vector2(-254.67,14.53)
const LAND:=Vector2(-234.3,9.45)
var shot:=OS.get_environment("VOYAGE")
var folder:=OS.get_environment("VOYAGE_OUT")
var g
var w
var count:=0
var errors:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	run.call_deferred()

func check(ok:bool,label:String):
	if ok:return
	if errors==0:push_error(label)
	errors+=1

func frame(target:Vector3,offset:Vector3):
	g.camera.position=target+offset
	g.camera.look_at(target)
	await process_frame
	if folder!="":
		await RenderingServer.frame_post_draw
		var image:=root.get_texture().get_image()
		check(image.save_png(folder+"/%04d.png"%count)==OK,"save frame")
	count+=1

func jetty():
	w.enter(Vector2(-239.4,11.1))
	g.hero.hide()
	w.places.set_focus(Vector2(10000.,10000.))
	for i in RATE*3:
		g.step(DT)
		var t:=smoothstep(0.,1.,float(i)/(RATE*3-1))
		var at:=Vector3(-246.52+t*1.35,.41+t*.64,17.02)
		await frame(at,Vector3(-2.1+t*3.2,2.57+1.26*t,5.3+t*2.75))

func helm():
	w.enter(Vector2(-420,16))
	var turn:=0.
	var load_peak:=0.
	var trail:=0
	var initial=w.root
	for i in RATE*6:
		var t:=float(i)*DT
		turn=smoothstep(.9,3.5,t)*2.67
		g.move_dir=Vector2.UP.rotated(turn)*.83 if t<4.16 else Vector2.ZERO
		g.step(DT)
		var sea=w.sea
		check(w.sail() and w.root==initial,"uninterrupted turn")
		load_peak=maxf(load_peak,absf(sea.vessel.heel))
		trail=maxi(trail,sea.wake.track.size())
		var p:Vector3=g.hero.position
		var focus:=p+Vector3(-.55*sin(turn),.53,.55*cos(turn))
		var arm:=Vector3(4.15+1.5*sin(t*.53),5.1+sin(t*.44)*1.47,6.61-1.54*sin(t*.61))
		await frame(focus,arm)
		if i%24==0:print("TURN ",i," ",w.pos()," rows ",sea.wake.track.size()," power ",sea.vessel.force)
	print("BANK ",load_peak," rows ",trail," strokes ",w.sea.spray.oars)
	check(load_peak>.02 and trail>=12 and w.sea.spray.oars>0,"bow and oar contacts")
	check(not w.sea.wake.visible and w.sea.spray.multimesh.visible_instance_count==0,"foam dispersed")

func approach():
	w.enter(PORT)
	var initial=w.root
	var landings:=0
	var launch:bool=w.sail()
	check(launch,"start afloat")
	for i in RATE*5:
		var d:Vector2=LAND-w.pos()
		g.move_dir=d.normalized()*.92 if d.length()>.48 else Vector2.ZERO
		g.step(DT)
		if launch!=w.sail():
			launch=w.sail()
			landings+=1
			print("CHANGE ",i," ",w.pos()," ",launch)
		if not launch:
			check(not w.sea.boat.visible and w.sea.wake.track.is_empty() and w.sea.spray.stamps==0,"water left behind")
		check(w.root==initial and w.pos().y<15. and g.page=="","northern channel")
		var t:=smoothstep(.0,4.35,float(i)*DT)
		var target:Vector3=g.hero.position+Vector3(.52,1.0,.53)
		await frame(target,Vector3(-4.4+6.1*t,6.74,8.45))
	print("RETURN ",w.pos()," landings ",landings)
	check(landings==1 and not launch and w.pos().distance_to(LAND)<1.,"one landing")

func run():
	seed(117)
	g=load("res://world.tscn").instantiate()
	g.save_path="user://voyage28_%d.cfg"%Time.get_ticks_usec()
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
	g.tune_rendering()
	w=g.wild
	g.watch.elapsed=48.
	w.travel_time=0.
	if shot=="jetty":await jetty()
	elif shot=="helm":await helm()
	elif shot=="approach":await approach()
	else:check(false,"unknown shot")
	g.queue_free()
	await process_frame
	await process_frame
	print("VOYAGE28 ",shot," ",count," frames, ",errors," errors")
	quit(int(errors>0))
