extends "table113.gd"

const Breach=preload("res://saga/breach114.gd")

func ashes114(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("landmark")
	await press("guide_saga")
	var choice:="saga_plaza_cord" if side==0 else "saga_plaza_angle"
	await press(choice)
	if not ok(not g.saga.ready(),"a single location does not prove the direction"):return
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await revisit(Breach.MARKS[side])
	await portable67()
	await revisit(Breach.MARKS[1-side])
	await venue("landmark")
	await press("guide_saga")
	await press(choice)
	if not ok(g.saga.ready() and g.saga.witness.history.get(Breach.ASH)==[0,"city",side],"one resolution survives at the square"):return
	await press("saga_watch" if side==0 else "saga_care")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await revisit(Breach.MARKS[side])
	ok(g.notice==Breach.TRACE_AFTER[side],"the cord or arrow is readable")

func below114(side:int):
	await venue("dungeon")
	fight_inside()
	var fit=g.saga.fittings
	if side:await approach77("secret")
	else:
		await inside_walk(fit.PASS)
		await press("saga_fit_left")
		await press("saga_fit_wedge")
	await inside_walk(fit.PLACE)
	await press("saga_fit_sketch")
	if not ok(not g.saga.ready(),"a shut grille alone is not evidence"):return
	await press("saga_fit_joint")
	await portable67()
	fit=g.saga.fittings
	await inside_walk(fit.PLACE)
	var fittings:=["saga_fit_slot","saga_fit_ring"]
	await press(fittings[1-side])
	await press("saga_fit_sketch")
	if not ok(not g.saga.ready() and not g.saga.witness.history.has(Breach.RECORD),"the other trace cannot be filed"):return
	await press(fittings[side])
	await press("saga_fit_sketch")
	if not ok(g.saga.ready() and g.saga.encounter()[0]=="read" and g.saga.witness.history.get(Breach.RECORD)==[0,"dungeon",side],"real sketch replaces the light sequence"):return
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(g.saga.current()==115 and g.saga.echo(115)==Breach.AFTER[side]+" "+Breach.TRACE_AFTER[side],"the sketch moves to the next interrogation"):return
	await revisit(g.saga.fittings.MARK)
	if not ok(g.notice==Breach.AFTER[side],"persistent mark is readable"):return
	await inside_walk("exit")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://breach114_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Breach.ID:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Breach.ID
		g.saga.witness.history[Family.ROOM]=[0,"house",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(0)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await road(w.center(0)+Vector2(6,11),"Breach road")
		await road(w.center(0)+l.DOOR,"Breach gate","door0")
		await ashes114(side)
		await below114(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("BREACH114 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
