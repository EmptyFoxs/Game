extends SceneTree
var g
var out:=OS.get_environment("BELL_SHOTS")
const W=preload("res://belfry29/saltworks.gd")

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func snap(label:String):
	for i in 4:
		if g.page=="":g.step(1./60.)
		g.update_camera(.3)
		await process_frame
	await RenderingServer.frame_post_draw
	var view:=root.get_texture().get_image()
	if view.save_webp(out+"/"+label+".webp",false,.94)!=OK:
		quit(1)
		return
	print("BELL29 ",label," ",view.get_size())

func run():
	if out.is_empty():
		quit(1)
		return
	g=load("res://world.tscn").instantiate()
	g.save_path="user://qa_bell29_%s.cfg"%OS.get_process_id()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	await process_frame
	g.draft.preset()
	g.quality=3
	g.command("enter")
	g.muted=true
	g.command("world_open")
	g.wild.enter(W.ORIGIN+Vector2(0,-1.3))
	await snap("00-salt")
	var l=g.locals
	l.marks[W.OPEN]=true
	for i in 8:
		var id:String=["rope","wall","gate","boat","keeper","cells","hymn","boss"][i]
		l.enter(9,"belfry",i,id)
		g.notice_time=0.
		await snap("0"+str(i+1)+"-hall")
		if i==3:
			l.use("boat")
			l._approach("bank")
			for j in 112:g.step(1./60.)
			if not l.bell.river.aboard:
				quit(1)
				return
			await snap("09-row")
			l.marks.erase("bell29/rowing")
		if i==4:
			l.use("keeper")
			await snap("10-keeper")
			g.command("bell29:back")
		if i==5:
			g.command("guide_open")
			await snap("11-plan")
			g.command("guide_back")
	l.marks["bell29/drain"]=true
	l.enter(9,"belfry",3,"boat")
	g.notice_time=0.
	g.update_camera(1.)
	steer(Vector2(-8.,2.1))
	steer(Vector2(0.,2.1))
	if l.bell.river.aboard or l._pos().distance_to(Vector2(0.,2.1))>.67:
		quit(1)
		return
	await snap("12-ford")
	quit()

func steer(goal:Vector2):
	var base:=Vector2(159,g.hud.size.y-157)
	var contact:=InputEventScreenTouch.new()
	contact.index=3
	contact.position=base
	contact.pressed=true
	g.hud._input(contact)
	assert(g.hud.stick_id==3)
	var drag:=InputEventScreenDrag.new()
	drag.index=3
	for i in 380:
		var line:Vector2=goal-g.locals._pos()
		if line.length()<.32:break
		var point:Vector3=g.hero.position+Vector3(line.x,0.,line.y)
		var aim:Vector2=g.camera.unproject_position(point)-g.camera.unproject_position(g.hero.position)
		drag.position=base+aim.normalized()*(88. if line.length()>1.4 else 52.)
		g.hud._input(drag)
		g.step(1./60.)
	contact.position=drag.position
	contact.pressed=false
	g.hud._input(contact)
	for i in 4:g.step(1./60.)
