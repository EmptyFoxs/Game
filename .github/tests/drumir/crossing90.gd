extends "fragment92.gd"

# Seed only the bell at the start of 089. Carry the actual brace out of
# the canyon. Cross both ways with the stick and reload on open water.
func portable67():
	await transfer_arha()

func reload_world84():
	await transfer_arha()

func arha_snapshot()->Array:
	var s=g.saga
	return super.arha_snapshot()+[s.fittings.work.duplicate(true),s.fittings.archive.duplicate(true),s.main_count,s.deeds.duplicate(true)]

func leg90(destination:Vector2):
	var start:Vector2=w.pos()
	var hops:=ceili(start.distance_to(destination)/138.)
	for i in range(1,hops+1):
		await road(start.lerp(destination,float(i)/hops),"Ore trail "+str(i))
		if not failed.is_empty():return
		if not ok(w.active and w.travel_target==null and not w.sail(),"dry land between stops"):return

func channel90(side:int,back:bool):
	var id:=91 if back else 90
	var shore:=-188. if side==int(back) else -104.
	var start:=-556. if back else -380.
	var end:=-380. if back else -556.
	await leg90(Vector2(start,shore))
	if not failed.is_empty():return
	var wet:=sea
	await road(Vector2(-466,shore),"Master's channel")
	if not failed.is_empty():return
	if not ok(w.sail() and g.saga.current()==id and not g.saga.ready(),"embarked without changing the task"):return
	await transfer_arha()
	if not failed.is_empty():return
	if not ok(w.sail() and g.saga.paid==id and Stamp.using_rod(g.saga)==bool(side),"the brace made it onto the boat"):return
	await road(Vector2(end,shore),"Far shore")
	if not failed.is_empty():return
	ok(not w.sail() and sea-wet>110 and g.saga.paid==id,"landed without skipping")

func journey90(side:int):
	await join89(side)
	if not failed.is_empty():return
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==10 and g.saga.paid==90,"walk out of the canyon"):return
	var pos:Vector2=w.pos()
	await menu_action("guide_saga")
	await press("saga_play")
	await press("saga_close")
	if not ok(g.saga.active and w.pos()==pos and not w.travel_target,"start the next book on the same road"):return
	await leg90(Vector2(490,298))
	await leg90(Vector2(190,44))
	await leg90(Vector2(-206,-72))
	if not failed.is_empty():return
	await channel90(side,false)
	if not failed.is_empty():return
	await leg90(w.center(12)+Vector2(9.,22.))
	if not failed.is_empty():return
	await run90(side)
	if not failed.is_empty():return
	await channel90(side,true)
	if not failed.is_empty():return
	await leg90(w.center(18)+Vector2(10.,23.))
	if not failed.is_empty():return
	if not ok(g.saga.witness.history.get(Stamp.HAMMER)==[12,"forge",side] and g.saga.paid==91,"hammer reaches First Temple"):return
	var method:=1-side
	await lesson91(side,method)
	if not failed.is_empty():return
	await venue("exit")
	if not ok(l.active and l.kind=="city" and l.region==18 and g.saga.paid==92,"walk back from temple"):return
	await in_city92(side,method)
	if not failed.is_empty():return
	ok(g.saga.current()==93 and g.saga.paid==93 and Fragment.wanted(g.saga)==method and Fragment.sound(g.saga)==side,"independent mould and hammer after the forge")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://crossing90_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 89:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=89
		g.saga.witness.history[Bell.KEY]=[3,"temple",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(10)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await journey90(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		for pair in [heart_reports,signs90,trays91,joints92]:
			ok(pair.size()==2 and pair[0]!=pair[1],"distinct return visits")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==16,"sixteen frames")
	print("CROSSING90 ",sea," boat frames ",local_steps," interior steps ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
