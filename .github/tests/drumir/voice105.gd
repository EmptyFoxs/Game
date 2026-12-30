extends "pipes104.gd"

const Voice=preload("res://saga/voice105.gd")
var vessel_results:=[]

func inspect_vessel():
	await menu_action("guide_walk:witness34")
	for i in 1500:
		if g.page!="" or (l.trail.is_empty() and l.target==""):break
		frame_inside()
	ok(g.page=="saga" and l.near("witness34"),"opened the glass at its actual location")

func finish105(side:int,temple:bool):
	if temple:
		await menu_action("guide_saga")
		await press("saga_trace")
		await press("saga_close")
		await venue("temple")
	await inspect_vessel()
	var comparisons:=["saga_sign_short","saga_sign_long"] if temple else ["saga_sign_compare","saga_sign_compare"]
	await press(comparisons[side])
	if not ok(not g.saga.ready(),"both threads are needed"):return
	var threads:=["saga_sign_left","saga_sign_right"]
	await press(threads[side])
	await portable67()
	await inspect_vessel()
	await press(threads[1-side])
	if temple:
		await press(comparisons[1-side])
		if not ok(not g.saga.ready(),"the overlapping echo stays in the vessel"):return
	await take("memory-lun-voice-"+("temple-" if temple else "glass-")+str(side))
	await press(comparisons[side])
	if not ok(g.saga.ready(),"the selected voice is distinguished without audio"):return
	if temple:await press("saga_care" if side==0 else "saga_watch")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	if temple:await venue("exit")

func play105(side:int):
	await road(w.center(30)+Vector2(6,11),"Citadel road")
	await road(w.center(30)+l.DOOR,"Citadel gate","door30")
	if side:await finish105(side,true)
	await finish105(side,false)
	if not side:await finish105(side,true)
	await menu_action("guide_saga")
	await press("saga_pick"+str(side))
	await press("saga_next")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await portable67()
	if not ok(g.saga.current()==106 and g.saga.answers[105]==side and g.saga.traces.get(105)==side,"kept two distinct decisions"):return
	await revisit("witness34")
	if not ok(g.notice==Voice.AFTER[side],"the glass shows the chosen outcome"):return
	await venue("temple")
	await revisit("witness34")
	if not ok(g.notice==Voice.TRACE[side] and g.saga.echo(106)==Voice.AFTER[side]+" "+Voice.TRACE[side],"return and later voices are correctly connected"):return
	vessel_results.append(g.notice)
	await take("memory-lun-voice-return-"+str(side))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://voice105_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 105:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=105
		g.saga.traces[104]=side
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
		await play105(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(vessel_results.size()==2 and vessel_results[0]!=vessel_results[1],"distinct temple returns")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==6,"six rendered frames")
	print("VOICE105 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
