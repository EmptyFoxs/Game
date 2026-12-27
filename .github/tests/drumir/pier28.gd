extends "grotto28.gd"

const WAY=preload("shore28.gd").WAY
const LADS=Vector2(-232.22,9.2)
const LETTER=Vector2(-238,9.65)
const PIER=Vector2(-241.25,15.5)
const SOLVES=[[],["port","port","port","starboard","starboard","starboard","port"],
	["pin0","pin2"],["ahead","west","ahead","east","ahead"]]
var port

func approach(id:int):
	w.refresh()
	await process_frame
	await process_frame
	for key in port.KEYS:verify(not g.hud.zones.has("site:"+key),"unmarked "+key)
	verify(w.focus==port.KEYS[id-13],"focus "+str(id)+" "+str(w.pos())+" got "+w.focus)
	if not failures.is_empty():return
	await press("world_use")
	verify(a.scene==id and g.page=="wander28" and not g.hero.visible,"on-site cut "+str(id))

func act(op:String):
	await press("wander28_pier_"+op)

func repair_at_site(route_id:int):
	await approach(13)
	if not failures.is_empty():return
	g.command("wander28_pier_gift")
	verify(not port.paid,"wrong location")
	if route_id==3:
		g.command("wander28_pier_iron")
		g.command("wander28_pier_cloth")
		verify(port.work==0,"no tools from the workshop yet")
		await act("rope")
		await act("west")
		verify(port.step==0 and port.lane==1,"rock returns raft")
		await act("undo")
	await act(["","cloth","iron","rope"][route_id])
	verify(port.work==route_id,"tools")
	await act(SOLVES[route_id][0])
	await press("wander28_back")
	var before:Vector2=w.pos()
	await transfer_back()
	port=a.pier
	verify(w.pos().distance_to(before)<.09 and port.work==route_id,"return to partly finished repair")
	verify([false,port.left==2,port.pins==3,port.step==1][route_id],"partial puzzle in DR28")
	await approach(13)
	if not failures.is_empty():return
	for op in SOLVES[route_id].slice(1):await act(op)
	verify(port.repair==route_id and not port.work,"repair by method "+str(route_id))
	verify(port.deck._repair==route_id and port.hamlet._catch.visible,"new landing and nets")
	g.command("wander28_pier_undo")
	verify(port.repair==route_id,"no undo after repair")
	await press("wander28_back")

