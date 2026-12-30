extends "tally110.gd"

const Stairs=preload("res://saga/stairs112.gd")

func council112(temple:bool,side:int):
	var room:="temple" if temple else "castle"
	if temple:
		await menu_action("guide_saga")
		await press("saga_trace")
		await press("saga_close")
	await venue(room)
	await inspect_vessel()
	var option:="place" if not temple else ("healer" if side==0 else "signal")
	await press("saga_sign_"+option)
	if not ok(not g.saga.ready(),"the council requires inspection"):return
	var inspect:=["saga_sign_cross","saga_sign_list"]
	await press(inspect[side])
	await portable67()
	await inspect_vessel()
	await press(inspect[1-side])
	await press("saga_sign_"+option)
	if not ok(g.saga.ready(),"the matching venue is complete"):return
	if temple:await press("saga_watch" if side==0 else "saga_care")
	await press("saga_close")
	await venue("exit")

func headquarters112(side:int):
	await road(w.center(Stairs.REGION)+Vector2(6,11),"First Temple road")
	await road(w.center(Stairs.REGION)+l.DOOR,"First Temple gate","door18")
	if side:await council112(true,side)
	await council112(false,side)
	if not side:await council112(true,side)
	await menu_action("guide_saga")
	await press("saga_pick"+str(side))
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(g.saga.current()==113 and g.saga.echo(113)==Stairs.HALL_AFTER[side]+" "+Stairs.PORCH_AFTER[side],"both histories travel to Yasny city"):return
	await venue("castle")
	await revisit("witness34")
	if not ok(g.notice==Stairs.HALL_AFTER[side],"steps remember the council choice"):return
	await venue("exit")
	await venue("temple")
	await revisit("witness34")
	ok(g.notice==Stairs.PORCH_AFTER[side],"temple remembers its own pass")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://stairs112_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Stairs.ID:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Stairs.ID
		g.saga.witness.history[Tally.MARKET]=[14,"market",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(Stairs.REGION)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await headquarters112(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("STAIRS112 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
