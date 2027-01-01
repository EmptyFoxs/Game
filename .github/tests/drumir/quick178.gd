extends "ray178.gd"

# Seed the chapter, then use the normal gate, town controls and saves.
func go():
	root.disable_3d=true
	root.size=Vector2i(915,412)
	scene=load("res://world.tscn")
	# Each signal with the tightened rim, counterweight and neither.
	for variant in 6:
		var side:int=variant%2
		var bench:int=[0,1,1,0,-1,-1][variant]
		save="user://ray178_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","zoom","zoom","zoom","resume"]:await press(k)
		if not failed.is_empty():break
		for n in 178:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=178
		g.saga.witness.history[688]=[21,"dungeon",side]
		g.saga.witness.history[689]=[21,"forge",1-side]
		g.saga.witness.history[704]=[21,"city",side]
		g.saga.witness.history[705]=[21,"city",1-side]
		g.saga.witness.history[700]=[21,"city",side]
		g.saga.witness.history[701]=[21,"dungeon",side]
		g.saga.witness.history[600]=[20,"dungeon",g.saga.answers[150]]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(21)+Vector2(2,3))
		await menu_action("guide_saga")
		for cmd in ["saga_play","saga_close"]:await press(cmd)
		await road(w.center(21)+l.DOOR,"Foamy Pier gate","door21")
		if failed.is_empty():await signal178(side,bench)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("QUICK178 ",count," checks ",taps," taps ",reloads," DR34 ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
