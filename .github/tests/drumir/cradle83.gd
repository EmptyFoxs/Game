extends "clutch78.gd"

const Cradle=preload("res://saga/cradle83.gd")
var results83:=[]

func play83(side:int):
	await route83(self,side)

static func castle_work(run,side:int):
	await run.venue("forge")
	await run.venue("witness34")
	await run.press("saga_sign_rivet")
	if not run.ok(not run.g.saga.ready() and run.g.saga.witness.notice!="","no riveting with a closed hinge"):return
	await run.press("saga_sign_hinge")
	await run.press("saga_sign_shield" if side==0 else "saga_sign_window")
	await run.portable67()
	await run.venue("witness34")
	if not run.ok(run.g.saga.witness.progress.get(Cradle.FORGE)==3|(4*side),"retained chosen cover"):return
	await run.press("saga_sign_rivet")
	if not run.ok(run.g.saga.ready(),"cover installed"):return
	await run.press("saga_care" if side else "saga_watch")
	await run.press("saga_close")

static func route83(run,side:int):
	await run.road(run.w.center(13)+Vector2(5.,11.),"Arha road")
	await run.road(run.w.center(13)+run.l.DOOR,"Arha gates","door13")
	if not run.ok(run.l.region==13 and run.l.kind=="city" and run.g.saga.current()==83,"walk to the Arha city"):return
	if side:
		await run.menu_action("guide_saga")
		await run.press("saga_trace")
		await run.press("saga_close")
		await castle_work(run,side)
		await run.venue("exit")
	await run.venue("dungeon")
	if not run.ok(not run.g.saga.ready() and run.l.sites.has(run.g.saga.fittings.PLACE),"a real first-floor cradle"):return
	var fit=run.g.saga.fittings
	run.fight_inside()
	if not run.failed.is_empty():return
	if side:
		var chest_open:bool=run.l.done("chest")
		await run.approach77(fit.PASS,true)
		await run.press("saga_fit_left")
		await run.press("saga_fit_wedge")
		if not run.ok(run.g.page=="" and not run.l.sites.has(fit.PASS) and run.l.done("chest")==chest_open and fit.bundle(run.g.saga)[0]==3,"a physically approached brace avoids opening the old chest"):return
	else:
		await run.approach77("chest")
		if not run.ok(run.l.done("chest") and not run.g.saga.ready(),"chest alone cannot extract the egg"):return
	await run.approach77(fit.PLACE,true)
	await run.press("saga_fit_pad")
	await run.press("saga_fit_frame" if side==0 else "saga_fit_felt")
	await run.press("saga_fit_lift")
	if not run.ok(not run.g.saga.ready() and fit.notice!="","wrong cradle rejected"):return
	await run.portable67()
	fit=run.g.saga.fittings
	await run.approach77(fit.PLACE,true)
	await run.press("saga_fit_felt" if side==0 else "saga_fit_frame")
	if not run.ok(fit.bundle(run.g.saga)[1]==(3+2*side),"matched base "+str(fit.bundle(run.g.saga))+" "+fit.notice+" "+str(Cradle.support_type(run.g.saga))):return
	await run.take("memory-lun-cradle-cave-"+str(side))
	await run.press("saga_fit_lift")
	if not run.ok(run.g.page=="" and not run.g.saga.ready() and run.l.saga_site()==Cradle.PORTER,"carrying is not delivery"):return
	if not side:await run.approach77(Cradle.WINCH)
	await run.portable67()
	fit=run.g.saga.fittings
	if not run.ok(Cradle.carrying(fit,run.g.saga)==2-side and not run.g.saga.ready(),"load survives import"):return
	# Delivery removes both temporary stations. Check the actual approach
	# against the position before handing the load over.
	var at:Vector2=run.l.sites[Cradle.PORTER].pos
	await run.menu_action("guide_walk:"+Cradle.PORTER)
	for step in 1600:
		if run.g.page!="" or run.l.danger():break
		run.frame_inside()
	if not run.ok(run.g.page=="saga" and run.l._pos().distance_to(at)<2.18 and run.l.clear_path(run.l._pos(),at,.01) and not run.l.sites.has(Cradle.PORTER) and not run.l.sites.has(Cradle.WINCH),"hand to Durin at the exit"):return
	if not run.ok(run.g.saga.ready() and fit.archive.get(Cradle.CORE)==side+2*(1-side),"supported egg, different proven access paths "+str([run.g.saga.ready(),fit.archive,fit.work,fit.notice])):return
	await run.press("saga_close")
	await run.venue("exit")
	if side==0:
		await run.menu_action("guide_saga")
		await run.press("saga_trace")
		await run.press("saga_close")
		await castle_work(run,side)
	else:await run.venue("forge")
	await run.menu_action("guide_saga")
	await run.press("saga_pick0")
	if not run.ok(run.g.saga.receipt and run.g.saga.paid==84,"signed egg delivery"):return
	await run.press("saga_next")
	await run.press("saga_close")
	await run.portable67()
	await run.revisit("witness34")
	if not run.ok(run.g.notice==Cradle.REPORT[side] and run.g.saga.echo(84)==Cradle.REPORT[side],"cover remembered independently of the testimony choice"):return
	await run.take("memory-lun-cradle-forge-"+str(side))
	run.results83.append(run.g.notice)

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
