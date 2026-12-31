extends "strand170.gd"

func go():
	root.disable_3d=true
	root.size=Vector2i(915,412)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://marks170_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","zoom","zoom","zoom","resume"]:await press(k)
		if not failed.is_empty():break
		for n in 170:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=170
		g.saga.witness.history[676]=[7,"city",side]
		g.saga.witness.history[677]=[7,"dungeon",1-side]
		g.saga.witness.history[600]=[20,"dungeon",g.saga.answers[150]]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(7)+Vector2(4,-15.5))
		await menu_action("guide_saga")
		for cmd in ["saga_play","saga_close"]:await press(cmd)
		await sea170(side)
		if failed.is_empty():
			var report:String=g.saga.echo(171)
			ok(Tide.AFTER[side] in report and Salt170.AFTER[1-side] in report,"Akimov recalls the sign and the rescue")
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("MARKS170 ",count," checks ",taps," taps ",reloads," DR34 ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
