extends "ring118.gd"

const Glass=preload("res://saga/glass119.gd")

func play119(side:int):
	await venue("dungeon")
	if not ok(l.level==0 and not g.saga.ready() and l.saga_site()==Glass.SITES[0],"a real stair, not automatic rescue"):return
	await use118(Glass.SITES[side+1])
	if not ok(not g.saga.ready(),"cannot leave without finding the captive"):return
	await use118(Glass.SITES[0])
	if not ok(l.saga_site()==Glass.SITES[side+1] and g.notice==Glass.HINTS[side],"contact from 118 changes the route and conversation"):return
	await portable67()
	await use118(Glass.SITES[side+1])
	if not ok(g.saga.ready() and Glass.report(g.saga)==side,"one rescue credited"):return
	await press("saga_pick0")
	await press("saga_pick"+str(side))
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(g.saga.current()==120 and g.saga.echo(120)==Glass.AFTER[side],"next volume remembers the rescue"):return
	await revisit(Glass.SITES[side+1])
	ok(l.sites[Glass.SITES[side+1]].answer==side and g.notice==Glass.AFTER[side],"different visible record in the first hall")
	await inside_walk("exit")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://glass119_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Glass.ID:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Glass.ID
		g.saga._prepare()
		g.saga.witness.history[Ring.RECORD]=[Ring.REGION,"dungeon",side]
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(Glass.REGION)+Vector2(7,13))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await road(w.center(Glass.REGION)+l.DOOR,"Citadel gate","door30")
		await play119(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("GLASS119 ",count," checks ",length_m," m ",reloads," restarts ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
