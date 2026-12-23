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
	await tap("adventure_open")
	await snap("adventure")
	await tap("atlas15_open")
	check(g.page=="atlas15" and paused,"hub")
	await snap("atlas")
	for item in [["ret15_open","ret15"],["exp15","exp15"],["realm15","realm15"],["rel15_open","rel15"],["elem15","elem15"],["atlas15_story","saga"]]:
		await tap(item[0])
		check(g.page==item[1] and paused,"page "+item[1])
		await snap(item[1])
		for i in range(3):
			if g.page!=item[1]:break
			check(g.menu_back(),"back "+item[1])
			await frames()
		check(g.page=="atlas15" and paused,"back to hub "+item[1])
	for i in range(1,9):check(not g.hud.zones.has("atlas15_volume_"+str(i)),"concealed volume")
	for n in 240:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
	g.hud.queue_redraw()
	for i in 9:
		await tap("atlas15_volume_"+str(i))
		check(g.page=="saga" and g.saga.selected==i and g.saga.view=="shelf","direct volume")
		g.menu_back()
		await frames()
	g.saga.fresh()
	await tap("atlas15_back")
	await tap("adv_back")
	check(g.page=="" and g.visible and not paused,"return")
	# A transfer must include all new systems, even when the hero has
	# never entered a dungeon, and importing must never grant rewards.
	g.relics.souls=9
	g.realm.stores[2]=2
	g.retinue.roster=2
	g.elements.flask=1
	g.expedition.rescued=true
	g.save_game()
	var cfg:=ConfigFile.new()
	check(cfg.load(g.save_path)==OK,"read")
	var t=load("res://profiles/transfer.gd").new()
	var packed=t.encode(cfg)
	var decoded=t.decode(packed)
	check(decoded!=null,"transfer")
	if decoded!=null:
		for section in ["retinue","elements","exp15","realm15","relics"]:
			check(decoded.has_section(section),"lost "+section)
		decoded.save(g.save_path)
		g.load_profile()
		check(g.retinue.roster==2 and g.elements.flask==1 and g.expedition.rescued,"partial transfer")
		check(g.realm.stores[2]==2 and g.relics.souls==9,"partial realm/weapon")
	print("ATLAS15 ",count," checks, errors ",errors)
	quit(int(not errors.is_empty()))
