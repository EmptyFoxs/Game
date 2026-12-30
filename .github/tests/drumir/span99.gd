extends "well84.gd"

const Span=preload("res://saga/span99.gd")
var signs99:=[]

func sample99(i:int,after:=false):
	var key:String=Span.SITES[i]
	if not ok(w.objs.has(key),"actual ore station "+key):return
	await road(w.objs[key].pos,"Span at Fear Valley "+key,key)
	if after:
		ok(g.notice==Span.REPORT[i] and w.objs[key].title==Span.PROPS[i],"material visible after leaving")
	else:ok(bool(Span.mask(g.saga)&(1<<i)),"examined sample")

func bolt99(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await road(w.center(17)+l.DOOR,"Span at Fear Valley gate","door17")
	await venue("forge")
	await venue("witness34")
	await press("saga_sign_belt")
	if not ok(not g.saga.ready(),"use the gauge before installing a mount"):return
	await press("saga_sign_measure")
	await take("memory-lun-span-gauge-"+str(side))
	await portable67()
	await venue("witness34")
	var action:=["saga_sign_belt","saga_sign_line"]
	await press(action[1-side])
	if not ok(not g.saga.ready(),"wrong fit rejected"):return
	await press(action[side])
	if not ok(g.saga.ready() and g.saga.witness.history.get(Span.BOLT)==[17,"forge",side],"actual fit work counted"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	await venue("exit")
	await venue("exit")

func run99(side:int):
	if side:await bolt99(side)
	var before:Vector2=w.pos()
	g.emit_event("gather",17,"0")
	if not ok(not g.saga.ready() and before==w.pos(),"unrelated ore does not advance the quest"):return
	await sample99(side)
	await reload_world84()
	await sample99(1-side)
	if not ok(g.saga.ready() and Span.mask(g.saga)==3,"examined both outcrops"):return
	if not side:
		await press("saga_close")
		await bolt99(side)
		await menu_action("guide_saga")
	var out:Vector2=w.pos()
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	if not ok(g.saga.current()==100 and g.saga.traces.get(99)==side and w.pos()==out,"chapter continues from the real road"):return
	await reload_world84()
	await sample99(side,true)
	if not ok(g.saga.echo(100)==Span.REPORT[side],"new chapter remembers the decision"):return
	signs99.append(g.notice)
	await take("memory-lun-span-road-"+str(side))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://span99_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 99:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=99
		g.saga.traces[98]=side
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(17)+Vector2(9,22))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await run99(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(signs99.size()==2 and signs99[0]!=signs99[1],"two signs stay in the world")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four rendered frames")
	print("SPAN99 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
