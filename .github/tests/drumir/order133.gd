extends "hearth132.gd"

const Order=preload("res://saga/order133.gd")

func play133(side:int):
	await venue("dungeon")
	if not ok(not g.saga.ready() and l.saga_site()==Order.SITES[0],"real stairs without automatic rescue"):return
	await use130(Order.SITES[1+side])
	if not ok(not g.saga.ready(),"the key must be inspected"):return
	await use130(Order.SITES[0])
	if not ok(l.saga_site()==Order.SITES[1+side] and g.notice==Order.CLUES[side],"the hearth route changes the golem approach"):return
	await portable67()
	await use130(Order.SITES[2-side])
	if not ok(not g.saga.ready(),"wrong lock rejected after reload"):return
	await use130(Order.SITES[1+side])
	if not ok(g.saga.ready() and g.saga.witness.history.get(Order.RECORD)==[30,"dungeon",side],"Vasilek is released by a real action"):return
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	await portable67()
	await revisit(Order.SITES[1+side])
	var report:String=Order.OUT[side]
	if g.saga.traces.has(133):report+=" "+g.saga.witness.Captive.DRIVE_END[g.saga.traces[133]]
	ok(g.notice==Order.OUT[side] and g.saga.echo(134)==report,"the site and the next chapter retain the release")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://order133_%d_%d.cfg"%[side,Time.get_ticks_usec()]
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
		await play133(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("ORDER133 ",count," checks ",length_m," m ",reloads," restores ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
