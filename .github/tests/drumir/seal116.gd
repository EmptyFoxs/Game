extends "photo115.gd"

const Seal=preload("res://saga/seal116.gd")

func cast116(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("temple")
	await inspect_vessel()
	var choice:="saga_sign_letter" if side==0 else "saga_sign_pass"
	await press(choice)
	if not ok(not g.saga.ready(),"no impression before preparing the wax"):return
	await press("saga_sign_cloth")
	await portable67()
	await inspect_vessel()
	await press("saga_sign_witness")
	await press(choice)
	if not ok(g.saga.ready() and g.saga.witness.history.get(Seal.PRESS)==[Seal.REGION,"temple",side],"letter and pass have independent results"):return
	await press("saga_watch" if side==0 else "saga_care")
	await press("saga_close")
	await venue("exit")

func enter116(side:int):
	await venue("dungeon")
	fight_inside()
	var fit=g.saga.fittings
	if side:await approach77("chest")
	else:
		await inside_walk(fit.PASS)
		await press("saga_fit_left")
		await press("saga_fit_wedge")
	await inside_walk(fit.PLACE)
	await press("saga_fit_seam")
	await portable67()
	fit=g.saga.fittings
	await inside_walk(fit.PLACE)
	var choices:=["saga_fit_near","saga_fit_far"]
	await press(choices[1-side])
	await press("saga_fit_lift")
	if not ok(not g.saga.ready() and not g.saga.witness.history.has(Seal.SEAL),"wrong latch keeps the casket shut"):return
	await press(choices[side])
	await press("saga_fit_lift")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Seal.SEAL)==[Seal.REGION,"dungeon",side],"hinge evidence changes the casket interaction"):return
	await press("saga_close")
	await inside_walk("exit")

func run116(side:int):
	await road(w.center(Seal.REGION)+Vector2(6,11),"Temple road")
	await road(w.center(Seal.REGION)+l.DOOR,"Temple gate","door18")
	if side:await cast116(side)
	await enter116(side)
	if not side:await cast116(side)
	await menu_action("guide_saga")
	await press("saga_pick"+str(side))
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(g.saga.current()==117 and g.saga.echo(117)==Seal.ROUTE[side]+" "+Seal.LETTER[side],"117 remembers both decisions"):return
	await venue("temple")
	await revisit("witness34")
	if not ok(g.notice==Seal.LETTER[side],"visible sealed letter or pass"):return
	await venue("exit")
	await venue("dungeon")
	fight_inside()
	await revisit(g.saga.fittings.MARK)
	ok(g.notice==Seal.ROUTE[side],"casket keeps the different cloth impression")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://seal116_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Seal.ID:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Seal.ID
		g.saga.witness.history[Photo.TRACE]=[Photo.REGION,"dungeon",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(Seal.REGION)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await run116(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("SEAL116 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
