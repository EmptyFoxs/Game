extends "sand176.gd"

# Alternate votes across chapters. No new fixture or location after 174.
# Keep all six records through the last save on the outer beach.
func go():
	root.disable_3d=true
	root.size=Vector2i(915,412)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://quay176_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","zoom","zoom","zoom","resume"]:await press(k)
		if not failed.is_empty():break
		for n in 174:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=174
		g.saga.witness.history[688]=[21,"dungeon",side]
		g.saga.witness.history[689]=[21,"forge",1-side]
		g.saga.witness.history[692]=[21,"dungeon",side]
		g.saga.witness.history[693]=[21,"dungeon",side]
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
		if failed.is_empty():await star174(side)
		if failed.is_empty():
			var records:Dictionary=g.saga.witness.history
			for offset in 6:
				var key:=696+4*int(offset/2)+offset%2
				var choice:int=[side,side,1-side,1-side,side,1-side][offset]
				if not ok(records.has(key) and records[key][2]==choice,"independent clue after return "+str(key)):break
			ok(g.saga.current()==177 and g.saga.paid==177 and not g.saga.ready(),"Nata still needs the player in the tavern")
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("QUAY176 ",count," checks ",taps," taps ",reloads," DR34 ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))

func crew175(side:int):
	await super.crew175(1-side)

func sand176(side:int):
	await super.sand176(1-side)
