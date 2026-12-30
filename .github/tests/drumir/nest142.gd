extends "crutch141.gd"

const Circuit=preload("res://saga/nest142.gd")
const H142="saga_sign_"
const F142="saga_fit_"

func separate142(prefix:String,total:int):
	for i in 3:await process_frame
	var buttons:=[]
	for key in g.hud.zones:
		if not key.begins_with(prefix):continue
		var b:Rect2=g.hud.zones[key]
		for a in buttons:ok(not b.intersects(a),"touch targets "+key)
		buttons.append(b)
	ok(buttons.size()==total,"count buttons "+prefix+str(buttons))

func forge142(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("forge")
	if not ok(l.kind=="forge" and not g.saga.ready(),"entry alone cannot heal a split"):return
	await inspect_vessel()
	await separate142(H142,5)
	var before:=board141()
	await press(H142+"tongs142")
	if not ok(not g.saga.ready() and g.saga.witness.notice!="","no cold folds"):return
	for i in 2:await press(H142+"bellows142")
	await press(H142+"tongs142")
	var mid:=board141()
	if not ok(before!=mid and g.saga.witness.progress.get(Circuit.RIM)==5,"one fold visible"):return
	await portable67()
	await inspect_vessel()
	if not ok(board141()==mid,"restored hot rim"):return
	if side:
		await press(H142+"sound142")
		if not ok(not g.saga.ready(),"no bell with one fold"):return
		for action in ["bellows142","tongs142","water142","sound142"]:await press(H142+action)
	else:await press(H142+"silver142")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Circuit.RIM)==[18,"forge",side],"physical rim"):return
	await press("saga_watch" if not side else "saga_care")
	await press("saga_close")
	await venue("exit")

func vault142(side:int):
	await venue("dungeon")
	fight_inside()
	var f=g.saga.fittings
	if side:await approach77("secret")
	else:
		await inside_walk(f.PASS)
		await press("saga_fit_left")
		await press("saga_fit_wedge")
	await inside_walk(f.PLACE)
	if not ok(not g.saga.ready() and Circuit.hinge(g.saga)==side,"bearing after forge or sentry"):return
	await separate142(F142,6)
	await press(F142+("west142" if side else "east142"))
	await press(F142+"drain142")
	if not ok(f.bundle(g.saga)[1]==0 and f.notice!="","inner circuit protected"):return
	await press(F142+("east142" if side else "west142"))
	await press(F142+"drain142")
	await press(F142+"seal142")
	if not ok(not g.saga.ready() and f.bundle(g.saga)[1]==1,"cannot leave the guest behind"):return
	if side:await press(F142+"line142")
	await portable67()
	f=g.saga.fittings
	await inside_walk(f.PLACE)
	if not ok(f.bundle(g.saga).slice(1)==[3 if side else 1,side+1],"shunt and slack after load"):return
	await press(F142+("line142" if side else "hand142"))
	await press(F142+"seal142")
	if not ok(g.saga.ready() and g.saga.encounter()[0]=="read" and g.saga.witness.history.get(Circuit.CORE)==[18,"dungeon",side],"guest saved in the gallery"):return
	await press("saga_close")
	await inside_walk("exit")
	ok(l.active and l.kind=="city" and l.region==18,"back in First Temple after the vault")

func route142(side:int):
	await road(w.center(18)+l.DOOR,"First Temple","door18")
	if side:await forge142(side)
	await vault142(side)
	if not side:await forge142(side)
	await menu_action("guide_saga")
	await press("saga_pick0")
	if not ok(g.saga.passed,"scroll before decision"):return
	await press("saga_pick"+str(1-side))
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(g.saga.current()==143 and g.saga.deeds.get(142)==1-side and g.saga.traces.get(142)==1-side and g.saga.echo(143)==Circuit.echo(g.saga),"physical actions kept across a contrary decision"):return
	var coins:int=g.town.data.silver
	await venue("forge")
	await revisit("witness34")
	ok(g.notice==Circuit.FORGE[side],"forge on return")
	await venue("exit")
	await venue("dungeon")
	await approach77(g.saga.fittings.MARK)
	ok(g.notice==Circuit.EXIT[side] and g.town.data.silver==coins,"scroll on return without more pay")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://nest142_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Circuit.ID:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Circuit.ID
		g.saga._prepare()
		g.saga.witness.history[g.saga.witness.Crutch.KEY]=[18,"house",0]
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(18)+Vector2(8,-10))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await route142(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("NEST142 ",count," checks ",length_m," m ",reloads," restores ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
