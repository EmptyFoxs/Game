extends "cradle83.gd"

const Well=preload("res://saga/well84.gd")
var outcomes84:=[]
var vertices84:=[]

func water_site(key:String):
	if not ok(w.objs.has(key),"well site "+key):return
	var p:Vector2=w.objs[key].pos
	await road(p,"Frontier "+key,key)

func market84(side:int):
	await road(w.center(7)+l.DOOR,"Frontier gate","door7")
	if not ok(l.region==7 and l.kind=="city","walk through actual gate"):return
	await venue("market")
	await venue("witness34")
	await press("saga_sign_ink")
	if not ok(not g.saga.ready() and g.saga.witness.notice!="","both clues required"):return
	await press("saga_sign_neck" if side else "saga_sign_map")
	await portable67()
	await venue("witness34")
	await press("saga_sign_map" if side else "saga_sign_neck")
	await press("saga_sign_ink")
	if not ok(g.saga.ready(),"known water marks"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	await venue("exit")
	await venue("exit")

func water84(side:int):
	if side:
		await menu_action("guide_saga")
		await press("saga_trace")
		await press("saga_close")
		await market84(side)
	await road(w.center(7)+Vector2(0,14),"Frontier well path")
	if not ok(w.objs.has_all([Well.PUMP,Well.RACK]),"well and rack in the same streamed approach"):return
	var a:Vector2=w.objs[Well.PUMP].pos
	var b:Vector2=w.objs[Well.RACK].pos
	if not ok(a.distance_to(b)>12. and w.valid(a,.45) and w.valid(b,.45),"separate unobstructed destinations"):return
	var first:=Well.PUMP if side else Well.RACK
	await water_site(first)
	if not ok(Well.phase(g.saga)==(2 if side else 1) and not g.saga.ready(),"one action cannot fill the skins"):return
	await reload_world84()
	await water_site(Well.RACK if side else Well.PUMP)
	if not ok(Well.phase(g.saga)==3 and not g.saga.ready(),"both actions still require a return to the pump"):return
	await take("memory-lun-well-path-"+str(side))
	await water_site(Well.PUMP)
	if not ok(g.saga.ready() and g.saga.witness.history.get(Well.KEY)==[7,"city",side],"supply ready with the last cradle outcome"):return
	if side==0:
		await press("saga_trace")
		await press("saga_close")
		await market84(side)
		await menu_action("guide_saga")
	await press("saga_pick2")
	if not ok(g.saga.receipt and g.saga.paid==85,"signed the supply"):return
	await press("saga_next")
	await press("saga_close")
	await reload_world84()
	await water_site(Well.RACK if side else Well.PUMP)
	if not ok(g.notice==Well.REPORT[side] and g.saga.echo(85)==Well.REPORT[side],"route remembered after return"):return
	var item:Dictionary=w.objs[Well.RACK if side else Well.PUMP]
	var shape:=hash(item.node.get_node("Station84").mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
	if not ok(item.title==Well.AFTER[side] and item.get("packed84",-2)==side and shape not in vertices84,"physical packed state after reload"):return
	vertices84.append(shape)
	await take("memory-lun-well-return-"+str(side))
	outcomes84.append(g.notice)

func reload_world84():
	var at:Vector2=w.pos()
	var data:=ConfigFile.new()
	if not ok(data.load(save)==OK,"restorable world position"):return
	var text:String=g.profiles.transfer.encode(data)
	var rebuilt=g.profiles.transfer.decode(text)
	if not ok(rebuilt!=null and rebuilt.save(save)==OK,"travel checkpoint transfer"):return
	await press("pause")
	await press("title")
	await retire()
	await launch()
	await press("continue")
	ok(w.active and at.distance_to(w.pos())<.48,"restored near the watering place")
	reloads+=1

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://well84_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 84:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=84
		g.saga.witness.history[Cradle.FORGE]=[13,"forge",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(7)+Vector2(9,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await water84(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		if outcomes84.size()!=2 or outcomes84[0]==outcomes84[1]:failed.append("both supply choices")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless" and snapshots!=4:failed.append("four rendered frames")
	print("WELL84 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
