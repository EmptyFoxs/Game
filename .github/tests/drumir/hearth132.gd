extends "ratchet131.gd"

const Hearth=preload("res://saga/hearth132.gd")

func ash132(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("landmark")
	await press("guide_saga")
	var cue:="saga_plaza_keep132" if not side else "saga_plaza_hail132"
	await press(cue)
	if not ok(not g.saga.ready(),"both clues needed before placing the ember"):return
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await revisit(Hearth.STANDS[side])
	await portable67()
	await revisit(Hearth.STANDS[1-side])
	await venue("landmark")
	await press("guide_saga")
	await press(cue)
	if not ok(g.saga.witness.history.get(Hearth.COAL)==[13,"city",side],"ash at the square has its own result"):return
	await press("saga_watch" if not side else "saga_care")
	await press("saga_close")
	if g.page=="district":await press("guide_back")

func work132(side:int):
	await venue("temple")
	await inspect_vessel()
	var chosen:="saga_sign_file132" if not side else "saga_sign_cover132"
	await press(chosen)
	if not ok(not g.saga.ready(),"need two observations near the real hearth"):return
	await press("saga_sign_crack132" if not side else "saga_sign_coals132")
	await portable67()
	await inspect_vessel()
	await press("saga_sign_coals132" if not side else "saga_sign_crack132")
	await press(chosen)
	if not ok(g.saga.ready() and g.saga.witness.history.get(Hearth.RECORD)==[13,"temple",side],"the chosen exit is recorded"):return
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	await portable67()
	await revisit("witness34")
	ok(g.notice==Hearth.AFTER[side] and g.saga.echo(133)==Hearth.AFTER[side]+" "+Hearth.ASH[side],"the Hearth remembers and the next chapter sees the rescued man")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://hearth132_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Hearth.ID:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Hearth.ID
		g.saga._prepare()
		g.saga.witness.history[Lever.KEY]=[13,"dungeon",side]
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(Hearth.REGION)+Vector2(6,13))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await road(w.center(Hearth.REGION)+l.DOOR,"Arha gate","door13")
		await ash132(side)
		await work132(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("HEARTH132 ",count," checks ",length_m," m ",reloads," restores ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
