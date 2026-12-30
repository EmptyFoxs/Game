extends "nest142.gd"

const J=preload("res://saga/jade143.gd")

func token143(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await approach77("chest")
	await inside_walk(g.saga.fittings.PLACE)
	await separate142(F142,6)
	await press("saga_fit_back143" if side else "saga_fit_turn143")
	await portable67()
	await inside_walk(g.saga.fittings.PLACE)
	await press("saga_fit_seal143" if side else "saga_fit_leaf143")
	await press("saga_fit_press143")
	if not ok(g.saga.ready() and g.saga.witness.history.get(J.TRACE)==[33,"dungeon",side],"physical token in the residence"):return
	await press("saga_watch" if not side else "saga_care")
	await press("saga_close")

func play143(side:int):
	await venue("dungeon")
	if not ok(not g.saga.ready() and l.saga_site()==J.SITES[0],"residence entry is not a solution"):return
	if side:await token143(side)
	await use130(J.SITES[1])
	if not ok(not g.saga.ready() and J.stage(g.saga)==0,"a dark pond refuses a visitor without a mark"):return
	await use130(J.SITES[0])
	await use130(J.SITES[1])
	if not ok(J.stage(g.saga)==2 and l.saga_site()==J.SITES[4 if side else 2],"choose shortcut or change of watch"):return
	if side:await use130(J.SITES[4])
	await portable67()
	if not ok(J.stage(g.saga)==2+side and l.saga_site()==J.SITES[2],"watch and guest mark survive a save"):return
	await use130(J.SITES[2])
	if not ok(l.saga_site()==J.SITES[3] and not g.saga.ready(),"lowered span does not finish the mission"):return
	await use130(J.SITES[3])
	if not ok(g.saga.ready() and g.saga.encounter()[0]=="read" and g.saga.witness.history.get(J.RECORD)==[33,"dungeon",side],"document obtained at the table"):return
	await press("saga_close")
	if not side:await token143(side)
	await menu_action("guide_saga")
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(g.saga.current()==144 and g.saga.witness.history.get(J.RECORD)==[33,"dungeon",side] and g.saga.witness.history.get(J.TRACE)==[33,"dungeon",side],"both records retained"):return
	await revisit(J.SITES[3])
	ok(g.notice==J.OUT[side] and l.sites[J.SITES[2]].state==6+side,"return to a changed bridge without a second payout")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://jade143_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in J.ID:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=J.ID
		g.saga._prepare()
		g.saga.witness.history[Circuit.CORE]=[18,"dungeon",side]
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(33)+Vector2(7,13))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await road(w.center(33)+l.DOOR,"Jade gate","door33")
		await play143(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("JADE143 ",count," checks ",length_m," m ",reloads," restores ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
