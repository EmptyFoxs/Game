extends "exit117.gd"

const Ring=preload("res://saga/ring118.gd")

func hall118():
	await venue("dungeon")
	while l.sites.has("down") and failed.is_empty():
		fight_inside()
		await venue("down")
	if not ok(l.level==l.hollows.floors(Ring.REGION)-1 and l.sites.has("boss"),"physical descent to the keeper"):return
	for attempt in 9:
		fight_inside()
		if l.done("boss") or not failed.is_empty():break
		await menu_action("guide_walk:boss")
		for i in 1100:
			if l.danger() or (l.trail.is_empty() and i>60) or not failed.is_empty():break
			frame_inside()
	fight_inside()
	ok(l.done("boss") and g.saga.count==0 and l.saga_site()==Ring.INSPECT,"keeper fell, ring still silent "+str([l.done("boss"),g.saga.count,l.saga_site(),l._pos(),g.notice]))

func use118(key:String):
	if not failed.is_empty():return
	fight_inside()
	await menu_action("guide_walk:"+key)
	for i in 900:
		if g.page!="" or (l.target=="" and l.trail.is_empty()) or not failed.is_empty():break
		frame_inside()
	ok(l.near(key),"walk to "+key)

func restore118(side:int):
	await use118(Ring.RELAYS[side])
	if not ok(not g.saga.ready() and not g.saga.witness.history.has(Ring.RECORD),"contact requires prior inspection"):return
	await use118(Ring.INSPECT)
	if not ok(g.notice==Ring.ORDER[side] and l.saga_site()==Ring.RELAYS[side],"the 117 exit determines the live relay"):return
	await portable67()
	if not ok(l.done("boss") and l.saga_site()==Ring.RELAYS[side],"keeper and ring progress survive restart"):return
	await use118(Ring.RELAYS[1-side])
	if not ok(not g.saga.ready(),"dead relay cannot restore the call"):return
	await use118(Ring.RELAYS[side])
	if not ok(g.saga.ready() and g.saga.witness.history.get(Ring.RECORD)==[Ring.REGION,"dungeon",side],"selected relay restored the call"):return
	await press("saga_close")
	await portable67()
	await revisit(Ring.RELAYS[side])
	ok(g.saga.echo(119)==Ring.AFTER[side] and g.notice==Ring.AFTER[side],"later chapter and the room remember the call")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://ring118_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Ring.ID:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Ring.ID
		g.saga._prepare()
		g.saga.witness.history[Escape.LATCH]=[Escape.REGION,"dungeon",side]
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(Ring.REGION)+Vector2(7,13))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await road(w.center(Ring.REGION)+l.DOOR,"Citadel gate","door30")
		await hall118()
		await restore118(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("RING118 ",count," checks ",length_m," m ",reloads," restarts ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
