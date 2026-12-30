extends "clock120.gd"

const Axle=preload("res://saga/axle125.gd")
const Wall=preload("res://saga/wall124.gd")

func measure125(side:int,forge:bool):
	await menu_action("guide_saga")
	if forge:await press("saga_trace")
	await press("saga_close")
	await venue("forge" if forge else "castle")
	await inspect_vessel()
	var choice:="saga_sign_read_axle" if not forge else ("saga_sign_water_axle" if not side else "saga_sign_archer_axle")
	await press(choice)
	if not ok(not g.saga.ready(),"premature decision does not start the convoy"):return
	await press("saga_sign_count_axle" if not side else "saga_sign_weight_axle")
	await portable67()
	await inspect_vessel()
	await press("saga_sign_weight_axle" if not side else "saga_sign_count_axle")
	await press(choice)
	if not ok(g.saga.ready(),"both measurements precede the order"):return
	if forge:await press("saga_watch" if not side else "saga_care")
	await press("saga_close")
	await venue("exit")

func play125(side:int):
	await road(w.center(Axle.REGION)+l.DOOR,"South Castle gate","door31")
	if not side:await measure125(side,false)
	await measure125(side,true)
	if side:await measure125(side,false)
	await menu_action("guide_saga")
	await press("saga_pick1")
	if not ok(not g.saga.receipt,"check the number of places occupied by barrels"):return
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(g.saga.current()==126 and g.saga.echo(126)==Axle.AFTER[side],"Mladkor receives the intended wagon"):return
	await venue("forge")
	await revisit("witness34")
	if not ok(g.notice==Axle.RESULT[side],"the forge keeps the specific order"):return
	await venue("exit")
	await venue("castle")
	await revisit("witness34")
	ok(g.saga.witness.history.has(Axle.LIST) and g.notice.contains("шестнадцать"),"the physical convoy record survives")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://axle125_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Axle.ID:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Axle.ID
		g.saga._prepare()
		g.saga.witness.history[Wall.LOG]=[Wall.REGION,"city",side]
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(Axle.REGION)+Vector2(6,13))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await play125(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("AXLE125 ",count," checks ",length_m," m ",reloads," restarts ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
