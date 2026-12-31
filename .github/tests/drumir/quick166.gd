extends "beat166.gd"

# Cross the two searches with each decision in the cellar. Also prove
# both are accessible if the hero ignores the optional drain completely.
var drain166:=-1

func extra166(_side:int):
	if drain166>=0:await super.extra166(drain166)

# Seed the chapter, then use the normal gate, town controls and saves.
func go():
	root.disable_3d=true
	root.size=Vector2i(915,412)
	scene=load("res://world.tscn")
	for j in 6:
		drain166=(j/2)-1
		var side:int=j%2
		save="user://choir166_%d_%d.cfg"%[j,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","zoom","zoom","zoom","resume"]:await press(k)
		if not failed.is_empty():break
		for n in 166:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=166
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
		if failed.is_empty():await tune166(side)
		if failed.is_empty():
			var proof=g.saga.witness.history.get(665)
			ok(proof==([16,"cellar",drain166] if drain166>=0 else null),"independent cellar memory "+str(proof))
			ok(g.saga.echo(167).begins_with(Choir166.AFTER[side]),"Ruata remembers how the rescue began")
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("QUICK166 ",count," checks ",taps," taps ",reloads," DR34 ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
