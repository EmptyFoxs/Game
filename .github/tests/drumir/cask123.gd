extends "seal116.gd"

const Cask=preload("res://saga/cask123.gd")

func market123(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("market")
	await inspect_vessel()
	var choice:="saga_sign_wrap" if side==0 else "saga_sign_buyer"
	await press(choice)
	if not ok(not g.saga.ready(),"a bag requires evidence"):return
	await press("saga_sign_scent" if not side else "saga_sign_knot")
	await portable67()
	await inspect_vessel()
	await press("saga_sign_knot" if not side else "saga_sign_scent")
	await press(choice)
	if not ok(g.saga.ready() and g.saga.witness.history.get(Cask.MARKET)==[18,"market",side],"different city evidence"):return
	await press("saga_watch" if not side else "saga_care")
	await press("saga_close")
	await venue("exit")

func cellar123(side:int):
	await venue("dungeon")
	fight_inside()
	var f=g.saga.fittings
	if side:await approach77("secret")
	else:
		await inside_walk(f.PASS)
		await press("saga_fit_left")
		await press("saga_fit_wedge")
	await inside_walk(f.PLACE)
	await press("saga_fit_look")
	await press("saga_fit_roll")
	if not ok(not g.saga.ready() and f.bundle(g.saga)[1]==1,"a loaded cask cannot roll away"):return
	await press("saga_fit_hoop")
	await portable67()
	f=g.saga.fittings
	await inside_walk(f.PLACE)
	for action in ["plug","tap","roll"]:await press("saga_fit_"+action)
	if not ok(g.saga.ready() and g.saga.witness.history.get(Cask.RECORD)==[18,"dungeon",side],"sequence uncovers the beacon"):return
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(g.saga.current()==124 and g.saga.echo(124)==Cask.AFTER[side],"the next chapter remembers the cask"):return
	if not ok(l.sites.has(f.MARK) and l.sites[f.MARK].ticket==Cask.FIT,"cask stays in the chamber"):return
	await approach77(f.MARK)
	if not ok(g.notice==Cask.AFTER[side],"the shifted cask remains"):return
	await inside_walk("exit")
	await venue("market")
	await revisit("witness34")
	ok(g.notice==Cask.MARKET_OUTCOME[side],"the market keeps its own version")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://cask123_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Cask.ID:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Cask.ID
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(18)+Vector2(6,13))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await road(w.center(18)+l.DOOR,"First Temple gate","door18")
		await market123(side)
		await cellar123(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("CASK123 ",count," checks ",length_m," m ",reloads," restarts ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
