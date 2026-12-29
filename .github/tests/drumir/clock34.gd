extends "witness34.gd"

func to_bastion(side:int):
	save="user://hour34_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for code in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(code)
	for j in 20:g.saga.answers.append(side if g.saga.scene(j)[0]=="vow" else -1)
	g.saga.traces[19]=side
	g.saga.paid=20
	g.saga._prepare()
	await press("world_open")
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await road(Vector2(-24,24),"edge")
	await road(Vector2(-24,-130),"road27")
	await road(Vector2(-22,-253),"carts")
	await road(w.center(27)+l.DOOR,"bastion","door27")
	if not ok(l.active and l.kind=="city" and l.region==27,"walk through gates"):return
	await menu_action("guide_saga")
	await press("saga_play")
	if side==0:await press("saga_trace")
	await press("saga_close")

func courtyard(side:int):
	if not failed.is_empty():return
	await venue("landmark")
	if not ok(not g.saga.ready() and g.saga.plaza.here(g.saga),"no automatic credit"):return
	await take("memory-clock-sun"+str(side))
	await press("guide_saga")
	await press("saga_plaza_hand")
	await press("saga_plaza_mark")
	if not ok(not g.saga.ready() and g.saga.plaza.problem!="","watch for forgery"):return
	await reload_local()
	await venue("landmark")
	await press("guide_saga")
	if not ok(g.saga.plaza.stages.get(20)==11,"saved hand"):return
	await take("memory-clock-turn"+str(side))
	for k in ["sun","sun","sun","hand","hand","mark"]:await press("saga_plaza_"+k)
	if not ok(g.saga.ready() and g.saga.tracing,"witness"):return
	await press("saga_care" if side==0 else "saga_watch")

func cell20(side:int):
	await venue("cellar")
	await venue(ITEM)
	await press("saga_sign_left")
	await reload_local()
	await venue(ITEM)
	if not ok(g.saga.witness.phase(g.saga)==11,"notch"):return
	await take("memory-clock-cell"+str(side))
	for j in 5:await press("saga_sign_right")
	await press("saga_sign_chalk")
	ok(g.saga.ready(),"tenth mark")

func run_clock(side:int):
	await to_bastion(side)
	if not failed.is_empty():return
	if side==0:await courtyard(side)
	else:
		await cell20(side)
		await press("saga_trace")
	if not failed.is_empty():return
	await press("saga_close")
	if side==1:
		await venue("exit")
		await courtyard(side)
	else:await cell20(side)
	if not ok(g.saga.ready() and g.saga.decision==side,"both found"):return
	for j in 15:
		var s=g.saga
		if s.encounter()[0]=="deed":break
		await press("saga_pick"+str(s.trials.hint(s.encounter(),s.state)))
	if not ok(g.saga.encounter()[0]=="deed","child's signature"):return
	await take("memory-clock-letter"+str(side))
	await press("saga_pick"+str(side))
	await press("saga_next")
	await reload_local()
	if l.kind=="cellar":await venue("exit")
	var cash:int=g.town.data.silver
	await venue("landmark")
	if not ok(g.saga.current()==21 and g.saga.traces.get(20)==side and g.saga.deeds.get(20)==side and l.sites.landmark.stamp34==Vector3i(20,0,side),"lasting result"):return
	await take("memory-clock-yard"+str(side))
	await press("guide_back")
	await venue("cellar")
	await revisit(ITEM)
	if not ok(g.town.data.silver==cash and g.saga.paid==21 and l.sites[ITEM].result==side,"no duplicate"):return
	await take("memory-clock-release"+str(side))

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("FROMGATE34_SHOTS")
	for side in 2:
		await run_clock(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==12,"twelve pictures")
	print("CLOCK34 ",count," checks ",length_m," m ",taps," taps ",indoor_loads," restarts ",snapshots," frames, failures ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
