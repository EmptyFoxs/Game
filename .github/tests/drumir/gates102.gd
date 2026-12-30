extends "scouts101.gd"

const Gates=preload("res://saga/gates102.gd")
var records102:=[]

func valve102(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("dungeon")
	fight_inside()
	var fit=g.saga.fittings
	if side==0:
		await approach77("secret")
	else:
		await inside_walk(fit.PASS)
		await press("saga_fit_left")
		await press("saga_fit_wedge")
	await inside_walk(fit.PLACE)
	await press("saga_fit_open")
	if not ok(not g.saga.ready(),"no valve movement before inspection"):return
	await press("saga_fit_inspect")
	var tubes:=["saga_fit_drain","saga_fit_wall"]
	await press(tubes[1-side])
	await press("saga_fit_open")
	if not ok(not g.saga.ready() and fit.notice!="","wrong waterway refused"):return
	await press(tubes[side])
	await press("saga_fit_open")
	if not ok(g.saga.ready() and fit.archive.has(Gates.VALVE),"turned the valve along the chosen surface route"):return
	await press("saga_care" if side==0 else "saga_watch")
	await press("saga_close")
	await inside_walk("exit")

func city102(side:int):
	await road(w.center(30)+Vector2(6,11),"Asmodeus road")
	await road(w.center(30)+l.DOOR,"Asmodeus gate","door30")
	if not ok(l.region==30 and l.kind=="city" and l.sites.has_all(Gates.SITES),"walked through actual gates to two clues"):return
	if not ok(l.sites[Gates.SITES[0]].pos.distance_to(l.sites[Gates.SITES[1]].pos)>3.,"ash and boot marks occupy separate sites"):return
	await revisit(Gates.SITES[side])
	await venue("landmark")
	await press("guide_saga")
	var routes:=["saga_plaza_drain","saga_plaza_footpath"]
	await press(routes[side])
	if not ok(not g.saga.ready() and Gates.found(g.saga)==1<<side,"one clue cannot resolve the source"):return
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await portable67()
	await revisit(Gates.SITES[1-side])
	await venue("landmark")
	await press("guide_saga")
	await take("memory-lun-gates-source-"+str(side))
	await press(routes[side])
	if not ok(g.saga.ready() and Gates.choice(g.saga)==side,"the route changes the investigation result"):return
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await valve102(side)
	await menu_action("guide_saga")
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await portable67()
	if not ok(g.saga.current()==103 and g.saga.echo(103)==Gates.FOLLOW[side] and g.saga.traces.get(102)==side,"route and valve choices survive separately"):return
	await revisit(Gates.SITES[side])
	if not ok(g.notice==Gates.REPORT[side] and not l.sites.has(Gates.SITES[1-side]),"the chosen marker remains on the street"):return
	records102.append(g.notice)
	await take("memory-lun-gates-return-"+str(side))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://gates102_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 102:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=102
		g.saga.witness.history[Arch.KEY]=[17,"dungeon",side]
		g.saga.fittings.archive[Scouts.CORE]=side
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
		await city102(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(records102.size()==2 and records102[0]!=records102[1],"different routes and street consequences")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four rendered frames")
	print("GATES102 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
