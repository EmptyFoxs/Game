extends "stairs112.gd"

const Family=preload("res://saga/table113.gd")

func home113(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("house")
	await inspect_vessel()
	await press("saga_sign_keep")
	if not ok(not g.saga.ready(),"conversation starts after both documents"):return
	var evidence:=["saga_sign_book","saga_sign_note"]
	await press(evidence[side])
	await portable67()
	await inspect_vessel()
	await press(evidence[1-side])
	await press("saga_sign_alone" if side==0 else "saga_sign_keep")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Family.ROOM)==[0,"house",side],"family request is stored"):return
	await press("saga_watch" if side==0 else "saga_care")
	await press("saga_close")
	await venue("exit")

func visit113(side:int):
	await road(w.center(0)+Vector2(6,11),"Yasny road")
	await road(w.center(0)+l.DOOR,"Yasny gate","door0")
	if side:
		await home113(side)
		await venue(g.saga.accounts.witness(Family.ID))
		await press("life_back")
	await venue("companion")
	if not ok(g.saga.accounts.line(g.saga).begins_with(Stairs.HALL_AFTER[side]),"Anastasia mentions the council"):return
	await press("talk34_read" if side else "talk34_private")
	if not ok(g.saga.ready(),"met the mother on the square"):return
	await press("saga_pick0")
	if not ok(not g.saga.receipt,"correct a mistaken name"):return
	await press("saga_close")
	if not side:await home113(side)
	await menu_action("guide_saga")
	await press("saga_pick1")
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(g.saga.current()==114 and g.saga.echo(114)==Family.AFTER[side],"memory passed to portal breach"):return
	await venue("house")
	await revisit("witness34")
	ok(g.notice==Family.AFTER[side],"the family table still differs after reload")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://table113_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Family.ID:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Family.ID
		g.saga.witness.history[Stairs.TEMPLE]=[18,"temple",side]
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
		await visit113(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("TABLE113 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
