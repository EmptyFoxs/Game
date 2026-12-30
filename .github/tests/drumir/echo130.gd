extends "honey129.gd"

const Pulse=preload("res://saga/echo130.gd")

func work130(side:int):
	await venue("dungeon")
	if not ok(not g.saga.ready() and l.saga_site()==Pulse.SITES[side],"real descent and no automatic completion"):return
	await use130(Pulse.SITES[2])
	if not ok(not g.saga.ready(),"need both echoes"):return
	await use130(Pulse.SITES[side])
	await portable67()
	if not ok(Pulse.mask(g.saga)==1<<side,"first echo survives restart"):return
	await use130(Pulse.SITES[1-side])
	await use130(Pulse.SITES[2])
	if not ok(g.saga.ready() and g.saga.witness.history.get(Pulse.RECORD)==[13,"dungeon",side],"paired echoes identify the exit"):return
	await press("saga_trace")
	await press("saga_close")
	var f=g.saga.fittings
	if side:await approach77("chest")
	else:
		await inside_walk(f.PASS)
		await press("saga_fit_left")
		await press("saga_fit_wedge")
	await inside_walk(f.PLACE)
	var chosen:="saga_fit_log130" if side else "saga_fit_signal130"
	await press(chosen)
	if not ok(not g.saga.ready(),"the clock requires comparing both clues"):return
	await press("saga_fit_clock130" if side else "saga_fit_beat130")
	await portable67()
	await inside_walk(g.saga.fittings.PLACE)
	await press("saga_fit_beat130" if side else "saga_fit_clock130")
	await press(chosen)
	if not ok(g.saga.ready() and g.saga.witness.history.get(Pulse.WATCH)==[13,"dungeon",side],"the independent time shift remains"):return
	await press("saga_care" if side else "saga_watch")
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	await portable67()
	await revisit(Pulse.SITES[2])
	ok(g.saga.echo(131)==Pulse.AFTER[side]+" "+Pulse.WATCH_AFTER[side] and g.notice==Pulse.AFTER[side],"the stone retains the signal and later dialogue")
	await approach77(g.saga.fittings.MARK)
	ok(g.notice==Pulse.WATCH_AFTER[side],"the clock records its separate decision")

func use130(key:String):
	if not failed.is_empty():return
	for attempt in 10:
		fight_inside()
		if not failed.is_empty():return
		await menu_action("guide_walk:"+key)
		for j in 1200:
			if g.page!="" or l.danger() or (l.trail.is_empty() and l.target==""):break
			frame_inside()
		if not l.danger():break
	ok(l.near(key),"real approach to "+key)

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://echo130_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Pulse.ID:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Pulse.ID
		g.saga._prepare()
		g.saga.witness.history[Bear.LOG]=[13,"dungeon",side]
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(Pulse.REGION)+Vector2(6,13))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await road(w.center(Pulse.REGION)+l.DOOR,"Arha gate","door13")
		await work130(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("ECHO130 ",count," checks ",length_m," m ",reloads," restores ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
