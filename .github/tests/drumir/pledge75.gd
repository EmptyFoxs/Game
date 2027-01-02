extends "span99.gd"

const Pledge=preload("res://saga/pledge75.gd")
var replies75:=[]

func taking75(side:int):
	await road(w.center(13)+Vector2(6,11),"Arha pledge road")
	await road(w.center(13)+l.DOOR,"Arha gate","door13")
	await menu_action("guide_saga")
	await press("saga_oath")
	await press("saga_close")
	var room:String=["temple","forge"][side]
	if not ok(g.saga.oath and l.saga_site()==room,"the earlier promise selects the room"):return
	await venue(room)
	await venue("witness34")
	await press("saga_sign_fasten")
	if not ok(not g.saga.ready(),"needs a rim and matching support"):return
	await press("saga_sign_rim")
	await transfer_arha()
	await venue("witness34")
	if not ok(g.saga.witness.progress.get(Pledge.KEY)==1 and g.saga.oath,"the uncovered rim survives a transfer"):return
	var actions:=["saga_sign_fold","saga_sign_turn"]
	await press(actions[1-side])
	await press("saga_sign_fasten")
	if not ok(not g.saga.ready(),"wrong side rejected"):return
	await press(actions[side])
	await take("memory-lun-pledge75-work-"+str(side))
	await press("saga_sign_fasten")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Pledge.KEY)==[13,room,side],"promise recorded at the physical fixture"):return
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	if not ok(g.saga.current()==76 and g.saga.used_paths.get(75)==side,"different promises retained"):return
	await transfer_arha()
	await revisit("witness34")
	if not ok(g.notice==Pledge.OUTCOMES[side] and g.saga.echo(76)==g.notice,"consequences remain in the same room"):return
	await take("memory-lun-pledge75-result-"+str(side))
	replies75.append(g.notice)

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://pledge75_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 75:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=75
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(13)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await taking75(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(replies75.size()==2 and replies75[0]!=replies75[1],"two observable promises")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four rendered frames")
	print("PLEDGE75 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
