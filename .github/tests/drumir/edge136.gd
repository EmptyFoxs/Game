extends "hoist135.gd"

const Edge=preload("res://saga/edge136.gd")

func surrender(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("temple")
	await inspect_vessel()
	await press("saga_sign_hang136")
	await press("saga_sign_hang136")
	await press("saga_sign_hang136")
	await press("saga_sign_admit136")
	if not ok(not g.saga.ready(),"hidden knife cannot cross the line"):return
	await portable67()
	await inspect_vessel()
	await press("saga_sign_untie136")
	await press("saga_sign_hang136")
	await press("saga_sign_admit136")
	if not ok(g.saga.ready(),"knife kept on the rack"):return
	await press("saga_watch" if not side else "saga_care")
	await press("saga_close")
	await venue("exit")

func audience(side:int):
	await road(w.center(12)+l.DOOR,"Eldorado gate","door12")
	if side:await surrender(side)
	await revisit(Edge.SITES[1-side])
	if not ok(Edge.found(g.saga)==2-side,"one approach available"):return
	await portable67()
	await venue("landmark")
	await press("guide_saga")
	var actions:=["saga_plaza_kneel136","saga_plaza_envoy136"]
	await press(actions[1-side])
	if not ok(not g.saga.ready(),"cannot use the missing item"):return
	await press(actions[side])
	if not ok(g.saga.ready() and g.saga.encounter()[0]=="read","audience after the ritual"):return
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	if not side:await surrender(side)
	await menu_action("guide_saga")
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(g.saga.current()==137 and g.saga.echo(137)==Edge.AFTER[side]+" "+Edge.RETURN[1-side],"oath and prisoner exchange independent"):return
	await revisit(Edge.SITES[1-side])
	if not ok(g.notice==Edge.AFTER[side],"can revisit the original marker"):return
	await venue("temple")
	await revisit("witness34")
	ok(g.notice==Edge.RETURN[1-side],"saved scabbards")

func go():
	root.disable_3d=true
	root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for run_id in 2:
		var side:int=run_id%2
		save="user://hoist136_%d_%d.cfg"%[run_id,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 136:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=136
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
		await audience(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("EDGE136 ",count," checks ",length_m," m ",reloads," restores ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
