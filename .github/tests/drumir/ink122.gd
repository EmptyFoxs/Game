extends "seal116.gd"

const Ink=preload("res://saga/ink122.gd")

func inspect122(side:int):
	await venue("dungeon")
	fight_inside()
	var f=g.saga.fittings
	if side:await approach77("chest")
	else:
		await inside_walk(f.PASS)
		await press("saga_fit_left")
		await press("saga_fit_wedge")
	await inside_walk(f.PLACE)
	await press("saga_fit_stroke" if side==0 else "saga_fit_wax")
	await portable67()
	f=g.saga.fittings
	await inside_walk(f.PLACE)
	await press("saga_fit_wax" if side==0 else "saga_fit_stroke")
	await press("saga_fit_blue" if side==0 else "saga_fit_scarlet")
	if not ok(not g.saga.ready(),"wrong document remains on the shelf"):return
	await press("saga_fit_gray")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Ink.RECORD)==[18,"dungeon",side],"correct ink and wax"):return
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(g.saga.current()==123 and g.saga.echo(123)==Ink.REPORT[side],"the next chapter remembers the document"):return
	await revisit(f.MARK)
	if not ok(g.notice==Ink.REPORT[side],"empty spot for removed packet remains"):return
	await inside_walk("exit")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://ink122_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Ink.ID:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Ink.ID
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(18)+Vector2(6,13))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_trace")
		await press("saga_close")
		await road(w.center(18)+l.DOOR,"First Temple gate","door18")
		if side:
			await venue(g.saga.accounts.witness(Ink.ID))
			await press("life_back")
		await venue("companion")
		await press("talk34_read" if side else "talk34_private")
		await press("saga_care" if side else "saga_watch")
		await press("saga_close")
		await inspect122(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("INK122 ",count," checks ",length_m," m ",reloads," restarts ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
