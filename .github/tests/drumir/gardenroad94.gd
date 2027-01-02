extends "orcus95.gd"

func portable67():
	await transfer_arha()

func arha_snapshot()->Array:
	var s=g.saga
	return super.arha_snapshot()+[s.fittings.work.duplicate(true),s.fittings.archive.duplicate(true),s.main_count,s.deeds.duplicate(true)]

func path94(destination:Vector2,id:int):
	var start:Vector2=w.pos()
	var steps:=ceili(start.distance_to(destination)/115.)
	for part in range(1,steps+1):
		await road(start.lerp(destination,float(part)/steps),"Umka "+str(id)+" / "+str(part))
		if not failed.is_empty():return
		if not ok(w.active and w.travel_target==null and g.saga.paid==id and not g.saga.ready(),"travel without skipping "+str(id)):return
		if part==ceili(steps*.5):await transfer_arha()

func journey94(side:int):
	await play92(side)
	if not failed.is_empty():return
	await venue("exit")
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==18 and Garden.needs_drain(g.saga)==bool(side),"the actual support leaves First Temple"):return
	await path94(Vector2(66,55),93)
	await path94(w.center(32)+Vector2(10,23),93)
	if not failed.is_empty():return
	await play93(side)
	if not failed.is_empty():return
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==32 and Charter.side(g.saga)==side,"sign from the actual garden"):return
	await path94(w.center(16)+Vector2(10,23),94)
	if not failed.is_empty():return
	await play94(side)
	if not failed.is_empty():return
	ok(g.saga.paid==95 and g.saga.witness.history[Fragment.KEY]==[18,"forge",side] and g.saga.witness.history[Garden.POT]==[32,"temple",side],"three places after the final load")

func valley95(side:int):
	await venue("exit")
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==16 and Orcus.district(g.saga)==side,"the warrant sets the patrol"):return
	await path94(Vector2(215,-197),95)
	if not failed.is_empty():return
	await path94(w.center(17)+Vector2(9,20),95)
	if not failed.is_empty():return
	await play95(side)
	if not failed.is_empty():return
	ok(g.saga.paid==96 and g.saga.witness.history[Charter.KEY]==[16,"castle",side] and g.saga.fittings.archive.has(Orcus.LATCH),"Orcus remembers the actual warrant and the latch")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://gardenroad94_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 92:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=92
		g.saga.witness.history[Stamp.HAMMER]=[12,"forge",side]
		g.saga.witness.history[Mould.KEY]=[18,"temple",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(18)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await journey94(side)
		if failed.is_empty():await valley95(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(joints92.size()==2 and joints92[0]!=joints92[1] and gardens93.size()==2 and gardens93[0]!=gardens93[1] and passes94.size()==2 and passes94[0]!=passes94[1],"two different gardens and warrants from the two supports")
		ok(patrols95.size()==2 and patrols95[0].distance_to(patrols95[1])>30. and echoes95.size()==2 and echoes95[0]!=echoes95[1],"two patrols and reports")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==16,"sixteen rendered frames")
	print("GARDENROAD94 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
