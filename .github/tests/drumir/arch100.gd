extends "heart89.gd"

const Arch=preload("res://saga/arch100.gd")
var arch_reports:=[]

func observe100(index:int):
	var key:String=Arch.SITES[index]
	for attempt in 8:
		fight_inside()
		await menu_action("guide_walk:"+key)
		if not failed.is_empty():return
		for tick in 1600:
			if l.danger() or g.page!="" or (l.target=="" and l.trail.is_empty()):break
			frame_inside()
		if Arch.mask(g.saga)&(1<<index):break
	ok(g.page=="" and l.near(key) and bool(Arch.mask(g.saga)&(1<<index)),"walked to "+key)

func reflections100(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("landmark")
	await press("guide_saga")
	await press("saga_plaza_arch")
	if not ok(not g.saga.ready(),"both views must be visited"):return
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await revisit(Arch.VIEWS[side])
	await portable67()
	await revisit(Arch.VIEWS[1-side])
	await venue("landmark")
	await press("guide_saga")
	await press("saga_plaza_arch")
	if not ok(g.saga.ready() and Arch.views_found(g.saga)==3,"two physical observations explain the reflection"):return
	await press("saga_care" if side==0 else "saga_watch")
	await press("saga_close")
	if g.page=="district":await press("guide_back")

func join100(side:int):
	await road(w.center(17)+Vector2(6,11),"Rainbow Bridge road")
	await road(w.center(17)+l.DOOR,"Rainbow Bridge gate","door17")
	await reflections100(side)
	await venue("dungeon")
	if not ok(l.level==0 and l.kind=="dungeon" and l.sites.has_all(Arch.SITES) and not g.saga.ready(),"both puzzle stages on the first level"):return
	if not ok(l.sites[Arch.SITES[0]].pos.distance_to(l.sites[Arch.SITES[1]].pos)>3.,"two different dungeon spots"):return
	await inside_walk("witness34")
	await press("saga_sign_clamp")
	if not ok(not g.saga.ready() and g.saga.witness.notice!="","cannot substitute a guess for observation"):return
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await observe100(side)
	await portable67()
	await observe100(1-side)
	await inside_walk("witness34")
	await take("memory-lun-arch-work-"+str(side))
	await press("saga_sign_"+["stay","clamp"][side])
	if not ok(not g.saga.ready(),"wrong support rejected"):return
	await press("saga_sign_"+["clamp","stay"][side])
	if not ok(g.saga.ready() and g.saga.witness.history.get(Arch.KEY)==[17,"dungeon",side],"actual physical assembly"):return
	await press("saga_pick0")
	await press("saga_pick"+str(side))
	await press("saga_next")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	if not ok(g.saga.current()==101 and g.saga.deeds.get(100)==side and g.saga.traces.get(100)==side,"book progresses with separate deed"):return
	await portable67()
	await revisit(Arch.SITES[side])
	if not ok(g.notice==Arch.REPORT[side] and g.saga.echo(101)==Arch.REPORT[side],"lasting physical assembly and recorded memory"):return
	arch_reports.append(g.notice)
	await take("memory-lun-arch-return-"+str(side))
	await inside_walk("exit")
	await revisit(Arch.VIEWS[side])
	ok(g.notice==Arch.VIEWS_REPORT[side],"street notice survives the chapter")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://arch100_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 100:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=100
		g.saga.witness.history[g.saga.witness.Span99.BOLT]=[17,"forge",side]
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
		await join100(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(arch_reports.size()==2 and arch_reports[0]!=arch_reports[1],"two bridge assembly results")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four frames")
	print("ARCH100 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
