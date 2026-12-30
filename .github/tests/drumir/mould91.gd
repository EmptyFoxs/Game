extends "stamp90.gd"

const Mould=preload("res://saga/mould91.gd")
var trays91:=[]

func temple91(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await venue("temple")
	await venue("witness34")
	await press("saga_sign_lift")
	if not ok(not g.saga.ready() and g.saga.witness.notice!="","no ready-made mould"):return
	await press("saga_sign_inspect")
	if not ok(g.saga.witness.notice==Mould.CUES[side],"different observed edge"):return
	await press("saga_sign_wet")
	await take("memory-lun-mould-work-"+str(side))
	await portable67()
	await venue("witness34")
	if not ok(g.saga.witness.progress.get(Mould.KEY)==3,"wetness and edge retained"):return
	var actions:=["saga_sign_along","saga_sign_across"]
	await press(actions[1-side])
	await press("saga_sign_lift")
	if not ok(not g.saga.ready(),"incorrect roll does not settle the edge"):return
	await press(actions[side])
	await press("saga_sign_lift")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Mould.KEY)==[18,"temple",side],"physical mould ready"):return
	await press("saga_care" if side else "saga_watch")
	await press("saga_close")
	await venue("exit")

func lesson91(side:int):
	await road(w.center(18)+Vector2(6,11),"First Temple road")
	await road(w.center(18)+l.DOOR,"First Temple gate","door18")
	if side:await temple91(side)
	if side:
		var source:String=g.saga.accounts.witness(91)
		await venue(source)
		await press("life_back")
	await venue("companion")
	await press("talk34_read" if side else "talk34_private")
	if not ok(g.saga.ready() and g.saga.accounts.told.get(91)==side,"heard Dimka at the temple city"):return
	if not side:
		await press("saga_close")
		if g.page=="district":await press("guide_back")
		await temple91(side)
		await menu_action("guide_saga")
	await press("saga_pick1")
	await press("saga_next")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	if not ok(g.saga.current()==92 and g.saga.traces.get(91)==1-side,"the stonemason's chapter retains the decision"):return
	await venue("temple")
	await portable67()
	await revisit("witness34")
	if not ok(g.notice==Mould.GUIDE[side] and l.sites.witness34.title==Mould.AFTER[side] and g.saga.echo(92)==Mould.GUIDE[side],"retained mould "+str([g.notice,l.sites.witness34.title,g.saga.echo(92),g.saga.witness.history.get(Mould.KEY)])):return
	trays91.append(g.notice)
	await take("memory-lun-mould-return-"+str(side))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://mould91_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 91:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=91
		g.saga.witness.history[Stamp.HAMMER]=[12,"forge",side]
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
		await lesson91(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(trays91.size()==2 and trays91[0]!=trays91[1],"distinct temple forms")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four rendered frames")
	print("MOULD91 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
