extends SceneTree
# Exercise real Android-style down/drag/up, hold, cancellation and controls
# at 16:9 and 20:9. None of the input paths rely on a slot's visual index.
var g
var h
var p
var pad
var checks:=0
var failures:=[]
var cap:=OS.get_environment("CAPTURE")
var file:="user://touch16_%d.cfg"%Time.get_ticks_usec()
func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if ok:return
	failures.append(label)
	if failures.size()<20:push_error(label)

func draw():
	h.queue_redraw()
	await process_frame
	await process_frame

func snap(tag:String):
	if cap=="" or DisplayServer.get_name()=="headless":return
	g.update_camera(1.)
	await draw()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(cap+"/touch16_"+tag+".png")

func send(at:Vector2,down:bool,id:=1,cancel:=false):
	var event:=InputEventScreenTouch.new()
	event.position=at
	event.pressed=down
	event.index=id
	event.canceled=cancel
	h._input(event)

func tap(key:String):
	await draw()
	check(h.zones.has(key),"missing "+key+" page "+g.page)
	if not h.zones.has(key):return
	var box:Rect2=h.zones[key]
	for other in h.zones:
		if other!=key:check(not box.intersects(h.zones[other]),key+" overlaps "+other)
	send(box.get_center(),true)
	send(box.get_center(),false)
	await draw()

func layout():
	var view:=Rect2(Vector2.ZERO,h.size)
	var rects:=[]
	for i in 4:
		var key:="mastery"+str(i)
		check(h.zones.has(key),key)
		if not h.zones.has(key):continue
		var r:Rect2=h.zones[key]
		check(view.encloses(r) and r.has_point(pad.skill(h,i)),key+" bounds")
		for other in h.zones:
			if other!=key:check(not r.intersects(h.zones[other]),key+" overlaps "+other)
		rects.append(r)
	for id in ["kit_toggle","belt_use"]:
		if h.zones.has(id):
			var box:Rect2=h.zones[id]
			check(view.encloses(box),id+" inside")
			for other in h.zones:
				if other!=id:check(not box.intersects(h.zones[other]),id+" intersects "+other)
			rects.append(box)
	if not h.touch:return
	for i in 6:
		var c:Vector2=h.action_center(i)
		var r:float=h.action_radius(i)
		check(view.grow(-r).has_point(c),"inside "+str(i))
		for other in i:
			check(c.distance_to(h.action_center(other))>=r+h.action_radius(other),"core circles "+str([i,other]))
		for b:Rect2 in rects:
			check(c.distance_to(c.clamp(b.position,b.end))>=r,"hit area overlap "+str([c,b]))

func controls():
	g.command("pause")
	g.command("settings16")
	g.command("touch16_open")
	await draw()
	check(g.page=="touch16" and paused,"paused")
	for name in h.zones:check(Rect2(Vector2.ZERO,h.size).encloses(h.zones[name]),"clip "+name)
	await tap("touch16_size2")
	await tap("touch16_reach0")
	await tap("touch16_rise2")
	await tap("touch16_labels1")
	check(pad.minimal and pad.scale>1. and pad.offset()==Vector2(16,-12),"adjust")
	await snap("settings")
	await tap("touch16_back")
	check(g.page=="settings16","return to parent")
	var cfg:=ConfigFile.new()
	check(cfg.load(file)==OK,"load")
	var read=load("res://input/touchpad.gd").new()
	read.read_save(cfg)
	check(read.offset()==pad.offset() and read.minimal and read.scale==pad.scale,"persist controls")
	cfg.set_value("touch16","button_size",-8)
	cfg.set_value("touch16","rise","broken")
	cfg.set_value("touch16","minimal",1)
	read.read_save(cfg)
	check(not read.minimal and read.scale==1. and read.rise==1,"reject invalid values")
	g.command("touch16_open")
	await tap("touch16_reset")
	check(not pad.minimal and pad.scale==1. and pad.offset()==Vector2.ZERO,"defaults")
	check(g.menu_back() and g.page=="settings16","android back")
	g.panel("")

