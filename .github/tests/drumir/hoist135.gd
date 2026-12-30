extends "captive134.gd"

const Hoist=preload("res://saga/hoist135.gd")

func oil(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	if not ok(l.saga_site()=="market","walk to the separator at market"):return
	await venue("market")
	await inspect_vessel()
	await press("saga_sign_stand135")
	await press("saga_sign_fill135")
	if not ok(not g.saga.ready(),"water in the sample"):return
	await portable67()
	await inspect_vessel()
	await press("saga_sign_drain135")
	await press("saga_sign_drain135")
	await press("saga_sign_fill135")
	if not ok(not g.saga.ready(),"discarded part of the oil"):return
	await press("saga_sign_stand135")
	await press("saga_sign_drain135")
	await press("saga_sign_fill135")
	if not ok(g.saga.ready(),"two clean measures"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	await venue("exit")

func repair(side:int,alternate:bool):
	var where:String="forge"
	if alternate:
		await menu_action("guide_saga")
		await press("saga_oath")
		await press("saga_close")
		where=["house","cellar"][side]
	if not ok(l.saga_site()==where,"worksite from earlier decision "+where):return
	await venue(where)
	await inspect_vessel()
	if alternate:
		await press("saga_sign_engage135")
		if not ok(not g.saga.ready(),"engaging a stopped drive"):return
		await press("saga_sign_pull135" if side else "saga_sign_push135")
		await portable67()
		await inspect_vessel()
		await press("saga_sign_push135")
		await press("saga_sign_engage135")
	else:
		await press("saga_sign_jack135")
		await press("saga_sign_short135" if side else "saga_sign_long135")
		await press("saga_sign_lower135")
		if not ok(not g.saga.ready(),"wrong throw cannot raise the damper"):return
		await portable67()
		await inspect_vessel()
		await press("saga_sign_long135" if side else "saga_sign_short135")
		await press("saga_sign_lower135")
	if not ok(g.saga.ready() and g.saga.encounter()[0]=="read","drive unlocked without lamps"):return
	await press("saga_close")
	await venue("exit")

func shift135(side:int,alternate:bool):
	await road(w.center(12)+l.DOOR,"Eldorado gate","door12")
	if side:await oil(side)
	await repair(side,alternate)
	if not side:await oil(side)
	await menu_action("guide_saga")
	await press("saga_pick0")
	await press("saga_pick"+str(1-side))
	await press("saga_next")
	await press("saga_close")
	await portable67()
	var k:=Hoist.PLEDGE if alternate else Hoist.DRIVE
	var line:=Hoist.result(k,side)
	if not ok(g.saga.current()==136 and g.saga.deeds.get(135)==1-side and g.saga.echo(136)==line+" "+Hoist.SUPPLY[side],"deed separate from oil and route"):return
	var balance:int=g.town.data.silver
	await venue(["house","cellar"][side] if alternate else "forge")
	await revisit("witness34")
	if not ok(g.notice==line,"drive still working"):return
	await venue("exit")
	await venue("market")
	await revisit("witness34")
	ok(g.notice==Hoist.SUPPLY[side] and g.town.data.silver==balance,"no extra pay on return")

func go():
	root.disable_3d=true
	root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for run_id in 4:
		var side:int=run_id%2
		save="user://hoist135_%d_%d.cfg"%[run_id,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 135:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=135
		g.saga.deeds[131]=side
		g.saga.witness.history[Captive.SHADOW]=[30,"castle",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(12)+Vector2(-2,13))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await shift135(side,run_id>=2)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("HOIST135 ",count," checks ",length_m," m ",reloads," restores ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
