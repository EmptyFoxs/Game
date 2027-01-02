extends "fragment92.gd"

# One history per hammer, no new world entry between the temple and the forge.
func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://temple92_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 91:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=91
		g.saga.witness.history[Stamp.HAMMER]=[12,"forge",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(18)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await lesson91(side)
		if failed.is_empty():
			await venue("exit")
			ok(l.active and l.kind=="city" and l.region==18 and g.saga.paid==92,"walked from the temple into the same district")
		if failed.is_empty():
			await in_city92(side)
		if failed.is_empty():
			ok(g.saga.paid==93 and g.saga.current()==93 and Fragment.wanted(g.saga)==side and Fragment.sound(g.saga)==side,"both clues retained through the forge")
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(trays91.size()==2 and trays91[0]!=trays91[1],"both moulds")
		ok(joints92.size()==2 and joints92[0]!=joints92[1],"two support geometry outcomes")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==8,"eight rendered frames")
	print("TEMPLE92 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
