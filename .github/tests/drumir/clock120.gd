extends "seal116.gd"

const Clock=preload("res://saga/clock120.gd")
const Glass=preload("res://saga/glass119.gd")

func clock120(side:int,secondary:bool):
	await menu_action("guide_saga")
	if secondary:await press("saga_trace")
	await press("saga_close")
	await venue("house" if secondary else "temple")
	await inspect_vessel()
	var commit:="saga_sign_allow" if not secondary else ("saga_sign_bed" if side==0 else "saga_sign_cover")
	await press(commit)
	if not ok(not g.saga.ready(),"no commitment before inspecting the record"):return
	await press("saga_sign_gear" if side==0 else "saga_sign_tag")
	await portable67()
	await inspect_vessel()
	await press("saga_sign_tag" if side==0 else "saga_sign_gear")
	await press(commit)
	if not ok(g.saga.ready(),"both observations unlock the action"):return
	if secondary:await press("saga_watch" if side==0 else "saga_care")
	await press("saga_close")
	await venue("exit")

func play120(side:int):
	await road(w.center(Clock.REGION)+l.DOOR,"First Temple gate","door18")
	if side==0:await clock120(side,false)
	await clock120(side,true)
	if side==1:await clock120(side,false)
	await menu_action("guide_saga")
	await press("saga_pick"+str(side))
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(g.saga.current()==121 and g.saga.echo(121)==Clock.LINES[side]+" "+Clock.HOME[side],"same primary and independent secondary choice"):return
	await venue("house")
	await revisit("witness34")
	if not ok(g.notice==Clock.HOME[side],"visible litter or sickbed"):return
	await venue("exit")
	await venue("temple")
	await revisit("witness34")
	ok(g.notice==Clock.LINES[side],"orders or empty bench remain in the temple")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://clock120_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Clock.ID:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Clock.ID
		g.saga._prepare()
		g.saga.witness.history[Glass.RECORD]=[Glass.REGION,"dungeon",side]
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(Clock.REGION)+Vector2(6,13))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await play120(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("CLOCK120 ",count," checks ",length_m," m ",reloads," restarts ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
