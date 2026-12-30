extends "vein128.gd"

const Bear=preload("res://saga/bear129.gd")

func rescue129(side:int):
	await venue("dungeon")
	while l.sites.has("down") and failed.is_empty():
		var floor_id:int=l.level
		for attempt in 10:
			fight_inside()
			if l.level!=floor_id or not failed.is_empty():break
			await menu_action("guide_walk:down")
			for i in 1500:
				if l.level!=floor_id or l.danger() or (l.target=="" and l.trail.is_empty()) or not failed.is_empty():break
				frame_inside()
		if not ok(l.level==floor_id+1,"walk to the next floor"):return
	if not ok(l.level==l.hollows.floors(Bear.REGION)-1 and l.sites.has("boss"),"physical path to the keeper"):return
	for attempt in 9:
		fight_inside()
		if l.done("boss") or not failed.is_empty():break
		await menu_action("guide_walk:boss")
		for i in 1100:
			if l.danger() or (l.trail.is_empty() and i>60) or not failed.is_empty():break
			frame_inside()
	fight_inside()
	if not ok(l.done("boss") and not g.saga.ready() and l.saga_site()==Bear.SITE,"boss defeated, bear still chained"):return
	await inside_walk(Bear.SITE)
	var handles:=["saga_fit_brace129","saga_fit_pin129"]
	await press(handles[side])
	if not ok(not g.saga.ready(),"cannot force the clasp"):return
	await press("saga_fit_inspect129")
	await portable67()
	if not ok(l.done("boss"),"checkpoint doesn't resurrect the keeper"):return
	await inside_walk(Bear.SITE)
	await press(handles[1-side])
	if not ok(not g.saga.ready(),"incorrect approach rejected"):return
	await press(handles[side])
	if not ok(g.saga.ready() and g.saga.witness.history.get(Bear.LOG)==[13,"dungeon",side],"bear actually freed"):return
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	await portable67()
	await approach77(Bear.SITE)
	var note:String=Bear.AFTER[side]+" "+Bear.HIVE_CLUES[1-side] if g.saga.witness.history.has(Bear.HONEY) else Bear.AFTER[side]
	ok(g.notice==Bear.AFTER[side] and g.saga.echo(130)==note,"the clasp and later conversation record different methods")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://bear129_%d_%d.cfg"%[side,Time.get_ticks_usec()]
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
		w.enter(w.center(Bear.REGION)+Vector2(6,13))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await road(w.center(Bear.REGION)+l.DOOR,"Arha gate","door13")
		await rescue129(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("BEAR129 ",count," checks ",length_m," m ",reloads," restarts ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
