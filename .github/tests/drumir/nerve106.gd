extends "voice105.gd"

const Nerve=preload("res://saga/nerve106.gd")
var results106:=[]

func fight106(side:int):
	var at:=Nerve.anchor(w,side)
	if not ok(w.region(at)==30 and at.distance_to(Nerve.anchor(w,1-side))>24.,"separate Citadel approaches"):return
	var group:String=w.packs._quest_key(at)
	g.emit_event("kill",30,"guard")
	if not ok(g.saga.count==0 and not g.saga.ready(),"unrelated combat cannot advance the lookout"):return
	await road(at,"Citadel patrol "+str(side))
	var peak:=0
	for i in 1600:
		if g.saga.ready() or not failed.is_empty():break
		var direction:=Vector2.ZERO
		var nearest:=INF
		var living:=0
		for f in g.foes:
			if f.dead or not f.has("pack") or f.pack.group!=group:continue
			living+=1
			var gap:Vector2=g.xz(f.node.position)-w.pos()
			if gap.length()<nearest:
				direction=gap
				nearest=gap.length()
		peak=maxi(peak,living)
		if nearest<8. and i%6==0 and g.state in ["idle","run"]:_attack(0,direction)
		if nearest<4.9 and g.powder_cd<=0.:_attack(5,direction)
		if nearest<7. and g.ghost==null and g.cooldown[3]<=0. and g.history.size()>2 and i%26==0:_attack(3,direction)
		recover()
		advance()
		if i%30==0:await process_frame
	if not ok(peak==g.saga.needed() and g.saga.ready(),"the route guard is defeated"):return
	for i in 35:advance()
	await take("memory-lun-nerve-road-"+str(side))
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")

func work106(side:int):
	if side:await road(w.center(30)+Vector2(-18,26),"West wall to southern road")
	await road(w.center(30)+Vector2(6,11),"Citadel road")
	await road(w.center(30)+l.DOOR,"Citadel gate","door30")
	await venue("dungeon")
	fight_inside()
	if not ok(l.region==30 and l.level==0 and l.kind=="dungeon","entered the first level through the city"):return
	var fit=g.saga.fittings
	if side:
		await approach77("chest")
	else:
		await inside_walk(fit.PASS)
		await press("saga_fit_left")
		await press("saga_fit_wedge")
	await inside_walk(fit.PLACE)
	await press("saga_fit_seat")
	if not ok(not g.saga.ready(),"the insert needs an inspection"):return
	await press("saga_fit_inspect")
	await take("memory-lun-nerve-work-"+str(side))
	await portable67()
	fit=g.saga.fittings
	await inside_walk(fit.PLACE)
	var controls:=["saga_fit_strap","saga_fit_pleat"]
	await press(controls[1-side])
	await press("saga_fit_seat")
	if not ok(not g.saga.ready() and fit.notice!="","the wrong seam leaves a poor fit"):return
	await press(controls[side])
	await press("saga_fit_seat")
	if not ok(g.saga.ready() and fit.archive.has(Nerve.MASK),"mask fit accepted"):return
	await press("saga_care" if side==0 else "saga_watch")
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	if not ok(g.saga.current()==107 and g.saga.traces.get(106)==side,"mask and combat are recorded"):return
	await inside_walk("exit")
	await venue("dungeon")
	await portable67()
	fit=g.saga.fittings
	if not ok(l.sites.has(fit.MARK) and l.sites[fit.MARK].ticket==Nerve.MASK and g.saga.echo(107)==Nerve.END[side]+" "+Nerve.TRACE[side],"mask fit and next chapter survive revisit"):return
	await take("memory-lun-nerve-return-"+str(side))
	results106.append(g.saga.echo(107))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://nerve106_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 106:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=106
		g.saga.traces[105]=side
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(30)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await fight106(side)
		await work106(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(results106.size()==2 and results106[0]!=results106[1],"the two routes lead to different reports")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==6,"six rendered frames")
	print("NERVE106 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
