extends "shadow127.gd"

const Vein=preload("res://saga/vein128.gd")

func restore128():
	var saved_at:Vector2=w.pos()
	await press("pause")
	await press("title")
	await retire()
	await launch()
	await press("continue")
	ok(w.active and w.pos().distance_to(saved_at)<.4,"same place on the Arha road")

func tunnel128(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await road(w.center(13)+Vector2(6,11),"Arha gate approach")
	await road(w.center(13)+l.DOOR,"Arha gate","door13")
	await venue("dungeon")
	fight_inside()
	var f=g.saga.fittings
	if side:await approach77("secret")
	else:
		await inside_walk(f.PASS)
		await press("saga_fit_left")
		await press("saga_fit_wedge")
	await inside_walk(f.PLACE)
	var action:="saga_fit_vein128_press" if side else "saga_fit_vein128_brace"
	await press(action)
	if not ok(not g.saga.ready(),"inspect the veins before applying force"):return
	await press("saga_fit_vein128_find")
	await portable67()
	await inside_walk(f.PLACE)
	await press(action)
	if not ok(g.saga.witness.history.get(Vein.TRACE)==[13,"dungeon",side],"an independent underground result"):return
	await press("saga_care" if side else "saga_watch")
	await press("saga_close")

func collect128(side:int):
	if not ok(l.saga_world_point()==w.center(13)+Vein.POSITIONS[side],"the south castle clue directs the first visit"):return
	g.emit_event("gather",Vein.REGION,"Обычная руда")
	if not ok(g.saga.count==0,"ordinary ore does not advance this lead"):return
	for j in [side,1-side]:
		var key:String=Vein.SITES[j]
		if not ok(w.objs.has(key) and w.available(w.objs[key]),"sample on the shared map"):return
		await road(w.objs[key].pos,"Arha specimen "+str(j),key)
		if j==side:
			var mask:int=Vein.mask(g.saga)
			if not ok(mask==1<<j and g.saga.count==1,"only one sample is recorded"):return
			await press("world_use")
			if not ok(g.saga.count==1,"same vein does not count twice"):return
			await restore128()
			if not ok(Vein.mask(g.saga)==mask,"sample and order survive save"):return
	if not ok(g.saga.ready() and g.saga.witness.history.get(Vein.RECORD)==[13,"city",1-side],"both deposits and distinct last sample"):return
	await press("saga_close")
	await tunnel128(side)
	await menu_action("guide_saga")
	for k in [1,3,0,2]:await press("saga_pick"+str(k))
	await press("saga_next")
	await press("saga_close")
	if not ok(g.saga.current()==129 and g.saga.echo(129)==Vein.FOLLOW[1-side]+" "+Vein.TRACE_AFTER[side],"the next search retains both findings"):return
	await portable67()
	await approach77(g.saga.fittings.MARK)
	ok(g.notice==Vein.TRACE_AFTER[side],"the same chamber holds the independent trace")
	await inside_walk("exit")
	await venue("exit")
	await road(w.objs[Vein.SITES[1-side]].pos,"same Arha vein",Vein.SITES[1-side])
	ok(g.notice==Vein.CLUES[1-side],"the sampled vein is inspectable after completion")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://vein128_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Vein.ID:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Vein.ID
		g.saga._prepare()
		g.saga.witness.history[Shade.KEY]=[Shade.REGION,"city",side]
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(Vein.REGION)+Vector2(0,22))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await collect128(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("VEIN128 ",count," checks ",length_m," m ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
