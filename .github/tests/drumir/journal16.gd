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

func walk_to_dialogue(who:String):
	for step in 660:
		if g.page!="":break
		g.step(1./30.)
	await frames()
	check(g.in_city and g.page=="talk" and g.town.speaker==who,"reached "+who)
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

func assert_zones():
	var areas:=[]
	for key in g.hud.zones:
		var box:Rect2=g.hud.zones[key]
		check(Rect2(Vector2.ZERO,g.hud.size).encloses(box),"outside "+key)
		for prev in areas:check(not prev[1].intersects(box),prev[0]+" overlaps "+key)
		areas.append([key,box])

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://journal16_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.draft.preset()
	g.command("enter")
	g.sound.set_enabled(false)
	w=g.wild
	l=g.locals
	var t=g.tracker
	var P=t.Pin
	await frames()
	await snap("city")
	check(t.active()==P.GUARD,"cold start")
	await tap("track16_fold")
	check(t.collapsed() and not g.hud.zones.has("track16_open"),"collapsed")
	await tap("track16_fold")
	await tap("track16_open")
	check(g.page=="tracker" and paused and t.tab==1,"city journal")
	await tap("track16_row1")
	await tap("track16_pin")
	check(t.pin==P.SEAL and t.city_key(t.pin)=="merchant","manual override")
	await tap("track16_open")
	await tap("track16_go")
	check(g.page in ["","talk"] and g.town.target=="merchant","city route")
	await tap("track16_open")
	for i in t.LISTS.size():
		await tap("track16_tab%d"%i)
		for j in t.LISTS[i].size():
			await tap("track16_row%d"%j)
			assert_zones()
			check(t.choice==t.LISTS[i][j],"selected %d / %d"%[i,j])
		if i in [4,5]:await snap("tab"+str(i))
	await tap("track16_tab0")
	await tap("track16_pin")
	check(g.saga.active and t.active()==P.SAGA,"pin begins new book")
	await tap("track16_open")
	await snap("journal")
	var city_position:Vector3=g.hero.position
	check(not g.hud.zones.has("track16_map"),"world map cannot extract from town")
	await tap("track16_go")
	check(g.in_city and city_position==g.hero.position and t.quarter(),"no relocation to first objective")
	await tap("world_open")
	await tap("track16_open")
	await tap("track16_map")
	check(g.page=="atlas" and w.active and w.atlas._point==t.point(),"new book on map")
	await tap("chart_back")
	await frames()
	await snap("world")
	await tap("world_map")
	w.atlas._city(4)
	await tap("chart_mark")
	check(t.active()==P.SAGA and w.waypoint==w.center(4),"manual marker separate")
	await tap("world_map")
	await tap("chart_quest")
	check(w.atlas._point==t.point() and w.atlas._point!=w.waypoint,"chart follows book")
	await tap("chart_back")
	await tap("track16_open")
	await tap("track16_tab2")
	await tap("track16_row1")
	await tap("track16_pin")
	check(t.pin==P.SEA and w.tales.voyage.selected and t.point()==w.tales.target(),"sea selection")
	await tap("track16_open")
	await tap("track16_go")
	check(w.travel_target==t.point(),"sea route")
	await tap("track16_open")
	await tap("track16_row0")
	await tap("track16_pin")
	check(t.pin==P.LAND and not w.tales.voyage.selected and t.point()==w.tales.target(),"land selection")
	await tap("track16_open")
	await tap("track16_tab4")
	await tap("track16_row1")
	await tap("track16_go")
	check(t.pin==P.BEAST1 and w.travel_target==g.dangers.spot(1,0),"boss destination")
	check(w.waypoint==w.center(4),"manual pin persists")
	w.stop_walk()
	await tap("track16_fold")
	g.save_game()
	var cfg:=ConfigFile.new()
	check(cfg.load(g.save_path)==OK,"saved")
	var transfer=load("res://profiles/transfer.gd").new()
	var copy=transfer.decode(transfer.encode(cfg))
	check(copy!=null,"export and import")
	if copy!=null:
		t.fresh()
		t.read_save(copy)
		check(t.pin==P.BEAST1 and t.folded,"load tracking and folded state")
	t.read_save(ConfigFile.new())
	check(t.pin==P.AUTO and not t.folded,"legacy fallback")
	await tap("track16_open")
	await tap("track16_tab5")
	await tap("track16_next")
	await tap("track16_row1")
	await tap("track16_pin")
	check(t.pin==P.VAULT and t.area==1 and t.point()==w.center(1)+l.DEPTH+Vector2(0,4.3),"choose a distant dungeon")
	l.enter(0,"city")
	await frames()
	await snap("local")
	var local_position:Vector3=g.hero.position
	await tap("track16_open")
	await tap("track16_go")
	check(l.active and l.kind=="city" and local_position==g.hero.position and not l.trail.is_empty(),"distant dungeon requires a walk to the exit")
	await tap("track16_open")
	await tap("track16_tab0")
	await tap("track16_pin")
	check(g.saga.ready(),"cross-area saga objective")
	await tap("track16_open")
	await tap("track16_read")
	check(g.page=="saga" and g.saga.view=="chapter","ready chapter")
	g.command("saga_close")
	g.town.go_home()
	city_position=g.hero.position
	await tap("trail_map")
	await tap("trail_begin")
	check(g.in_city and not g.trail.active and city_position==g.hero.position,"no remote campaign")
	await walk_to_dialogue("guard")
	await tap("trail_offer")
	await tap("trail_begin")
	check(g.in_city and g.trail.road.agreed and t.active()==P.TRAIL,"accepted in person")
	await tap("track16_open")
	await tap("track16_go")
	await walk_to_dialogue("gate")
	await tap("buy_leave")
	check(w.active and not g.trail.active,"entered field")
	await tap("track16_open")
	await tap("track16_go")
	check(w.travel_target==g.trail.road.point() and not g.trail.active,"route to actual entrance")
	for step in 480:
		if g.page!="":break
		g.step(1./30.)
	await frames()
	check(g.page=="trail_map" and g.trail.road.near() and not g.trail.active,"confirmation at entrance")
	await tap("trail_begin")
	await snap("campaign")
	check(g.trail.active and g.hud.zones.has("track16_fold"),"campaign pinned")
	print("JOURNAL16 ",count," checks, errors ",errors)
	quit(int(not errors.is_empty()))