func visit(route_id:int,quality:int):
	path="user://netyards28_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.draft.preset()
	g.command("enter")
	g.display16.adaptive=false
	g.quality=quality
	g.muted=true
	await press("world_open")
	tick(6)
	# Only the initial state is staged. Walk from the workshop or row in from
	# the open water. The rest, including time changes, uses the touch HUD.
	if route_id<3:
		w.enter(WAY[0])
		var v=a.village
		v.evidence=3
		v.ending=route_id
		v.day=g.watch.day()
		a.rebuild()
	else:w.enter(WAY[-1])
	await process_frame
	await process_frame
	g.update_camera(1.)
	port=a.pier
	w.use(port.KEYS[0])
	verify(g.page=="" and not port.repair,"no remote repair")
	var terrain_root=w.root
	if route_id<3:
		for p in WAY.slice(1,-1):
			steer(p)
			if not failures.is_empty():return
	else:
		verify(w.sail(),"boat start")
		steer(LETTER)
	verify(w.root==terrain_root and not w.sail() and not w.danger(),"manual approach from "+str(route_id))
	if not failures.is_empty():return
	verify(not w.valid(port.Boy.SPOT) and not w.valid(port.Hamlet.HUTS[0]),"physical village")
	for p in port.POS:verify(w.valid(p) and w.data.land(p),"site on dry ground "+str(p))
	steer(LADS)
	await approach(14)
	if not failures.is_empty():return
	await act("bird" if route_id==2 else "count")
	await act("next")
	verify(port.story!=0 and port.beat==1,"optional conversation")
	await press("wander28_back")
	steer(LETTER)
	if route_id==2:
		steer(PIER)
		await repair_at_site(route_id)
		if not failures.is_empty():return
		steer(LETTER)
	await approach(15)
	if not failures.is_empty():return
	await act("feather")
	verify(port.found,"sister letter")
	await press("wander28_back")
	if route_id!=2:
		steer(PIER)
		await repair_at_site(route_id)
		if not failures.is_empty():return
		steer(LETTER)
	steer(LADS)
	await approach(14)
	if not failures.is_empty():return
	var choice:=2 if route_id==2 else 1
	await act("pair" if choice==2 else "flag")
	g.command("wander28_pier_gift")
	verify(not port.paid and port.answer==choice,"no early gift")
	await press("wander28_back")
	steer(Vector2(-234.3,10.6))
	for i in 2:
		if port.dawn(a):break
		await wait_at_camp()
		if not failures.is_empty():return
	verify(port.dawn(a),"morning")
	steer(LADS)
	await approach(14)
	if not failures.is_empty():return
	verify(is_instance_valid(port.boy.nina) and port.boy.nina.visible,"sister arrives")
	var cash:int=g.town.data.silver
	var crystal:int=g.gear.stock(4)
	await act("gift")
	await press("wander28_back")
	g.save_game()
	await finish()
	await start()
	g.command("continue")
	g.muted=true
	port=a.pier
	await approach(14)
	if not failures.is_empty():return
	g.command("wander28_pier_gift")
	g.command("wander28_pier_pair" if choice==1 else "wander28_pier_flag")
	verify(port.answer==choice and port.paid and port.repair==route_id,"restart decision locked")
	verify(g.town.data.silver==cash+8 and g.gear.stock(4)==crystal+1,"one reward only")
	verify(port.deck._shirt.visible==(choice==1) and port.boy._paired==(choice==2),"world consequence")
	await press("wander28_back")
	g.quality=3-quality if quality in [0,3] else 0
	port.update(w,.01)
	verify(port.deck._shirt.visible==(choice==1) and port.boy._paired==(choice==2) and port.boy.nina.visible,"quality switch")
	steer(WAY[-2])
	steer(WAY[-1])
	verify(w.sail(),"leave by water")
	steer(WAY[-2])
	verify(not w.sail() and g.hero.visible,"return to dry land")
	print("PIER_ROUTE ",route_id," starting quality ",quality," ending ",port.answer," paid ",port.paid)
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func legacy():
	var cfg:=ConfigFile.new()
	var site_state=preload("res://wander28/pier.gd").new()
	for tag in [0,1,2]:
		site_state.read_save(cfg,tag)
		verify(not site_state.repair and not site_state.found and not site_state.paid,"older 0.28 starts unvisited")
	cfg.set_value("explore","pier28_repair",2)
	cfg.set_value("explore","pier28_found",1)
	cfg.set_value("explore","pier28_answer",2)
	cfg.set_value("explore","pier28_paid",true)
	cfg.set_value("explore","pier28_work",3)
	cfg.set_value("explore","pier28_lane",-4)
	cfg.set_value("explore","pier28_step",9)
	site_state.read_save(cfg,1)
	verify(site_state.work==3 and site_state.lane==1 and not site_state.step,"invalid raft progress")
	verify(not site_state.repair and not site_state.found and not site_state.answer and not site_state.paid,"mismatched tools and orphan choices")
	cfg.set_value("explore","pier28_repair",3)
	site_state.read_save(cfg,2)
	verify(site_state.repair==3 and not site_state.work,"return after discovering workshop later")

func run():
	legacy()
	for pair in [[3,0],[1,3],[2,0],[3,3],[1,0],[2,3]]:
		root.size=Vector2i(1280,720) if pair[1]==3 else Vector2i(800,360)
		await visit(pair[0],pair[1])
		if not failures.is_empty():break
	terrain.free()
	print("PIER28 ",checks," checks ",steps," steps, failures ",failures)
	quit(int(not failures.is_empty()))
