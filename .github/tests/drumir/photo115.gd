extends "breach114.gd"

const Photo=preload("res://saga/photo115.gd")

func trace115(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("dungeon")
	fight_inside()
	var fit=g.saga.fittings
	if side:await approach77("chest")
	else:
		await inside_walk(fit.PASS)
		await press("saga_fit_left")
		await press("saga_fit_wedge")
	await inside_walk(fit.PLACE)
	await press("saga_fit_edge")
	await portable67()
	fit=g.saga.fittings
	await inside_walk(fit.PLACE)
	var choices:=["saga_fit_inner","saga_fit_outer"]
	await press(choices[1-side])
	await press("saga_fit_press")
	if not ok(not g.saga.ready(),"reject the opposite edge"):return
	await press(choices[side])
	await press("saga_fit_press")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Photo.TRACE)==[27,"dungeon",side],"stored hinge impression"):return
	await press("saga_watch" if side==0 else "saga_care")
	await press("saga_close")
	await inside_walk("exit")

func photo115(side:int):
	await venue("cellar")
	await inspect_vessel()
	var option:="saga_sign_glass" if side==0 else "saga_sign_chalk"
	await press(option)
	if not ok(not g.saga.ready(),"don't file the unexamined photograph"):return
	var checks:=["saga_sign_chain","saga_sign_base"]
	await press(checks[side])
	await portable67()
	await inspect_vessel()
	await press(checks[1-side])
	await press(option)
	if not ok(g.saga.ready() and g.saga.encounter()[0]=="read" and g.saga.witness.history.get(Photo.CELLAR)==[27,"cellar",side],"story replaces the rune sequence"):return
	await press("saga_close")
	await venue("exit")
	await trace115(side)
	await menu_action("guide_saga")
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(g.saga.current()==116 and g.saga.echo(116)==Photo.AFTER[side]+" "+Photo.TRACE_AFTER[side],"different instructions for the seal"):return
	await venue("cellar")
	await revisit("witness34")
	if not ok(g.notice==Photo.AFTER[side],"cellar keeps the chalk or glass mark"):return
	await venue("exit")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://photo115_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Photo.ID:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Photo.ID
		g.saga.witness.history[Breach.RECORD]=[0,"dungeon",side]
		g.saga.witness.history[Breach.ASH]=[0,"city",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(Photo.REGION)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await road(w.center(Photo.REGION)+Vector2(6,11),"Grey Bastion road")
		await road(w.center(Photo.REGION)+l.DOOR,"Grey Bastion gate","door27")
		await photo115(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("PHOTO115 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
