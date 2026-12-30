extends "reserve144.gd"

func dates144(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("landmark")
	await press("guide_saga")
	if not ok(g.saga.tracing and g.saga.plaza.here(g.saga),"compare the wax at the city monument"):return
	await press("saga_plaza_set")
	if not ok(not g.saga.ready() and not g.saga.plaza.problem.is_empty(),"misaligned dates cannot be submitted"):return
	for i in 2:await press("saga_plaza_turn")
	if side:await press("saga_plaza_reflect")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await portable67()
	if not ok(g.saga.plaza.stages.get(144)==(5 if side else 2) and g.saga.tracing and l.near("landmark"),"DR34 keeps the partial impression and location"):return
	await menu_action("guide_saga")
	for i in (2 if side else 5):await press("saga_plaza_turn")
	await press("saga_plaza_set")
	if not ok(g.saga.ready() and not g.saga.plaza.stages.has(144),"alignment solves only the trace"):return
	await press("saga_care" if side else "saga_watch")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	if not ok(g.saga.decision==1-side and not g.saga.tracing,"testimony independent from the order"):return
	await portable67()

func cross144(side:int):
	if side:await dates144(side)
	if not failed.is_empty():return
	await venue("dungeon")
	for i in ([1,0,3] if side else [0,1,2,3]):await use130(Reserve.SITES[i])
	if not ok(g.saga.ready() and g.saga.witness.history.get(Reserve.RECORD)==[33,"dungeon",side],"physical order"):return
	await press("saga_close")
	await inside_walk("exit")
	if not ok(l.active and l.kind=="city" and l.region==33,"back from the eastern wall"):return
	if not side:await dates144(side)
	if not ok(g.saga.ready() and g.saga.decision==1-side and g.saga.current()==144,"both tasks coexist before claiming"):return
	var pos:Vector2=l._pos()
	await menu_action("guide_saga")
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	if not ok(l._pos().distance_to(pos)<.2 and g.saga.paid==145,"no automatic transfer"):return
	await portable67()
	if not ok(g.saga.current()==145 and g.saga.traces.get(144)==1-side and g.saga.echo(145)==Reserve.OUT[side],"both choices retained in 145"):return
	await venue("landmark")
	ok(l.sites.landmark.say==g.saga.lead(144)[4-side] and l.root.has_node("Plaza34"),"the monument recalls the testimony")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://seal144_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Reserve.ID:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Reserve.ID
		g.saga._prepare()
		g.saga.witness.history[J.RECORD]=[33,"dungeon",side]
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
		await cross144(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("SEAL144 ",count," checks ",length_m," m outdoors ",local_steps," interior steps ",reloads," restores ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
