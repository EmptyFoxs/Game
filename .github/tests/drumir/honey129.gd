extends "bear129.gd"

func gather129(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	if not ok(l.saga_world_point()==w.center(13)+Bear.OFFSETS[side],"earlier evidence points to the first hive"):return
	g.emit_event("gather",13,"Обычные припасы")
	if not ok(g.saga.count==0,"generic loot does not replace honey"):return
	for i in [side,1-side]:
		var key:String=Bear.HIVES[i]
		await road(w.objs[key].pos,"Wild honey "+str(i),key)
		if i==side:
			if not ok(Bear.hive_mask(g.saga)==1<<i,"first hive recorded"):return
			await press("world_use")
			if not ok(g.saga.count==1,"no duplicate from one tree"):return
			await restore128()
			if not ok(Bear.hive_mask(g.saga)==1<<i,"hive persisted"):return
	if not ok(g.saga.ready() and g.saga.witness.history.get(Bear.HONEY)==[13,"city",1-side],"both hives visited"):return
	await press("saga_care" if side else "saga_watch")
	await press("saga_close")
	await road(w.center(13)+Vector2(6,11),"Arha approach")
	await road(w.center(13)+l.DOOR,"Arha gate","door13")
	await rescue129(side)

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://honey129_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Bear.ID:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Bear.ID
		g.saga._prepare()
		g.saga.witness.history[Vein.TRACE]=[Bear.REGION,"dungeon",side]
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(Bear.REGION)+Vector2(0,21))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await gather129(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("HONEY129 ",count," checks ",length_m," m ",reloads," portable restorations ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
