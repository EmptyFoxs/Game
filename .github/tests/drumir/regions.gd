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
	await tap("adventure_open")
	await snap("adventures")
	await tap("region_open")
	check(g.page=="region_book" and paused,"almanac")
	await snap("regions")
	var coins:int=g.town.data.silver
	var ore:int=g.gear.stock(0)
	w.harvest.stone=3
	await tap("stone_trade")
	g.command("stone_trade")
	check(g.gear.stock(0)==ore+2 and g.town.data.silver==coins+7 and w.harvest.stone==0,"one exchange")
	await tap("region_one")
	check(l.active and l.vault and not paused,"large hall")
	await snap("locks")
	await tap("guide_open")
	check(not g.hud.zones.has("guide_replay"),"no restart of normal levels")
	await snap("floor")
	g.command("guide_back")
	l._leave()
	w.enter(w.START)
	await tap("world_map")
	g.wild.atlas._city(7)
	await snap("chart")
	await tap("region_open")
	check(g.region_book.selected==7,"current map selection")
	await snap("frontier")
	await tap("region_next")
	check(g.region_book.selected==8,"switch region")
	await tap("region_back")
	check(g.page=="atlas" and w.atlas._picked==7,"return to map")
	g.command("chart_back")
	var target:=range(36) if cap=="" else [0]
	for i in target:
		w.enter(w.center(i)+w.START)
		g.command("world_map")
		w.atlas._city(i)
		g.command("region_open")
		g.command("region_one")
		check(w.auto_interact=="vault"+str(i),"route "+str(i))
		for n in 210:
			g.step(1./30.)
			if not w.active:break
		check(l.active and l.vault and l.region==i,"entrance "+str(i))
		if not l.active:continue
		l._leave()
		check(w.active and w.region(w.pos())==i,"exit "+str(i))
		await process_frame
	if w.active:
		g.command("world_map")
		w.atlas._city(w.region(w.pos()))
		g.command("region_open")
		g.command("region_deep")
		for n in 210:
			g.step(1./30.)
			if not w.active:break
		check(l.active and l.hostile() and not l.vault,"standard descent")
	g.queue_free()
	await frames()
	print("REGIONS ",count," checks, errors=",errors)
	quit(int(not errors.is_empty()))
