extends SceneTree
# Integration test covering the settings menus and transport of a whole profile.
var g
var h
var failures:=0
var checks:=0

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(label)

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func frames():
	await process_frame
	await process_frame

func snap(label:String):
	var folder:=OS.get_environment("CAPTURE")
	if folder=="" or DisplayServer.get_name()=="headless":return
	await frames()
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(folder+"/"+label+".png")==OK,label)

func tap(key:String):
	await frames()
	check(h.zones.has(key),"missing "+key+" on "+g.page)
	if not h.zones.has(key):return
	var box:Rect2=h.zones[key]
	check(Rect2(Vector2.ZERO,h.size).encloses(box) and box.size.y>=52.,"touch area "+key)
	for other in h.zones:
		if other!=key:check(not h.zones[other].intersects(box),key+" overlaps "+other)
	for down in [true,false]:
		var evt:=InputEventScreenTouch.new()
		evt.pressed=down
		evt.index=1
		evt.position=box.get_center()
		h._input(evt)

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://display-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	h=g.hud
	g.command("enter")
	g.paths.selected=2
	g.paths.names[2]=["Зима","На вылазку"]
	g.town.data.xp=g.town.Growth.threshold(41)+13
	g.tracker.pin=g.tracker.Pin.SAGA
	var d=g.display16
	await tap("pause")
	await snap("pause")
	await tap("sheet")
	await snap("sheet")
	await tap("growth")
	await tap("growth_back")
	check(g.page=="sheet" and paused,"return from sheet growth")
	await tap("pause")
	await tap("settings16")
	check(g.page=="settings16" and paused and not g.visible,"hide 3D behind controls")
	await snap("settings")
	await tap("settings16_fps")
	check(Engine.max_fps==30 and d.rate==30,"cap30")
	await tap("quality")
	check(g.quality==2 and Engine.max_fps==30,"independent frame rate")
	await tap("settings16_fps")
	await tap("settings16_battery")
	check(Engine.max_fps==30 and d.rate==60 and g.detail_quality()==0 and not g.sun.shadow_enabled,"battery constraints")
	await snap("battery")
	await tap("settings16_battery")
	check(Engine.max_fps==60 and g.sun.shadow_enabled,"restore cap and lighting")
	await tap("touch16_open")
	await tap("touch16_size2")
	await tap("touch16_reach0")
	await tap("touch16_rise0")
	await tap("touch16_labels1")
	await tap("touch16_back")
	check(g.page=="settings16" and g.touchpad.minimal,"edit controls")
	await tap("zoom")
	await tap("settings16_auto")
	await tap("settings16_back")
	check(g.page=="pause" and paused,"return to pause")
	var cfg:=ConfigFile.new()
	check(cfg.load(g.save_path)==OK,"written")
	var transport:=preload("res://profiles/transfer.gd").new()
	var moved=transport.decode(transport.encode(cfg))
	check(moved is ConfigFile,"valid export")
	if moved is ConfigFile:
		check(moved.get_value("talents","n20")=="Зима" and moved.get_value("game","pin16")==1,"named sets and journal exported")
		check(moved.get_value("touch16","button_size")==2 and moved.get_value("touch16","reach")==0 and moved.get_value("touch16","minimal"),"controls exported")
		moved.set_value("touch16","reach",7)
		check(transport.decode(transport.encode(moved))==null,"reject invalid button")
	g.load_profile()
	check(g.town.level()==41 and g.town.progress()==13 and g.paths.names[2][1]=="На вылазку","keep XP and names")
	check(g.zoom_mode==1 and not d.adaptive and g.quality==2 and g.touchpad.rise==0,"persistent settings")
	g.command("settings16")
	await tap("settings16_reset")
	check(g.zoom_mode==0 and d.adaptive and g.quality==1 and d.rate==60,"defaults")
	check(g.menu_back() and g.page=="pause","Android back")
	await tap("resume")
	check(g.page=="" and g.visible and not paused,"resume")
	for i in 100:d.sample(.04)
	check(d.tier==0,"no drop during warmup or short stalls")
	for i in 300:d.sample(.04)
	check(d.tier==2,"sustained overload")
	g.tune_rendering()
	check(g.detail_quality()==0 and not g.sun.shadow_enabled and Engine.max_fps==60,"adaptive load")
	for i in 1800:d.sample(1./60.)
	check(d.tier==0,"recovery after stable frames")
	g.effects.clear()
	g.mote_pool.clear()
	for i in 62:g.sparks(Vector2.ZERO,Color.GREEN)
	for i in 26:g.step(1./60.)
	check(g.mote_pool.size()==48,"bounded effect pool")
	g.ring(Vector2.ONE,.8,Color.BLUE,.5)
	check(g.mote_pool.size()==47 and g.effects.back().type=="ring" and g.effects.back().color==Color.BLUE,"reuse effects")
	print("DISPLAY16 ",checks," checks, ",failures," failures")
	g.queue_free()
	await process_frame
	quit(1 if failures else 0)
