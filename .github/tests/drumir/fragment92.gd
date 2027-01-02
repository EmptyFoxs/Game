extends "mould91.gd"

const Fragment=preload("res://saga/fragment92.gd")
var joints92:=[]

func forge92(side:int):
	await venue("forge")
	await venue("witness34")
	await press("saga_sign_tap")
	if not ok(not g.saga.ready() and g.saga.witness.notice!="","no hammer strike without a seated mould"):return
	await press("saga_sign_mould")
	await portable67()
	await venue("witness34")
	var props:=["saga_sign_left","saga_sign_right"]
	await press(props[1-side])
	await press("saga_sign_tap")
	if not ok(not g.saga.ready(),"reject the displaced support"):return
	await press(props[side])
	await take("memory-lun-fragment-forge-"+str(side))
	await press("saga_sign_tap")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Fragment.KEY)==[18,"forge",side],"physical match of the two edges"):return
	await press("saga_close")
	await venue("exit")

func cellar92(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("dungeon")
	var fit=g.saga.fittings
	fight_inside()
	if side:
		await inside_walk(fit.PASS)
		await press("saga_fit_left")
		await press("saga_fit_wedge")
		if not ok(not l.done("chest"),"side approach bypasses the treasure"):return
	else:
		await approach77("chest")
	await inside_walk(fit.PLACE)
	await press("saga_fit_wrap")
	if not ok(not g.saga.ready(),"must handle the material at the fixture"):return
	await press("saga_fit_seat")
	await portable67()
	fit=g.saga.fittings
	await inside_walk(fit.PLACE)
	var ways:=["saga_fit_direct","saga_fit_padded"]
	await press(ways[1-side])
	await press("saga_fit_wrap")
	if not ok(not g.saga.ready(),"incorrect contact cannot capture the crumb"):return
	await press(ways[side])
	await press("saga_fit_wrap")
	if not ok(g.saga.ready() and fit.archive.get(Fragment.CORE)==side,"the two touch routes reach a real shard"):return
	await press("saga_care" if side else "saga_watch")
	await press("saga_close")
	await inside_walk("exit")

func play92(side:int):
	await road(w.center(18)+Vector2(6,11),"Second fragment road")
	await road(w.center(18)+l.DOOR,"Second fragment gate","door18")
	await in_city92(side)

func in_city92(side:int,mould:=-1):
	if mould<0:mould=side
	if side:await cellar92(side)
	await forge92(mould)
	if not side:await cellar92(side)
	await menu_action("guide_saga")
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	if not ok(g.saga.current()==93 and g.saga.traces.get(92)==1-side,"next chapter and independent trace"):return
	await venue("forge")
	await portable67()
	await revisit("witness34")
	if not ok(g.notice==Fragment.REPORT[mould] and g.saga.echo(93)==Fragment.REPORT[mould],"the installed support is retained"):return
	joints92.append(g.notice)
	await take("memory-lun-fragment-return-"+str(side))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://fragment92_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 92:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=92
		g.saga.witness.history[Stamp.HAMMER]=[12,"forge",side]
		g.saga.witness.history[Mould.KEY]=[18,"temple",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(18)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await play92(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(joints92.size()==2 and joints92[0]!=joints92[1],"two support geometry outcomes")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four rendered frames")
	print("FRAGMENT92 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
