extends "dome126.gd"

const Shade=preload("res://saga/shadow127.gd")

func tracks127(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("landmark")
	await press("guide_saga")
	var choice:="saga_plaza_shelter127" if not side else "saga_plaza_meeting127"
	await press(choice)
	if not ok(not g.saga.ready(),"need both shadow comparisons"):return
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await revisit(Shade.POSTS[side])
	if not ok(Shade.found(g.saga)==1<<side,"find one observation on the street"):return
	await portable67()
	await revisit(Shade.POSTS[1-side])
	await venue("landmark")
	await press("guide_saga")
	await press(choice)
	if not ok(g.saga.ready() and g.saga.witness.history.get(Shade.KEY)==[31,"city",side],"independent plan for the second visit"):return
	await press("saga_watch" if not side else "saga_care")
	await press("saga_close")
	if g.page=="district":await press("guide_back")

func play127(side:int):
	await road(w.center(Shade.REGION)+l.DOOR,"South Castle gate","door31")
	if side:await tracks127(side)
	if side:
		await venue(g.saga.accounts.witness(Shade.ID))
		await press("life_back")
	await venue("companion")
	if not ok(g.saga.accounts.line(g.saga).begins_with(Cupola.NOTE[side]),"Lait heard about the spare charge"):return
	await press("talk34_read" if side else "talk34_private")
	if not ok(g.saga.ready(),"met Lait without leaving the city"):return
	await press("saga_close")
	if not side:await tracks127(side)
	await menu_action("guide_saga")
	await press("saga_pick"+str(side))
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(g.saga.current()==128 and g.saga.echo(128)==Shade.AFTER[side],"the next chapter remembers the plan"):return
	await revisit(Shade.POSTS[side])
	ok(g.notice==Shade.AFTER[side],"shadow marker survives the next chapter")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://shadow127_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Shade.ID:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Shade.ID
		g.saga._prepare()
		g.saga.witness.history[Cupola.CELL]=[31,"dungeon",side]
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(Shade.REGION)+Vector2(6,13))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await play127(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("SHADOW127 ",count," checks ",length_m," m ",reloads," restarts ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
