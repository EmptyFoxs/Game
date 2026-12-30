extends "arch100.gd"

const Pledge=preload("res://saga/pledge100.gd")
var replies100:=[]

func oath100(side:int):
	await road(w.center(17)+Vector2(6,11),"Rainbow pledge road")
	await road(w.center(17)+l.DOOR,"Rainbow pledge gate","door17")
	await menu_action("guide_saga")
	await press("saga_oath")
	await press("saga_close")
	var target:=Pledge.GUIDE if side==0 else "house"
	if not ok(g.saga.oath and l.saga_site()==target,"the earlier deed selects the oath route"):return
	var tool:=Pledge.GUIDE if side==0 else "witness34"
	if side==1:await venue("house")
	await venue(tool)
	var inspect:=["pulse","soot"]
	var wrong:=["echo","lit"]
	var right:=["stone","clean"]
	await press("saga_sign_"+right[side])
	if not ok(not g.saga.ready(),"must examine the route first"):return
	await press("saga_sign_"+inspect[side])
	await portable67()
	await venue(tool)
	if not ok(g.saga.witness.progress.get(Pledge.KEY)==1 and g.saga.oath,"the examined clue survives a transfer"):return
	await press("saga_sign_"+wrong[side])
	if not ok(not g.saga.ready(),"a false route never completes the oath"):return
	await take("memory-lun-pledge100-work-"+str(side))
	await press("saga_sign_"+right[side])
	if not ok(g.saga.ready() and Pledge.record(g.saga)==side,"actual bridge oath recorded"):return
	await press("saga_pick0")
	await press("saga_pick"+str(side))
	await press("saga_next")
	await press("saga_close")
	if not ok(g.saga.current()==101 and g.saga.used_paths.get(100)==side,"the deed and oath are distinct"):return
	await portable67()
	await revisit(tool)
	if not ok(g.notice==Pledge.AFTER[side] and g.saga.echo(101)==g.notice,"consequences remain on the route"):return
	await take("memory-lun-pledge100-end-"+str(side))
	replies100.append(g.notice)

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://pledge100_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 100:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=100
		g.saga.deeds[89]=side
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(17)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await oath100(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(replies100.size()==2 and replies100[0]!=replies100[1],"two observable oath routes")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four rendered frames")
	print("PLEDGE100 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
