extends SceneTree
const Ledger=preload("res://wander28/survey.gd")
const Transfer=preload("res://profiles/transfer.gd")
var g
var w
var a
var checks:=0
var failures:=[]
var steps:=0
var path:=""
func _initialize():
	OS.set_environment("ECHO_QA","1")
	run.call_deferred()

func verify(ok:bool,what:String):
	checks+=1
	if not ok:
		failures.append(what)
		push_error(what)

func tick(n:int):
	for i in n:
		if g.page!="":break
		var p:Vector2=w.pos()
		g.step(1./60.)
		steps+=1
		verify(p.distance_to(w.pos())<.52,"walk without jumps")
	g.update_camera(1.)

func press(key:String):
	await process_frame
	await process_frame
	var h=g.hud
	if not h.zones.has(key):
		verify(false,"no button "+key+" "+g.page+" "+str(h.zones.keys()))
		return
	var z:Rect2=h.zones[key]
	verify(Rect2(Vector2.ZERO,h.size).encloses(z),"bounds "+key)
	if g.page in ["atlas","wander28"]:
		for other in h.zones:
			if key!=other:verify(not z.intersects(h.zones[other]),key+" overlaps "+other)
	for down in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.pressed=down
		e.position=z.get_center()
		e.index=1
		h._input(e)
	await process_frame

func start():
	g=load("res://world.tscn").instantiate()
	g.save_path=path
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	w=g.wild
	a=w.wander
	await process_frame

func finish():
	g.queue_free()
	await process_frame
	await process_frame

func walk(id:int):
	g.command("site:ferry28_"+str(id))
	tick(570)
	verify(g.page=="wander28" and a.scene==id and w.pos().distance_to(a.POINTS[id])<=w.DIST,"reach "+str(id)+" "+str(w.pos())+" "+str(g.hp))
	print("WEST28 ",id," ",w.pos()," ",g.page," ",g.watch.clock()," ",g.hp)

func route(choice:int):
	path="user://wander28_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.draft.preset()
	g.command("enter")
	await press("world_open")
	tick(5)
	var before=a.survey.tiles
	verify(before>0 and before<40,"fog")
	w.use("ferry28_2")
	verify(g.page=="","cannot use remote cache")
	await press("world_map")
	await press("wander28_open")
	await press("wander28_fire")
	verify(a.scene==4 and not a.note.is_empty(),"no camp in town")
	await press("wander28_mist")
	verify(not a.survey.enabled,"hide mist")
	await press("wander28_face")
	verify(a.scene==5 and g.camera.position.distance_to(g.hero.position)<3.5,"portrait")
	verify(w.back() and g.page=="atlas","portrait back")
	await press("wander28_open")
	await press("wander28_walk")
	tick(370)
	verify(w.pos().distance_to(Vector2(-12,6))<1.,"approach")
	await walk(0)
	if g.page!="wander28":return
	await press("wander28_back")
	await walk(1)
	verify(a.clues==3,"both clues")
	if g.page!="wander28":return
	await press("wander28_back")
	await press("world_map")
	await press("wander28_open")
	await press("wander28_fire")
	verify(a.scene==3 and is_instance_valid(a.fire),"camp")
	if a.scene!=3:return
	var clock:float=w.travel_time
	var wood:int=g.gear.stock(1)
	g.hp-=4
	await press("wander28_meal")
	verify(g.gear.stock(1)==wood-1 and g.hp==g.max_hp,"cook")
	g.hp-=6
	await press("wander28_meal")
	verify(g.gear.stock(1)==wood-1 and g.hp<g.max_hp,"meal once")
	await press("wander28_talk")
	if choice in [1,2]:
		verify(not a.lit(),"day lock")
		await press("wander28_wait")
		verify(g.watch.night() and w.travel_time==clock,"civil time only")
	await press("wander28_back")
	verify(a.fire==null and not paused,"put fire out")
	await walk(2)
	if g.page!="wander28":return
	var ink:int=a.survey.tiles
	var crystals:int=g.gear.stock(4)
	await press("wander28_inn" if choice==1 else "wander28_road")
	g.command("wander28_road")
	verify(a.result==choice and g.gear.stock(4)==crystals+1,"one reward")
	verify(a.survey.tiles>before and (a.survey.tiles>ink)==(choice==2),"reveal by walking and light")
	await press("wander28_back")
	g.save_game()
	var save:=ConfigFile.new()
	verify(save.load(path)==OK,"save")
	var tr=Transfer.new()
	var copy=tr.decode(tr.encode(save))
	verify(copy!=null,"transfer")
	if copy:
		verify(copy.get_value("explore","light28")==choice,"transfer result")
		copy.save(path)
	await finish()
	await start()
	g.command("continue")
	verify(w.active and a.result==choice and not a.survey.enabled,"reload")
	verify(w.objs["ferry28_"+str(2-choice)].node.get_child_count()==2,"lantern persists")
	g.command("site:ferry28_2")
	tick(50)
	g.command("wander28_inn")
	verify(a.result==choice and g.gear.stock(4)==crystals+1,"no second reward")
	if g.page=="wander28":w.back()
	if choice==1:
		await walk(1)
		verify(a.scene==1,"inn return")
		if g.page=="wander28":
			var health:float=g.hp
			await press("wander28_rest")
			verify(not a.note.is_empty() and g.hp==health and a.last_meal==g.watch.day(),"no second meal on same day")
			w.back()
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func run():
	var old:=Ledger.new()
	old.read_save(ConfigFile.new())
	verify(old.tiles==0 and old.enabled,"old profile")
	for i in [0,47,48,95]:
		old.reveal(Vector2(i*16,1000))
		verify(old.has_cell(i,62),"row boundary")
	for choice in [1,2]:
		root.size=Vector2i(1280,720) if choice==1 else Vector2i(2400,1080)
		await route(choice)
		if not failures.is_empty():break
	print("WANDER28 ",checks," checks, ",steps," ticks, failures ",failures)
	quit(int(not failures.is_empty()))
