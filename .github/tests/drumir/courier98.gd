extends "walls97.gd"

const Courier=preload("res://saga/courier98.gd")
var parcels98:=[]

func checking98(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	if not ok(l.saga_site()==Courier.SITES[0],"the guide points to an actual sewing station"):return
	await revisit(Courier.SITES[side])
	await portable67()
	await revisit(Courier.SITES[side])
	if not ok(Courier.mask(g.saga)==(1<<side) and g.saga.trace_count==1,"one station earns one observation after reload"):return
	await revisit(Courier.SITES[1-side])
	if not ok(not g.saga.ready() and Courier.mask(g.saga)==3 and g.saga.trace_count==1,"materials alone do not fix the strap"):return
	await revisit(Courier.PERCH)
	if not ok(Courier.state(g.saga)==3,"no work without cloth"):return
	await revisit(Courier.SITES[1-side])
	await revisit(Courier.SITES[side])
	if not ok(l.saga_site()==Courier.PERCH and Courier.state(g.saga)==[Courier.LINEN,Courier.POCKET][side],"exchange materials before fitting"):return
	await portable67()
	await revisit(Courier.PERCH)
	if not ok(not g.saga.ready() and Courier.state(g.saga)==[Courier.SETTLE,Courier.FLIGHT][side],"actual start on the perch"):return
	await take("memory-lun-courier-perch-"+str(side))
	if side:
		await portable67()
		if not ok(l.sites[Courier.PERCH].state==5 and l.saga_site()==Courier.SITES[1],"follow the test flight after reload"):return
		await revisit(Courier.SITES[0])
		if not ok(not g.saga.ready(),"cannot sew at the linen rack"):return
		await revisit(Courier.SITES[1])
	else:
		for tick in 80:
			frame_inside()
			if g.saga.ready():break
	if not ok(g.saga.ready() and Courier.result(g.saga)==side,"courier prepared on site"):return
	await portable67()
	await menu_action("guide_saga")
	if not ok(not g.hud.zones.has("saga_care" if side else "saga_watch"),"journal cannot reverse a finished job"):return
	await press("saga_care" if side==0 else "saga_watch")
	await press("saga_close")
	await revisit(Courier.SITES[side])
	ok(g.notice==Courier.REPORT[side],"visible dispatch preparation")

func play98(side:int):
	await road(w.center(17)+Vector2(6,11),"Familiar road")
	await road(w.center(17)+l.DOOR,"Familiar gate","door17")
	if side==1:await checking98(side)
	if side==1:
		await venue(g.saga.accounts.witness(98))
		await press("life_back")
	await venue("companion")
	var contract:String="поручительством" if side==0 else "записал время"
	if not ok(g.saga.accounts.line(g.saga).contains(contract),"Orcus remembers the previous access pact"):return
	if OS.get_environment("COURIER98_TALK")=="1":await take("memory-lun-courier-talk-"+str(side))
	await press("talk34_private" if side==0 else "talk34_read")
	if not ok(g.saga.ready() and g.saga.accounts.told.get(98)==side,"stood by a private or witnessed dispatch"):return
	if side==0:
		await press("saga_close")
		await checking98(side)
		await menu_action("guide_saga")
	await press("saga_pick"+str(side))
	await press("saga_next")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await portable67()
	await revisit(Courier.SITES[side])
	if not ok(g.saga.current()==99 and g.saga.answers[98]==side and not l.sites.has(Courier.SITES[1-side]),"distinct route and physical return state"):return
	if not ok(g.notice==Courier.REPORT[side] and g.saga.echo(99)==g.notice,"dispatch preparation carried into the next task"):return
	await take("memory-lun-courier-result-"+str(side))
	parcels98.append(g.notice)

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://courier98_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 98:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=98
		g.saga.witness.history[Walls.KEY]=[15,"castle",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(17)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await play98(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(parcels98.size()==2 and parcels98[0]!=parcels98[1],"the town remembers both decisions")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==(6 if OS.get_environment("COURIER98_TALK")=="1" else 4),"perches and dispatches")
	print("COURIER98 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
