extends "formation81.gd"

var walked:=[]

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://statues81_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 79:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=79
		g.saga.witness.history[g.saga.witness.Clutch78.KEY]=[13,"dungeon",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(16)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await play79(side)
		await venue("exit")
		await venue("exit")
		var traveled:=length_m
		var start:Vector2=w.pos()
		var destination:Vector2=w.center(35)+Vector2(6,11)
		if ok(w.active and w.region(start)==16,"left the first city by the gate"):
			for n in range(1,9):
				await road(start.lerp(destination,n/9.),"Open World road segment "+str(n))
		await play80(side)
		if ok(length_m-traveled>740. and g.saga.traces.get(79)==side and l.region==35,"continuous route between the two cities"):
			walked.append(length_m-traveled)
		filming=true
		await play81(side)
		filming=false
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		if walked.size()!=2 or returns.size()!=2 or returns[0]==returns[1]:failed.append("two continuous routes with different outcomes")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless" and snapshots!=4:failed.append("four rendered frames")
	print("STATUES81 ",count," checks ",length_m," m ",walked," ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
