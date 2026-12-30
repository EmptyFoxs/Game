extends "clutch78.gd"

const Cradle=preload("res://saga/cradle83.gd")
var results83:=[]

func castle_work(side:int):
	await venue("forge")
	await venue("witness34")
	await press("saga_sign_rivet")
	if not ok(not g.saga.ready() and g.saga.witness.notice!="","no riveting with a closed hinge"):return
	await press("saga_sign_hinge")
	await press("saga_sign_shield" if side==0 else "saga_sign_window")
	await portable67()
	await venue("witness34")
	if not ok(g.saga.witness.progress.get(Cradle.FORGE)==3|(4*side),"retained chosen cover"):return
	await press("saga_sign_rivet")
	if not ok(g.saga.ready(),"cover installed"):return
	await press("saga_care" if side else "saga_watch")
	await press("saga_close")

func play83(side:int):
	await road(w.center(13)+Vector2(5.,11.),"Arha road")
	await road(w.center(13)+l.DOOR,"Arha gates","door13")
	if not ok(l.region==13 and l.kind=="city" and g.saga.current()==83,"walk to the Arha city"):return
	if side:
		await menu_action("guide_saga")
		await press("saga_trace")
		await press("saga_close")
		await castle_work(side)
		await venue("exit")
	await venue("dungeon")
	if not ok(not g.saga.ready() and l.sites.has(g.saga.fittings.PLACE),"a real first-floor cradle"):return
	var fit=g.saga.fittings
	fight_inside()
	if not failed.is_empty():return
	if side:
		await approach77(fit.PASS,true)
		await press("saga_fit_left")
		await press("saga_fit_wedge")
		if not ok(g.page=="" and not l.sites.has(fit.PASS) and not l.done("chest"),"a physically approached brace avoids opening the old chest"):return
	else:
		await approach77("chest")
		if not ok(l.done("chest") and not g.saga.ready(),"chest alone cannot extract the egg"):return
	await approach77(fit.PLACE,true)
	await press("saga_fit_pad")
	await press("saga_fit_frame" if side==0 else "saga_fit_felt")
	await press("saga_fit_lift")
	if not ok(not g.saga.ready() and fit.notice!="","wrong cradle rejected"):return
	await portable67()
	fit=g.saga.fittings
	await approach77(fit.PLACE,true)
	await press("saga_fit_felt" if side==0 else "saga_fit_frame")
	if not ok(fit.bundle(g.saga)[1]==(3+2*side),"matched base "+str(fit.bundle(g.saga))+" "+fit.notice+" "+str(Cradle.support_type(g.saga))):return
	await take("memory-lun-cradle-cave-"+str(side))
	await press("saga_fit_lift")
	if not ok(g.saga.ready() and fit.archive.get(Cradle.CORE)==side,"supported egg, different proven access paths "+str([g.saga.ready(),fit.archive,fit.work,fit.notice])):return
	await press("saga_close")
	await venue("exit")
	if side==0:
		await menu_action("guide_saga")
		await press("saga_trace")
		await press("saga_close")
		await castle_work(side)
	else:await venue("forge")
	await menu_action("guide_saga")
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==84,"signed egg delivery"):return
	await press("saga_next")
	await press("saga_close")
	await portable67()
	await revisit("witness34")
	if not ok(g.notice==Cradle.REPORT[side] and g.saga.echo(84)==Cradle.REPORT[side],"cover remembered independently of the testimony choice"):return
	await take("memory-lun-cradle-forge-"+str(side))
	results83.append(g.notice)

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://cradle83_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 83:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=83
		g.saga.witness.history[Clutch.KEY]=[13,"dungeon",side]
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
		await play83(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		if results83.size()!=2 or results83[0]==results83[1]:failed.append("different covers")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless" and snapshots!=4:failed.append("four rendered frames")
	print("CRADLE83 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
