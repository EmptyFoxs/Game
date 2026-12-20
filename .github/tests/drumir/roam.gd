extends SceneTree
var game
var fails:=0
var checks:=0
var dump:=OS.get_environment("CAPTURE")
var hz:=1./60.
func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("start")
func check(b:bool,msg:String):
	checks+=1
	if not b:
		fails+=1
		push_error("%s  page=%s  pos=%s"%[msg,game.page,game.hero.position])
func frames(n:=2):
	for i in n:await process_frame
func snap(name:String):
	if dump.is_empty():return
	game.update_camera(1.) if game.page=="" else game.update_portrait() if game.page=="create" else null
	await frames(2)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(dump+"/"+name+".png")
func touch(id:int,at:Vector2,down:bool):
	var e=InputEventScreenTouch.new()
	e.position=at
	e.index=id
	e.pressed=down
	game.hud._input(e)
func press(key:String):
	var h=game.hud
	await frames()
	check(h.zones.has(key),"button "+key+" zones "+str(h.zones.keys()))
	if h.zones.has(key):
		var area:Rect2=h.zones[key]
		var at:=area.get_center()
		check(Rect2(Vector2.ZERO,h.size).has_point(at),"within "+key)
		if dump!="":print("press ",key," ",at)
		touch(1,at,true)
		touch(1,at,false)
	await frames()
func advance(n:int):
	for i in n:
		if game.page!="":break
		game.step(hz)
	if game.page!="create":game.update_camera(1.)
func visit(key:String):
	if game.page=="talk":await press("resume")
	await press("journal")
	await press("go_"+key)
	advance(950)
	check(game.page=="talk" and game.town.speaker==key,"meet "+key)
func spawn():
	game=load("res://world.tscn").instantiate()
	game.save_path="user://drumir_qa.cfg"
	root.add_child(game)
	game.sound.set_enabled(false)
	game.set_process(false)
	game.set_physics_process(false)
	await frames()
func start():
	var wh:=OS.get_environment("SIZE").split("x")
	if wh.size()==2:root.size=Vector2i(int(wh[0]),int(wh[1]))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://drumir_qa.cfg"))
	await spawn()
	print("play viewport ",root.size," logical ",game.hud.size)
	check(game.page=="create","creator")
	await snap("create")
	await press("class0")
	await snap("guard")
	await press("next")
	await press("next")
	await press("dye1")
	await press("enter")
	check(game.in_city,"entered city")
	await snap("street")
	await press("world_open")
	var w=game.wild
	check(w.active and not game.in_city,"world activated")
	advance(144)
	await snap("start")
	await press("world_map")
	await snap("world")
	check(w.count()==36 and w.atlas._port_labels.size()==15,"six ports and nine new mainland labels on the chart")
	for i in range(w.data.PORT_START,w.count()):
		var pt:Vector2=w.atlas._seal(i)
		touch(1,pt,true)
		touch(1,pt,false)
		await frames()
		check(w.atlas._picked==i and w.atlas._point==w.center(i),"tap seal "+str(i))
		var next:int=w.data.PORT_START if i==w.count()-1 else i+1
		if w.atlas._port_labels.has(next):
			var label:Vector2=w.atlas._port_labels[next].get_center()
			touch(1,label,true)
			touch(1,label,false)
			await frames()
			check(w.atlas._picked==next and w.atlas._point==w.center(next),"tap name "+str(next))
	await press("chart_den")
	check(w.atlas._point==w.packs.lair(w.atlas._picked),"den marker")
	await press("chart_back")
	await press("bag_open")
	check(game.page=="bag","field inventory")
	await press("bag_equip")
	check(game.page=="workshop","equip from inventory")
	await snap("gear")
	await press("gear_back")
	check(game.page=="bag","gear returns to inventory")
	await press("bag_back")
	for i in [0,1,2]:
		game.command("site:starter"+str(i))
		for frame in 540:
			advance(1)
			if w.harvest.active() and absf(w.harvest.cursor()-w.harvest.center)<.03:game.command("harvest_hit")
			if w.depleted.has("starter"+str(i)) and not w.harvest.active():break
		check(w.depleted.has("starter"+str(i)),"loot "+str(i))
	game.command("site:t_post")
	advance(130)
	check(game.page=="tale","interaction with Rada")
	await snap("tale")
	if game.page=="tale":w.back()
	while game.page=="tale":w.back()
	for n in [1,2]:
		game.command("site:v0_"+str(n))
		advance(141)
		check(game.page=="caravan","trade "+str(n))
		await snap("village"+str(n))
		w.back()
	var prev:Vector2=w.pos()
	var loot=game.gear.materials.duplicate()
	game.command("pause")
	game.command("title")
	await snap("title")
	game.queue_free()
	await frames()
	await spawn()
	check(game.page=="title","saved hero")
	await press("continue")
	w=game.wild
	check(w.active and w.pos().distance_to(prev)<.01,"resume")
	check(game.gear.materials==loot and w.depleted.size()>=3,"loot stored")
	for i in [4,7,10,11,14,16,19,20,27,28,29,30,31,32,33,34,35,21,22,23,24,25,26]:
		w.enter(w.center(i)+w.START)
		advance(161)
		check(w.known.has(i) and w.active,"discover "+str(i))
		if w.data.port(i):
			var lamp:Vector2=w.center(i)+Vector2(0,-7)
			check(not w.sail() and w.data.land(lamp) and w.valid(lamp),"beacon access "+str(i))
			check(w.clear(w.center(i),lamp,.4),"open route to beacon "+str(i))
		elif i>=w.data.PORT_END:
			check(w.region(w.pos())==i and not w.sail() and w.data.land(w.center(i)),"mainland settlement "+str(i))
		await snap("region"+str(i))
		await frames()
	game.town.data.silver=265
	await press("world_map")
	await press("chart_left")
	check(w.atlas._picked==25,"destination on the next island")
	await press("chart_travel")
	await press("chart_yes")
	check(w.region(w.pos())==25 and game.town.data.silver<265 and not w.sail(),"ferry arrives in the port")
	w.enter(Vector2(-420,16))
	advance(52)
	check(w.sail(),"boat at sea")
	print("sail mode ",w.sail())
	await snap("sea")
	w.enter(w.center(4)+w.START)
	game.town.data.silver=265
	w.travel(0)
	check(w.active and w.pos().distance_to(w.START)<1 and game.town.data.silver<265,"carriage")
	game.command("site:v0_4")
	advance(250)
	check(not w.active and not game.in_city and game.keeper!=null,"old quest")
	game.queue_free()
	await frames(4)
	print("ROAM ",checks," checks, ",fails," failures")
	quit(1 if fails else 0)