func kit():
	var center:Vector2=h.zones.kit_toggle.get_center()
	var current:int=p.kit[p.selected]
	send(center,true)
	send(center,false,1,true)
	check(p.kit[p.selected]==current and pad.pointer==-20,"cancel switch")
	send(center,true)
	send(center+Vector2.UP*92,false)
	check(p.kit[p.selected]==current,"drag outside")
	await tap("kit_toggle")
	check(p.kit[p.selected]!=current and g.page=="","change kit")
	p.engage()
	await tap("kit_toggle")
	check(p.kit[p.selected]!=current and p.swap_lock>0.,"respect combat lock")
	await snap("lock")
	p.tick(4.1)
	await tap("kit_toggle")
	check(p.kit[p.selected]==current,"return to first kit")
	send(center,true)
	pad.tick(h,.5)
	send(center,false)
	check(g.page=="talents" and p.tab==3 and p.kit[p.selected]==current,"hold edits without changing kit")
	g.command("talent_back")
	await draw()
	check(g.page=="" and pad.pointer==-20,"close editor")

func spells():
	# Hold an aimed cast in slot four while walking. Return to its centre to cancel.
	var c:Vector2=h.zones.mastery3.get_center()
	var here:Vector2=g.camera.unproject_position(g.hero.position)
	var aim:Vector2=here.direction_to(g.camera.unproject_position(g.foes[1].node.position))*78.
	send(Vector2(200,550),true,0)
	h.drag(0,Vector2(230,550))
	send(c,true)
	h.drag(1,c+aim)
	check(h.sight.slot==3 and h.sight.moved and h.stick_id==0,"aim with two fingers")
	await snap("aim")
	send(c,false)
	check(p.cd[3]==0 and h.sight.pointer==-20 and h.stick_id==0,"cancel only spell")
	send(Vector2(230,550),false,0)
	send(c,true)
	h.drag(1,c+aim)
	send(c+aim,false)
	check(p.cd[3]>0. and g.foes[1].hp<5000,"cast from fourth")
	for i in 3:
		await tap("mastery"+str(i))
		check(p.cd[i]>0,"cast from "+str(i))

func keyboard():
	h.touch=false
	await draw()
	var start:int=p.kit[p.selected]
	var event:=InputEventKey.new()
	event.pressed=true
	event.physical_keycode=KEY_Z
	h._input(event)
	check(p.kit[p.selected]!=start,"keyboard swap")
	h._input(event)
	check(p.kit[p.selected]==start,"keyboard swap back")
	g.mana=g.max_mana
	for i in 4:
		event.physical_keycode=[KEY_1,KEY_2,KEY_3,KEY_4][i]
		h._input(event)
		check(p.cd[i]>0.,"slot shortcut "+str(i))
	g.hp=g.max_hp*.5
	event.physical_keycode=KEY_5
	h._input(event)
	check(g.crafting.stock("tea")==1 and g.hp>g.max_hp*.5,"belt shortcut")
	h.touch=true

func run():
	root.size=Vector2i(1280,720)
	g=load("res://world.tscn").instantiate()
	g.save_path=file
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	h=g.hud
	p=g.paths
	pad=g.touchpad
	await draw()
	g.draft.job=1
	g.draft.preset()
	g.command("enter")
	g.town.data.xp=10000
	p.fresh()
	p.selected=0
	g.quest_taken=true
	g.spawn_stage(1)
	g.panel("")
	g.hero.position=Vector3(0,0,10)
	g.mana=g.max_mana
	for i in g.foes.size():
		var f=g.foes[i]
		f.node.position=g.hero.position+[Vector3.LEFT*2.,Vector3.RIGHT*2.,Vector3.FORWARD*3.,Vector3.BACK*2.][i]
		f.hp=5000
		f.maximum=5000
	g.update_camera(1.)
	await draw()
	await controls()
	await draw()
	await snap("battle")
	await kit()
	await spells()
	p.reset_combat()
	g.crafting.bag.tea=2
	g.bag.belt="tea"
	await keyboard()
	p.reset_combat()
	for width in [1280,1600]:
		root.size=Vector2i(width,720)
		for option in [[1,1,1,false],[0,2,0,false],[2,0,0,false],[2,2,2,true]]:
			pad.button_size=option[0]
			pad.reach=option[1]
			pad.rise=option[2]
			pad.minimal=option[3]
			await draw()
			layout()
		await snap("compact"+str(width))
		h.touch=false
		await draw()
		layout()
		h.touch=true
	pad.read_save(ConfigFile.new())
	g.wild.enter(g.wild.START)
	await draw()
	layout()
	await snap("world")
	g.locals.enter(28,"dungeon")
	await draw()
	layout()
	await snap("vault")
	g.queue_free()
	await process_frame
	for s in [file,file+".profiles"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(s))
	print("TOUCH16 ",checks," checks, ",failures.size()," errors")
	quit(0 if failures.is_empty() else 1)
