extends "arch100.gd"

const Scouts=preload("res://saga/scouts101.gd")
var reports101:=[]

func mechanism101(side:int,trail:bool):
	if trail:
		await menu_action("guide_saga")
		await press("saga_trace")
		await press("saga_close")
	await venue("dungeon")
	fight_inside()
	var fit=g.saga.fittings
	if bool(side)==trail:
		await approach77("chest" if trail else "secret")
	else:
		await inside_walk(fit.PASS)
		await press("saga_fit_left")
		await press("saga_fit_wedge")
	await inside_walk(fit.PLACE)
	await press("saga_fit_free")
	if not ok(not g.saga.ready(),"the fixture requires inspection"):return
	await press("saga_fit_inspect")
	await portable67()
	fit=g.saga.fittings
	await inside_walk(fit.PLACE)
	var choices:=["saga_fit_low","saga_fit_high"]
	await press(choices[1-side])
	await press("saga_fit_free")
	if not ok(not g.saga.ready(),"wrong support or bell refused"):return
	await press(choices[side])
	await press("saga_fit_free")
	var slot:int=Scouts.BELLS if trail else Scouts.CORE
	if not ok(g.saga.ready() and fit.archive.has(slot),"distinct fitting solved through the public controls"):return
	if trail:await press("saga_watch" if side else "saga_care")
	else:await take("memory-lun-scouts-work-"+str(side))
	await press("saga_close")
	await inside_walk("exit")

func play101(side:int):
	await road(w.center(30)+Vector2(6,11),"Small Citadel road")
	await road(w.center(30)+l.DOOR,"Small Citadel gate","door30")
	if side==1:await mechanism101(side,true)
	await mechanism101(side,false)
	if side==0:await mechanism101(side,true)
	await menu_action("guide_saga")
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	if not ok(g.saga.current()==102 and g.saga.traces.get(101)==side,"released scouts and signed the signal"):return
	await portable67()
	if not ok(g.saga.echo(102)==Scouts.HUSH[side],"the next chapter remembers the escaped scout"):return
	await venue("dungeon")
	fight_inside()
	if not ok(l.sites.has(g.saga.fittings.MARK),"an altered fixture remains in the dungeon"):return
	await take("memory-lun-scouts-return-"+str(side))
	reports101.append(g.saga.echo(102))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://scouts101_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 101:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=101
		g.saga.witness.history[Arch.KEY]=[17,"dungeon",side]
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
		await play101(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(reports101.size()==2 and reports101[0]!=reports101[1],"two lasting scout reports")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four rendered frames")
	print("SCOUTS101 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
