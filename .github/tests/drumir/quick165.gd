extends "herb165.gd"

var optional165:=false

func extra165(side:int):
	if optional165:await super.extra165(side)

# Start with or without the evidence of the previous two chapters.
# Repeat the same tools for both versions of the clue.
func go():
	root.disable_3d=true
	root.size=Vector2i(915,412)
	scene=load("res://world.tscn")
	for j in 4:
		optional165=j>=2
		var side:=j%2
		save="user://hearth165_%d_%d.cfg"%[j,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","zoom","zoom","zoom","resume"]:await press(k)
		if not failed.is_empty():break
		for n in 165:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=165
		g.saga.witness.history[600]=[20,"dungeon",g.saga.answers[150]]
		if j>=2:g.saga.witness.history[652]=[10,"forge",1]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(16)+l.DOOR)
		await menu_action("guide_saga")
		for cmd in ["saga_play","saga_close"]:await press(cmd)
		await road(w.center(16)+l.DOOR,"First City gate","door16")
		if failed.is_empty():await sing165(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("QUICK165 ",count," checks ",taps," taps ",reloads," DR34 ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
