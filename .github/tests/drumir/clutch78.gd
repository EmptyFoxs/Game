extends "bagh77.gd"

const Clutch=preload("res://saga/clutch78.gd")
var nest_reports:=[]

func play78(side:int):
	if not failed.is_empty():return
	if not ok(l.active and l.region==13 and l.level==0 and g.saga.current()==78,"continue from Bagheera's screen into the lower floors"):return
	for floor_id in 3:
		await down78()
		if not ok(l.level==floor_id+1 and not l.sites.has(Clutch.SITE),"connected ordinary floors"):return
	var old_pos:Vector2=l._pos()
	await crossing_inside("boss")
	if not failed.is_empty():return
	if not ok(old_pos.distance_to(l._pos())>1. and l.done("boss") and not g.saga.ready() and l.sites.has(Clutch.SITE),"fight through the input before approaching the eggs"):return
	if not ok(g.saga.witness.progress.has(Clutch.KEY) and l.saga_site()==Clutch.SITE,"egg clue after the fight"):return
	await take("memory-lun-arha-nest-clear-"+str(side))
	await portable67()
	if not ok(l.done("boss") and l.sites[Clutch.SITE].title==Clutch.TITLE[side],"checkpoint retains the cleared keeper and previous choice"):return
	await approach77(Clutch.SITE,true)
	if not ok(g.saga.ready() and g.saga.witness.history.get(Clutch.KEY)==[13,"dungeon",side],"prepared eggs counted"):return
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==79,"receipt"):return
	await press("saga_next")
	await press("saga_close")
	await portable67()
	await approach77(Clutch.SITE)
	if not ok(g.notice==Clutch.NOTE[side] and g.saga.echo(79)==Clutch.NOTE[side] and l.sites[Clutch.SITE].title==Clutch.AFTER[side],"different packed eggs and story after returning"):return
	await take("memory-lun-arha-nest-packed-"+str(side))
	nest_reports.append(g.notice)

func down78():
	if not failed.is_empty():return
	var floor_id:int=l.level
	for n in 8:
		fight_inside()
		if not failed.is_empty():return
		await menu_action("guide_walk:down")
		if not failed.is_empty():return
		for i in 2300:
			if l.level!=floor_id or l.danger() or (l.trail.is_empty() and l.target==""):break
			frame_inside()
		if l.level!=floor_id:return
	ok(false,"walked to the stairs")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://clutch78_%d_%d.cfg"%[side,Time.get_ticks_usec()]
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
		await play77(side)
		await play78(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		if nest_reports.size()!=2 or nest_reports[0]==nest_reports[1]:failed.append("two different memories")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless" and snapshots!=8:failed.append("eight rendered frames")
	print("CLUTCH78 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
