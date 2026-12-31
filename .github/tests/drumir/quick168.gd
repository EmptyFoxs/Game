extends "kitchen168.gd"

# Seed the chapter, then use the normal gate, town controls and saves.
func go():
	root.disable_3d=true
	root.size=Vector2i(915,412)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://kitchen168_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","zoom","zoom","zoom","resume"]:await press(k)
		if not failed.is_empty():break
		for n in 168:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=168
		g.saga.witness.history[664]=[16,"city",side]
		g.saga.witness.history[665]=[16,"cellar",side]
		g.saga.witness.history[668]=[16,"dungeon",side]
		g.saga.witness.history[669]=[16,"dungeon",1-side]
		g.saga.witness.history[600]=[20,"dungeon",g.saga.answers[150]]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(16)+Vector2(2,3))
		await menu_action("guide_saga")
		for cmd in ["saga_play","saga_close"]:await press(cmd)
		await road(w.center(16)+l.DOOR,"First City gate","door16")
		if failed.is_empty():await cook168(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("QUICK168 ",count," checks ",taps," taps ",reloads," DR34 ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
