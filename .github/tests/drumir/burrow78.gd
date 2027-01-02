extends "clutch78.gd"

const Fit=preload("res://saga/fittings34.gd")
const Burrow=Fit.Burrow

func arha_snapshot()->Array:
	return super.arha_snapshot()+[g.saga.fittings.work.duplicate(true),g.saga.fittings.archive.duplicate(),g.saga.main_count]

func portable67():
	await transfer_arha()

func trace_arha(id:int,side:int):
	if not failed.is_empty():return
	var before:Vector2=l._pos()
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	var scent:=id==77
	var event:="secret" if scent else "chest"
	var key:=Burrow.SCENT if scent else Burrow.SHELL
	if not ok(l.saga_site()==event and l._pos().distance_to(before)<.1 and not w.travel_target,"manual route to "+event):return
	if not scent and side:
		await approach77(Burrow.HIDE)
		if not ok(g.saga.fittings.bundle(g.saga)[2]==1,"collect moss before the chest"):return
	if int(scent)==side:
		await approach77(Fit.PASS,true)
		await press("saga_fit_left")
		await press("saga_fit_wedge")
		if not ok(not l.done(event) and not l.sites.has(Fit.PASS),"unpaid detour"):return
	else:await crossing_inside(event)
	if not ok(not g.saga.ready() and l.saga_site()==Fit.PLACE,"no credit from opening"):return
	await approach77(Fit.PLACE)
	await transfer_arha()
	if not failed.is_empty():return
	var second:=Burrow.EDGE if scent else Burrow.PAW
	if not ok(l.saga_site()==second and g.saga.fittings.bundle(g.saga)[1]==8,"restore the scent or shell"):return
	await approach77(Fit.PLACE)
	if not ok(not g.saga.ready() and l.saga_site()==second,"no second credit from the same stone"):return
	await approach77(second)
	await take("memory-lun-arha-trail-%d-%d"%[id,side])
	if scent or not side:
		if not ok(l.saga_site()==Burrow.HIDE,"shelter at the entrance"):return
		await approach77(Burrow.HIDE)
	await transfer_arha()
	if not failed.is_empty():return
	if not ok(l.saga_site()==Fit.PLACE and not g.saga.ready(),"finish in person"):return
	await menu_action("guide_walk:"+Fit.PLACE)
	for step in 1600:
		if g.page!="" or l.danger():break
		frame_inside()
	if not ok(g.page=="saga" and g.saga.ready() and not l.sites.has(Burrow.HIDE) and g.saga.paid==id,"trace complete without payment"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	if not ok(g.saga.decision==side and g.saga.fittings.archive.has(key),"independent decision at "+str(id)):return

func trail77(side:int):
	await road(w.center(13)+Vector2(-1,14),"Arha cave approach")
	await road(w.center(13)+l.DEPTH,"Arha entrance","depth13")
	if not failed.is_empty():return
	await approach77(Survey.SAMPLE_KEYS[side])
	await trace_arha(77,1-side)
	if not failed.is_empty():return
	if not ok(Survey.progress(g.saga)==1<<side,"keep fossil during the trail"):return
	await approach77(Survey.SAMPLE_KEYS[1-side])
	await approach77(Survey.SCREEN_KEYS[side],true)
	for cmd in ["saga_pick0","saga_next","saga_close"]:await press(cmd)
	await transfer_arha()
	if not failed.is_empty():return
	var money:int=g.town.data.silver
	await approach77(Fit.MARK)
	if not ok(g.notice==Burrow.REPORT[0][1-side] and g.saga.witness.history.get(Survey.KEY)==[13,"dungeon",side] and money==g.town.data.silver and g.saga.paid==78,"separate screen, scent and reward"):return
	await trace_arha(78,side)
	if not failed.is_empty():return
	await play78(side)
	if not failed.is_empty():return
	if not ok(g.saga.traces.get(78)==side and g.saga.traces.get(77)==1-side and g.saga.paid==79,"both reports reach the market"):return
	print("BURROW78 ",side," ",reloads," DR34 ",local_steps," steps ",taps," taps")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://burrow78_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 77:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=77
		g.saga.witness.history[Mirror.KEY]=[13,"dungeon",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(13)+Vector2(-10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await trail77(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		if nest_reports.size()!=2 or nest_reports[0]==nest_reports[1]:failed.append("two different memories")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless" and snapshots!=8:failed.append("eight rendered frames")
	print("BURROW78 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
