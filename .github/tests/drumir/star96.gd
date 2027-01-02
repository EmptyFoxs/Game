extends "courier98.gd"

func portable67():
	await transfer_arha()

func reload_world84():
	await transfer_arha()

func arha_snapshot()->Array:
	var s=g.saga
	return super.arha_snapshot()+[s.fittings.work.duplicate(true),s.fittings.archive.duplicate(true),s.main_count,s.deeds.duplicate(true)]

func move96(to:Vector2,id:int):
	var start:Vector2=w.pos()
	var hops:=ceili(start.distance_to(to)/110.)
	for j in range(1,hops+1):
		await road(start.lerp(to,float(j)/hops),"March "+str(id)+" / "+str(j))
		if not failed.is_empty():return
		if not ok(w.active and not w.travel_target and g.saga.paid==id and not g.saga.ready(),"no automatic travel or reward"):return
		if j==ceili(hops*.5):await transfer_arha()

func trail96(side:int):
	await play95(side)
	if not failed.is_empty():return
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==17 and Wedge.branch(g.saga)==side and g.saga.fittings.archive.has(Orcus.LATCH),"bring real duty record out of the cellar"):return
	await move96(Vector2(112,-186),96)
	if not failed.is_empty():return
	await move96(w.center(15)+Vector2(10,23),96)
	if not failed.is_empty():return
	await play96(1-side)
	if not failed.is_empty():return
	ok(g.saga.paid==97 and Wedge.record(g.saga)==1-side and l.active and l.kind=="city" and l.region==15,"keep the opposite defence")

	if not failed.is_empty():return
	await in_city97(1-side,side)
	if not failed.is_empty():return
	await venue("exit")
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==15 and g.saga.paid==98 and g.saga.witness.history[Walls.KEY][2]==side,"walk out with the opposite pact"):return
	await move96(Vector2(112,-186),98)
	if not failed.is_empty():return
	await move96(w.center(17)+Vector2(10,23),98)
	if not failed.is_empty():return
	await play98(side)

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://star96_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 95:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=95
		g.saga.witness.history[Charter.KEY]=[16,"castle",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(17)+Vector2(9,20))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await trail96(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(patrols95.size()==2 and patrols95[0].distance_to(patrols95[1])>30.,"different places for the fights")
		ok(echoes95.size()==2 and echoes95[0]!=echoes95[1],"two reports for Orcus")
		ok(returns96.size()==2 and returns96[0]!=returns96[1],"two different defences")
		for pair in [contracts97,parcels98]:ok(pair.size()==2 and pair[0]!=pair[1],"independent contracts and dispatches")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==(20 if OS.get_environment("COURIER98_TALK")=="1" else 18),"route frames")
	print("STAR96 ",local_steps," interior steps ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
