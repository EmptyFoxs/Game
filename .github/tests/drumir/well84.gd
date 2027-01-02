extends "cradle83.gd"

const Well=preload("res://saga/well84.gd")
var outcomes84:=[]
var vertices84:=[]

func water84(side:int):
	await route84(self,side)

static func water_site(run,key:String):
	if not run.ok(run.w.objs.has(key),"well site "+key):return
	var p:Vector2=run.w.objs[key].pos
	await run.road(p,"Frontier "+key,key)

static func market84(run,side:int):
	await run.road(run.w.center(7)+run.l.DOOR,"Frontier gate","door7")
	if not run.ok(run.l.region==7 and run.l.kind=="city","walk through actual gate"):return
	await run.venue("market")
	await run.venue("witness34")
	await run.press("saga_sign_ink")
	if not run.ok(not run.g.saga.ready() and run.g.saga.witness.notice!="","both clues required"):return
	await run.press("saga_sign_neck" if side else "saga_sign_map")
	await run.portable67()
	await run.venue("witness34")
	await run.press("saga_sign_map" if side else "saga_sign_neck")
	await run.press("saga_sign_ink")
	if not run.ok(run.g.saga.ready(),"known water marks"):return
	await run.press("saga_watch" if side else "saga_care")
	await run.press("saga_close")
	await run.venue("exit")
	await run.venue("exit")

static func route84(run,side:int):
	if side:
		await run.menu_action("guide_saga")
		await run.press("saga_trace")
		await run.press("saga_close")
		await market84(run,side)
	await run.road(run.w.center(7)+Vector2(0,14),"Frontier well path")
	if not run.ok(run.w.objs.has_all([Well.PUMP,Well.RACK,Well.SHADE]),"well and rack in the same streamed approach"):return
	var a:Vector2=run.w.objs[Well.PUMP].pos
	var b:Vector2=run.w.objs[Well.RACK].pos
	if not run.ok(a.distance_to(b)>12. and run.w.valid(a,.45) and run.w.valid(b,.45),"separate unobstructed destinations"):return
	await water_site(run,Well.SHADE)
	if not run.ok(Well.phase(run.g.saga)==0 and not run.g.saga.ready(),"no delivery with empty hands"):return
	var first:=Well.PUMP if side else Well.RACK
	await water_site(run,first)
	if not run.ok(Well.phase(run.g.saga)==(2 if side else 1) and not run.g.saga.ready(),"one action cannot fill the skins"):return
	await run.reload_world84()
	await water_site(run,Well.RACK if side else Well.PUMP)
	if not run.ok(Well.phase(run.g.saga)==3 and not run.g.saga.ready(),"both actions still require a return to the pump"):return
	await run.take("memory-lun-well-path-"+str(side))
	await water_site(run,Well.PUMP)
	if not run.ok(Well.phase(run.g.saga)==7 and not run.g.saga.ready(),"full skins still need a destination"):return
	await run.reload_world84()
	await water_site(run,Well.PUMP)
	if not run.ok(Well.phase(run.g.saga)==7 and not run.g.saga.ready() and Well.recommended(run.g.saga)==side,"water saved, no reward for pumping twice"):return
	# Go against the smith's advice. His cover must not choose the recipient.
	var choice:=1-side
	var stop:=Well.RACK if choice else Well.SHADE
	await water_site(run,stop)
	if not run.ok(run.g.saga.ready() and run.g.saga.witness.history.get(Well.KEY)==[7,"city",choice],"recipient chosen on foot"):return
	if side==0:
		await run.press("saga_trace")
		await run.press("saga_close")
		await market84(run,side)
		await run.menu_action("guide_saga")
	await run.press("saga_pick2")
	if not run.ok(run.g.saga.receipt and run.g.saga.paid==85,"signed the supply"):return
	await run.press("saga_next")
	await run.press("saga_close")
	await run.reload_world84()
	await water_site(run,stop)
	if not run.ok(run.g.notice==Well.REPORT[choice] and run.g.saga.echo(85)==Well.REPORT[choice],"route remembered after return"):return
	var item:Dictionary=run.w.objs[stop]
	var shape:=hash(item.node.get_node("Station84").mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
	if not run.ok(item.title==Well.AFTER[choice] and item.get("packed84",-2)==choice and shape not in run.vertices84,"physical packed state after reload"):return
	run.vertices84.append(shape)
	await run.take("memory-lun-well-return-"+str(side))
	run.outcomes84.append(run.g.notice)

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
