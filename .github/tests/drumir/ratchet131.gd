extends "echo130.gd"

const Lever=preload("res://saga/ratchet131.gd")

func run131(side:int):
	await venue("dungeon")
	fight_inside()
	var f=g.saga.fittings
	if side:await approach77("secret")
	else:
		await inside_walk(f.PASS)
		await press("saga_fit_left")
		await press("saga_fit_wedge")
	await inside_walk(f.PLACE)
	await press("saga_fit_listen131")
	await press("saga_fit_"+Lever.PATTERNS[1-side][0])
	if not ok(not g.saga.ready() and f.bundle(g.saga)[1]==1,"mistimed signal resets only the attempt"):return
	await press("saga_fit_"+Lever.PATTERNS[side][0])
	await portable67()
	await inside_walk(g.saga.fittings.PLACE)
	for j in [1,2]:await press("saga_fit_"+Lever.PATTERNS[side][j])
	if not ok(g.saga.ready() and g.saga.witness.history.get(Lever.KEY)==[13,"dungeon",side],"the workers reply to the correct rhythm"):return
	await press("saga_pick0")
	await press("saga_pick"+str(side))
	await press("saga_next")
	await press("saga_close")
	await portable67()
	await approach77(g.saga.fittings.MARK)
	ok(g.notice==Lever.REPLY[side] and g.saga.echo(132)==Lever.REPLY[side],"different evidence remains at the drive and in 132")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://ratchet131_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Lever.ID:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Lever.ID
		g.saga._prepare()
		g.saga.witness.history[Pulse.WATCH]=[Pulse.REGION,"dungeon",side]
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(Lever.REGION)+Vector2(6,13))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_trace")
		await press("saga_close")
		await road(w.center(Lever.REGION)+l.DOOR,"Arha gate","door13")
		if side:
			await venue(g.saga.accounts.witness(Lever.ID))
			await press("life_back")
		await venue("companion")
		if not ok(g.saga.accounts.line(g.saga).contains(Lever.MARKS[side]),"spoken and written timing from the previous chapter"):return
		await press("talk34_read" if side else "talk34_private")
		await press("saga_watch" if side else "saga_care")
		await press("saga_close")
		await run131(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("RATCHET131 ",count," checks ",length_m," m ",reloads," restores ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
