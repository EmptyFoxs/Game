extends "bell88.gd"

const Heart=preload("res://saga/heart89.gd")
var heart_reports:=[]

func observe89(index:int):
	var key:String=Heart.SITES[index]
	for attempt in 8:
		fight_inside()
		await menu_action("guide_walk:"+key)
		if not failed.is_empty():return
		for tick in 1600:
			if l.danger() or g.page!="" or (l.target=="" and l.trail.is_empty()):break
			frame_inside()
		if Heart.hints(g.saga)&(1<<index):break
	ok(g.page=="" and l.near(key) and bool(Heart.hints(g.saga)&(1<<index)),"walked to "+key)

func inspect_cloth89(key:String,side:int,after:=false):
	await menu_action("guide_walk:"+key)
	if not failed.is_empty():return
	for tick in 1500:
		if g.page!="" or (l.target=="" and l.trail.is_empty()):break
		frame_inside()
	ok(g.page=="" and l.near(key) and (g.notice==Heart.CLOTH_REPORT[side] if after else bool(Heart.thread(g.saga.witness)&(1<<side))),"cloth at "+key)

func cloth89(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	if not ok(l.sites.has_all(Heart.CLOTH_SITES),"two cloth clues at different sites"):return
	await inspect_cloth89(Heart.CLOTH_SITES[side],side)
	await portable67()
	await inspect_cloth89(Heart.CLOTH_SITES[1-side],1-side)
	await venue("landmark")
	await press("guide_saga")
	await press("saga_plaza_line")
	if not ok(g.saga.ready(),"read two pieces at the landmark"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	if g.page=="district":await press("guide_back")

func join89(side:int):
	await road(w.center(10)+Vector2(6,11),"Heart road")
	await road(w.center(10)+l.DOOR,"Heart gates","door10")
	await cloth89(side)
	await venue("dungeon")
	if not ok(l.level==0 and l.kind=="dungeon" and l.sites.has_all(Heart.SITES) and not g.saga.ready(),"both puzzle stages on the first level"):return
	if not ok(l.sites[Heart.SITES[0]].pos.distance_to(l.sites[Heart.SITES[1]].pos)>3.,"two different dungeon spots"):return
	await inside_walk("witness34")
	await press("saga_sign_strut")
	if not ok(not g.saga.ready() and g.saga.witness.notice!="","cannot substitute a guess for observation"):return
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await observe89(side)
	await portable67()
	await observe89(1-side)
	await inside_walk("witness34")
	await take("memory-lun-heart-work-"+str(side))
	await press("saga_sign_"+["rod","strut"][side])
	if not ok(not g.saga.ready(),"wrong support rejected"):return
	await press("saga_sign_"+["strut","rod"][side])
	if not ok(g.saga.ready() and g.saga.witness.history.get(Heart.KEY)==[10,"dungeon",side],"actual physical assembly"):return
	await press("saga_pick0")
	await press("saga_pick"+str(side))
	await press("saga_next")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	if not ok(g.saga.current()==90 and g.saga.deeds.get(89)==side and g.saga.traces.get(89)==side,"book progresses with separate deed"):return
	await portable67()
	await revisit("witness34")
	if not ok(g.notice==Heart.REPORT[side] and g.saga.echo(90)==Heart.REPORT[side],"lasting physical assembly and recorded memory"):return
	heart_reports.append(g.notice)
	await take("memory-lun-heart-return-"+str(side))
	await inside_walk("exit")
	await inspect_cloth89(Heart.CLOTH_SITES[side],side,true)

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://heart89_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 89:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=89
		g.saga.witness.history[Bell.KEY]=[3,"temple",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(10)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await join89(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(heart_reports.size()==2 and heart_reports[0]!=heart_reports[1],"two temple assembly results")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four frames")
	print("HEART89 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
