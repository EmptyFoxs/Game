extends "axle125.gd"

const Cupola=preload("res://saga/dome126.gd")

func bench126(side:int):
	await menu_action("guide_saga")
	await press("saga_close")
	await venue("cellar")
	await inspect_vessel()
	await press("saga_sign_send126")
	if not ok(not g.saga.ready(),"need both launch and reserve figures"):return
	var pair:=["saga_sign_lanes126","saga_sign_reserve126"]
	await press(pair[side])
	await portable67()
	await inspect_vessel()
	await press(pair[1-side])
	await press("saga_sign_send126")
	if not ok(g.saga.ready(),"stock accounted for"):return
	await press("saga_close")
	await venue("exit")

func shell126(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("dungeon")
	fight_inside()
	var f=g.saga.fittings
	if side:await approach77("chest")
	else:
		await inside_walk(f.PASS)
		await press("saga_fit_left")
		await press("saga_fit_wedge")
	await inside_walk(f.PLACE)
	var choice:="saga_fit_aid126" if not side else "saga_fit_rim126"
	await press(choice)
	if not ok(not g.saga.ready(),"must test the shell first"):return
	await press("saga_fit_test126")
	await portable67()
	await inside_walk(f.PLACE)
	await press(choice)
	if not ok(g.saga.ready() and g.saga.witness.history.get(Cupola.CELL)==[31,"dungeon",side],"reserve committed once"):return
	await press("saga_watch" if not side else "saga_care")
	await press("saga_close")
	await inside_walk("exit")

func play126(side:int):
	await road(w.center(Cupola.REGION)+l.DOOR,"South Castle gate","door31")
	if not side:await bench126(side)
	await shell126(side)
	if side:await bench126(side)
	await menu_action("guide_saga")
	await press("saga_pick0")
	if not ok(not g.saga.receipt,"one team is not enough"):return
	await press("saga_pick1")
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(g.saga.current()==127 and g.saga.echo(127)==Cupola.NOTE[side],"secondary stock affects the next chapter"):return
	await venue("cellar")
	await revisit("witness34")
	if not ok(g.saga.witness.history.get(Cupola.BENCH)==[31,"cellar",0] and g.notice.contains("два купола"),"the cellar records the two convoys"):return
	await venue("exit")
	await venue("dungeon")
	await approach77(g.saga.fittings.MARK)
	ok(g.notice==Cupola.NOTE[side],"the transferred reserve remains fixed")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://dome126_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Cupola.ID:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Cupola.ID
		g.saga._prepare()
		g.saga.witness.history[Axle.FORGE]=[31,"forge",side]
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(Cupola.REGION)+Vector2(6,13))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await play126(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("DOME126 ",count," checks ",length_m," m ",reloads," restarts ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
