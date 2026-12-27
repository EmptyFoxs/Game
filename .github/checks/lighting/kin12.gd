extends "heroes28.gd"
# Frame both revisions in world coordinates. Only camera and time are
# controlled. Use the actual cast, sunlight, clothing and dialogue cues.
const STEPS=180
var sample:=OS.get_environment("SAMPLE")
var film:=OS.get_environment("PARTY_FILM")
var w
var a
var v
var family
var port
var base:Vector3
var cursor:=0

func setup(shore:bool):
	seed(117)
	g=load("res://world.tscn").instantiate()
	g.save_path="user://kin12-%d-%d.cfg"%[OS.get_process_id(),Time.get_ticks_usec()]
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.draft.job=0
	g.draft.preset()
	g.command("enter")
	if not g.muted:g.command("sound")
	g.hud.get_parent().hide()
	g.display16.adaptive=false
	g.display16.shadow_mode=2
	g.quality=3
	g.display16.reset()
	g.zoom_to=.66
	g.lens=.66
	w=g.wild
	a=w.wander
	v=a.village
	v.evidence=3
	v.stitches=4
	v.ending=1
	v.day=1
	v.paid=true
	v.promised=1
	a.grotto.choice=1
	a.grotto.large=4
	a.grotto.opened=true
	port=a.pier
	if shore:
		port.repair=1
		port.found=true
		port.answer=2
		port.day=1
		port.paid=true
		v.fourth.state=3
	g.watch.elapsed=540.
	w.travel_time=0.
	w.enter(Vector2(-232.22,9.2) if shore else a.POINTS[1]+Vector2(1.55,.65))
	g.face=Vector2.UP
	g.aim(g.hero,g.face)
	g.tune_rendering()
	g.update_camera(1.)
	for i in 4:await process_frame
	cursor=0
	if shore:
		port.update(w,DT)
		w.use()
		check(a.scene==port.BOY and port.boy.nina!=null,"children at the pier")
		base=port.boy.actor.global_position
		print("STOOL ",port.boy.nina.global_position-base)
	else:
		family=v.family._family(a)
		check(family!=null and family.has_node("Stesha"),"family at the spring")
		base=family.mother().global_position
		family.set_process(false)
		v._begin_talk(a)
		check(family.who==0,"mother greets")
		print("STESHA ",family.get_node("Stesha").global_position-base)

func finish():
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.queue_free()
	family=null
	port=null
	v=null
	a=null
	w=null
	g=null
	await process_frame
	await process_frame

func record(key:String,eye:Vector3,center:Vector3):
	g.camera.global_position=base+eye
	g.camera.fov=32.
	g.camera.look_at(base+center)
	for i in (3 if film.is_empty() else 1):
		await process_frame
		if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
	var env=g.camera.environment if g.camera.environment else g.get_world_3d().environment
	var scene:=[film,cursor,a.scene,v.beat,v.promised,port.answer,v.fourth.state,str(base),g.watch.time()]
	print("PAIR28 ",key," ",JSON.stringify([str(g.hero.global_position),str(g.camera.global_transform),g.camera.fov,g.sun.light_energy,str(g.sun.rotation),env.tonemap_exposure,env.tonemap_white,scene,g.detail_quality(),g.display16.shadow_mode,w.sail()]))
	check(w.active and not w.sail() and g.muted and not g.hero.visible and g.detail_quality()==3 and g.display16.shadow_mode==2,"settings "+key)
	if not folder.is_empty() and DisplayServer.get_name()!="headless":
		var image:=root.get_texture().get_image()
		check(image.get_size()==Vector2i(1152,648),"size "+key)
		check(image.save_png(folder+"/"+key+".png")==OK,"save "+key)
	count+=1

func line(beat:int):
	v.beat=beat
	v._speak(a)

func step_to(frame:int):
	while cursor<frame:
		if family:family._process(DT)
		else:port.update(w,DT)
		cursor+=1

func river():
	step_to(31)
	await record("domna-portrait",Vector3(.66,1.62,1.44),Vector3(.02,1.555,0))
	line(1)
	step_to(96)
	await record("stesha-portrait",Vector3(.44,1.67,1.53),Vector3(1.09,1.58,.06))
	await record("stesha-work",Vector3(.76,1.62,2.41),Vector3(1.,1.269,.3))
	line(2)
	step_to(162)
	await record("domna-work",Vector3(.67,1.52,2.24),Vector3(.37,1.276,.3))
	line(3)
	step_to(221)
	await record("domna-pair",Vector3(.48,1.48,3.23),Vector3(.545,1.25,.12))
	v.promised=2
	family.speak(-1)
	line(1)
	step_to(280)
	line(2)
	step_to(332)
	await record("stesha-pair",Vector3(-.28,1.49,3.14),Vector3(.545,1.25,.12))

func dock():
	step_to(25)
	await record("nina-portrait",Vector3(.42,1.49,1.28),Vector3(.94,1.415,.01))
	step_to(82)
	await record("nina-work",Vector3(.54,1.39,2.03),Vector3(.86,1.29,.04))
	port.answer=1
	step_to(127)
	await record("lenka-portrait",Vector3(.33,1.45,1.32),Vector3(.01,1.33,0.))
	step_to(150)
	await record("lenka-pair",Vector3(.43,1.28,2.68),Vector3(.43,1.20,0.))
	step_to(205)
	await record("lenka-work",Vector3(.19,1.45,1.89),Vector3(.0,1.16,.12))
	port.answer=2
	step_to(266)
	await record("nina-pair",Vector3(-.32,1.27,2.53),Vector3(.43,1.21,0.))

func play(shore:bool):
	for k in STEPS:
		if not shore:
			if k==16:line(1)
			if k==71:line(2)
			if k==133:line(3)
		step_to(1+floori(k*(1.57 if shore else 1.17)))
		if shore:await record("%04d"%k,Vector3(.43,1.28,2.54),Vector3(.43,1.21,0.))
		else:await record("%04d"%k,Vector3(.48,1.48,3.09),Vector3(.545,1.27,.12))

func run():
	if DisplayServer.get_name()=="headless":
		root.size=Vector2i(1152,648)
		await process_frame
	check(sample in ["before","after"],"SAMPLE")
	for shore in [false,true]:
		if film!="" and shore!=(film=="shore"):continue
		await setup(shore)
		if film!="":await play(shore)
		elif shore:await dock()
		else:await river()
		await finish()
	check(count==(12 if film=="" else STEPS),"count")
	print("KIN12 ",count," errors ",errors)
	quit(int(errors>0))
