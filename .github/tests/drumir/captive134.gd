extends "order133.gd"

const Captive=preload("res://saga/captive134.gd")

func trace_forge(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	if not ok(l.saga_site()=="forge","trace leads to the forge, without an ambush"):return
	await venue("forge")
	await inspect_vessel()
	await press("saga_sign_test133")
	await press("saga_sign_left133" if not side else "saga_sign_right133")
	await press("saga_sign_release133")
	if not ok(not g.saga.ready() and g.saga.witness.progress.get(Captive.DRIVE)==0,"spring resists the loaded jaw"):return
	await press("saga_sign_right133" if not side else "saga_sign_left133")
	await portable67()
	await inspect_vessel()
	await press("saga_sign_release133")
	await take("memory-lun-vice-"+str(side))
	await press("saga_sign_test133")
	if not ok(g.saga.ready() and not g.saga.main_count,"spare key does not free Vasilek"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	await venue("exit")

func trace_window(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("castle")
	await inspect_vessel()
	await press("saga_sign_lift134")
	await press("saga_sign_near134")
	await press("saga_sign_lift134")
	if not ok(not g.saga.ready(),"overlapping shadows yield no evidence"):return
	await portable67()
	await inspect_vessel()
	for i in 2-side:await press("saga_sign_far134")
	await take("memory-lun-shutter-"+str(side))
	await press("saga_sign_lift134")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Captive.SHADOW)==[30,"castle",side],"copy falls on collar or seal"):return
	# The book reward must not overwrite the physical result.
	await press("saga_care" if side else "saga_watch")
	await press("saga_close")
	await venue("exit")

func hearing134(side:int):
	if side:
		await trace_window(side)
		await venue(g.saga.accounts.witness(134))
		await press("life_back")
	await venue("companion")
	var line:String=g.saga.accounts.line(g.saga)
	if not ok(("вмятины" if side else "молот") in line,"Asmodeus remembers the forge"):return
	await take("memory-lun-hearing-"+str(side))
	await press("talk34_read" if side else "talk34_private")
	if not ok(g.saga.ready(),"testimony or private meeting"):return
	await press("saga_close")
	if not side:await trace_window(side)
	await menu_action("guide_saga")
	await press("saga_pick"+str(side))
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(g.saga.current()==135 and g.saga.echo(135)==Captive.SHADOW_END[side],"the window decision reaches the mines"):return
	await venue("castle")
	await revisit("witness34")
	ok(g.notice==Captive.SHADOW_END[side],"castle remembers the independent decision")
	await take("memory-lun-collar-"+str(side))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://captive134_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Order.ID:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Order.ID
		g.saga._prepare()
		g.saga.witness.history[Hearth.RECORD]=[13,"temple",side]
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(Order.REGION)+Vector2(7,13))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await road(w.center(Order.REGION)+l.DOOR,"Citadel gate","door30")
		await trace_forge(side)
		await play133(side)
		await venue("exit")
		await venue("forge")
		await revisit("witness34")
		ok(g.notice==Captive.DRIVE_END[side],"physical outcome in the forge")
		await take("memory-lun-vice-return-"+str(side))
		await venue("exit")
		await hearing134(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("CAPTIVE134 ",count," checks ",length_m," m ",reloads," restores ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
