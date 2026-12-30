extends "border103.gd"

const Pipes=preload("res://saga/pipes104.gd")
var results104:=[]

func work104(side:int):
	await road(w.center(30)+Vector2(6,11),"Citadel road")
	await road(w.center(30)+l.DOOR,"Citadel gate","door30")
	await venue("dungeon")
	fight_inside()
	if not ok(l.region==30 and l.level==0 and l.kind=="dungeon","entered the first level through the city"):return
	var fit=g.saga.fittings
	if side:
		await approach77("chest")
	else:
		await inside_walk(fit.PASS)
		await press("saga_fit_left")
		await press("saga_fit_wedge")
	await inside_walk(fit.PLACE)
	await press("saga_fit_seal")
	if not ok(not g.saga.ready(),"the insert needs an inspection"):return
	await press("saga_fit_listen")
	await take("memory-lun-pipes-work-"+str(side))
	await portable67()
	fit=g.saga.fittings
	await inside_walk(fit.PLACE)
	var controls:=["saga_fit_lower","saga_fit_upper"]
	await press(controls[1-side])
	await press("saga_fit_seal")
	if not ok(not g.saga.ready() and fit.notice!="","two voices remain after wrong channel"):return
	await press(controls[side])
	await press("saga_fit_seal")
	if not ok(g.saga.ready() and fit.archive.has(Pipes.CORE),"channels physically isolated"):return
	await press("saga_pick0")
	await press("saga_pick"+str(side))
	await press("saga_next")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	if not ok(g.saga.current()==105 and g.saga.deeds.get(104)==side,"separating the pipes retains the deed"):return
	await inside_walk("exit")
	await venue("dungeon")
	await portable67()
	fit=g.saga.fittings
	if not ok(l.sites.has(fit.MARK) and l.sites[fit.MARK].ticket==Pipes.CORE and g.saga.echo(105)==Pipes.FOLLOW[side],"pipe selection and next chapter survive revisit"):return
	await take("memory-lun-pipes-return-"+str(side))
	results104.append(g.saga.echo(105))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://pipes104_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 104:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=104
		g.saga.traces[103]=side
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(30)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await work104(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(results104.size()==2 and results104[0]!=results104[1],"two channels lead to different reports")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four rendered frames")
	print("PIPES104 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
