extends SceneTree
var errors:=[]
var g
var w
var b
var count:=0
var cap:=OS.get_environment("CAPTURE")
func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("begin")
func check(ok:bool,what:String):
	count+=1
	if not ok:errors.append(what)
func snap(name:String):
	if cap=="" or DisplayServer.get_name()=="headless":return
	g.update_camera(1.)
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(cap+"/"+name+".png")
func get_mark(hz:int):
	for i in 4*hz:
		if b.recovery<=0. and absf(b.cursor()-b.center)<=.024:return
		b.tick(1./hz)
func begin():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://test_work_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.draft.preset()
	g.command("enter")
	g.sound.set_enabled(false)
	w=g.wild
	b=w.harvest
	w.enter(w.START)
	g.command("site:starter0")
	for i in 150:
		g.step(1./60.)
		if b.active():break
	check(b.active() and b.item==0 and w.pos().distance_to(w.objs.starter0.pos)<=1.5,"approach ore")
	check(not w.depleted.has("starter0") and g.page=="" and not paused,"no instant reward")
	await process_frame
	await process_frame
	check(g.hud.zones.has("harvest_hit") and not g.hud.zones.has("world_use"),"work controls")
	get_mark(60)
	await snap("ore")
	var point:Vector2=g.hud.zones.get("harvest_hit",Rect2()).get_center()
	for press in [true,false]:
		var e=InputEventScreenTouch.new()
		e.position=point
		e.index=8
		e.pressed=press
		g.hud._input(e)
	check(b.stage==1 and b.perfect==1,"touch")
	g.command("harvest_hit")
	check(b.stage==1 and b.failed==0,"anti-spam")
	b.tick(.18)
	await snap("impact")
	g.command("harvest_back")
	check(not b.active() and w.available(w.objs.starter0),"cancel")
	w.use("starter0")
	for i in 2:
		b.tick(.37)
		b.phase=0.
		g.command("harvest_hit")
	check(not w.available(w.objs.starter0) and b.failed==2,"broken node")
	b.tick(.65)
	w.travel_time+=21.
	w.refresh()
	check(w.available(w.objs.starter0),"recover from failure")
	w.use("starter0")
	g.command("pause")
	check(not b.active() and g.page=="pause","pause clears")
	g.command("resume")
	w.use("starter0")
	b.tick(22.)
	check(not b.active() and w.available(w.objs.starter0),"timeout")
	for hz in [30,60,120]:
		for i in 6:
			var s:Dictionary=w.objs.starter0
			s.slot=i
			s.title=w.data.LABELS[i]
			w.depleted.erase(s.key)
			w.refresh()
			var stock:int=g.gear.stock(i)
			w.use("starter0")
			check(b.active(),"activate")
			for j in b.rounds:
				get_mark(hz)
				g.command("harvest_hit")
			check(b.final and b.perfect==b.rounds and w.depleted.has(s.key),"perfect reward %d %d"%[hz,i])
			check(g.gear.stock(i)==stock+2+int(i<4),"one perfect bonus")
			g.command("harvest_hit")
			b.tick(.5)
			check(not b.active() and g.gear.stock(i)==stock+2+int(i<4),"no repeat payout")
	var cfg=g.profiles.transfer.decode(g.profiles.export_hero(0))
	check(cfg!=null and cfg.get_value("explore","skill5")==6,"hero transfer")
	if cfg!=null:
		b.fresh()
		b.read_save(cfg)
		check(b.skill[0]==6 and b.skill[5]==6,"profession reload")
	g.queue_free()
	await process_frame
	await process_frame
	print("HARVEST ",count," checks, errors=",errors)
	quit(int(not errors.is_empty()))
