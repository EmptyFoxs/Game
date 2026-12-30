extends "fragment92.gd"

const Garden=preload("res://saga/garden93.gd")
var gardens93:=[]

func glance93(i:int,after:=false):
	var key:String=Garden.SITES[i]
	await menu_action("guide_walk:"+key)
	if not failed.is_empty():return
	for tick in 1500:
		if g.page!="" or (l.target=="" and l.trail.is_empty()):break
		frame_inside()
	ok(g.page=="" and l.near(key) and (g.notice==Garden.REPORT[i] if after else bool(Garden.seen(g.saga)&(1<<i))),"garden clue "+key)

func tend93(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await venue("temple")
	await venue("witness34")
	await press("saga_sign_soil")
	await portable67()
	if not ok(g.saga.witness.progress.get(Garden.POT)==1,"saved soil observation"):return
	await venue("witness34")
	var paths:=["saga_sign_water","saga_sign_drain"]
	await press(paths[1-side])
	if not ok(not g.saga.ready(),"wrong watering condition"):return
	await take("memory-lun-garden-clue-"+str(side))
	await press(paths[side])
	if not ok(g.saga.ready() and g.saga.witness.history.get(Garden.POT)==[32,"temple",side],"tended the actual pot"):return
	await press("saga_watch" if side==0 else "saga_care")
	await press("saga_close")
	await venue("exit")

func play93(side:int):
	await road(w.center(32)+Vector2(6,11),"Garden road")
	await road(w.center(32)+l.DOOR,"Garden gate","door32")
	if side:await tend93(side)
	await glance93(side)
	await venue("landmark")
	await press("guide_saga")
	await press("saga_plaza_garden")
	if not ok(not g.saga.ready(),"check both areas"):return
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await portable67()
	await glance93(1-side)
	await venue("landmark")
	await press("guide_saga")
	await press("saga_plaza_garden")
	if not ok(g.saga.ready(),"two decisions unlock at the actual gate"):return
	if not side:
		await press("saga_close")
		if g.page=="district":await press("guide_back")
		await tend93(side)
		await menu_action("guide_saga")
	await press("saga_pick"+str(side))
	await press("saga_next")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	if not ok(g.saga.current()==94 and g.saga.traces.get(93)==1-side,"independent outcomes stay saved"):return
	await portable67()
	await glance93(side,true)
	if not ok(g.saga.echo(94)==Garden.REPORT[side] and not l.sites.has(Garden.SITES[1-side]),"open route matches the visible outcome"):return
	gardens93.append(g.notice)
	await take("memory-lun-garden-result-"+str(side))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://garden93_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 93:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=93
		g.saga.witness.history[Fragment.KEY]=[18,"forge",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(32)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await play93(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(gardens93.size()==2 and gardens93[0]!=gardens93[1],"tree or fence stays in the world")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four rendered frames")
	print("GARDEN93 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
