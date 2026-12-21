extends SceneTree
var errors:=[]
var count:=0
var cap:=OS.get_environment("CAPTURE")
var g
var w
var l
func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")
func check(ok:bool,desc:String):
	count+=1
	if not ok:errors.append(desc)
func frames():
	await process_frame
	await process_frame
func snap(name:String):
	if cap=="" or DisplayServer.get_name()=="headless":return
	if g.page=="":g.update_camera(1.)
	await frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(cap+"/"+name+".png")
func tap(k:String):
	await frames()
	var h=g.hud
	check(h.zones.has(k),"missing "+k)
	if not h.zones.has(k):return
	var b:Rect2=h.zones[k]
	check(Rect2(Vector2.ZERO,h.size).encloses(b),"outside "+k)
	for other in h.zones:
		if k!=other:check(not b.intersects(h.zones[other]),k+" overlaps "+other)
	for pressed in [true,false]:
		var e=InputEventScreenTouch.new()
		e.pressed=pressed
		e.position=b.get_center()
		e.index=1
		h._input(e)
	await frames()
func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://almanac_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.draft.preset()
	g.command("enter")
	g.sound.set_enabled(false)
	w=g.wild
	l=g.locals
	var m=g.motion
	for hz in [30,60,120]:
		var aim:=Vector2.UP
		for i in hz:
			aim=m.roll(aim,Vector2.RIGHT,float(i)/hz,float(i+1)/hz)
		check(absf(aim.angle_to(Vector2.UP)+.45)<.001,"roll cap at %d Hz"%hz)
		check(m.roll(aim,Vector2.LEFT,.33,.86)==aim,"committed roll")
		check(m.roll(aim,-aim,0.,.3)==aim,"no accidental U-turn")
	for mass in [.73,1.,1.64]:
		var u:={"kind":"knight","pack":{"mass":mass}}
		check(is_equal_approx(m.mob_inverse(u)*mass,.92),"mass transfer")
	for cmd in ["adventure_open","legends_open"]:await tap(cmd)
	check(g.page=="legends14" and paused,"guide opening")
	await snap("legends")
	for i in 7:
		await tap("legend_row_"+str(i))
		check(g.legends14.pick==i,"selected entry")
		if i==3 or i==4:
			await tap("legend_go")
			check(g.page=="region_book" and g.region_book.selected==(20 if i==4 else 0),"route to hall")
			await tap("region_back")
		if i==0:
			await tap("legend_go")
			check(g.page=="arena14","arena registration")
			await tap("vet_back")
		if i==6:
			await tap("legend_go")
			check(g.page=="legends14" and g.legends14.note!="","no market from city")
		check(g.page=="legends14","return to guide")
	await tap("legend_back")
	await tap("adv_back")
	check(g.page=="" and not paused,"back")
	w.enter(Vector2(-420,16))
	var drift:=[]
	for hull in [0,2]:
		g.stable.ship=hull
		g.state="idle"
		m.stop()
		for i in 60:m.walk(Vector2.UP,7.2,1./60.,true)
		check(m.ahead(.25).is_zero_approx(),"no lead when idle")
		g.state="run"
		check(m.ahead(.25).y<-.6,"camera looks ahead on water")
		var overrun:=0.
		for i in 25:
			overrun-=m.walk(Vector2.RIGHT,7.2,1./60.,true).y
			check(m.velocity.length()<=7.201,"turn speed cap")
		drift.append(overrun)
		m.stop()
		check(m.ahead(.25).is_zero_approx(),"no look ahead after stop")
	check(drift[1]>drift[0]+.08,"drakkar needs wider arc")
	var uid:String=g.save_path
	g.queue_free()
	await frames()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(uid))
	print("LEGENDS ",count," checks, errors ",errors.slice(0,10))
	quit(0 if errors.is_empty() else 1)
