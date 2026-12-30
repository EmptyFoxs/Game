extends "jade143.gd"

# Only the pre-142 history and the first approach are seeded. Walk both
# routes from the temple to the Jade residence with a mid-road restart.

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://linked143_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Circuit.ID:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Circuit.ID
		g.saga._prepare()
		g.saga.witness.history[g.saga.witness.Crutch.KEY]=[18,"house",0]
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(18)+Vector2(8,-10))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await route142(side)
		if not failed.is_empty():break
		await inside_walk("exit")
		await venue("exit")
		if not ok(w.active and not l.active,"leave First Temple through its gate"):break
		var start:Vector2=w.pos()
		await menu_action("guide_saga")
		await press("saga_close")
		if not ok(start.distance_to(w.pos())<.2,"journal cannot move the hero"):break
		await road(w.center(18)+Vector2(0,3),"market")
		await road(w.center(18)+Vector2(1,17),"temple square")
		await road(Vector2(433,-57),"road checkpoint")
		if not failed.is_empty():break
		await reload_world84()
		if not ok(g.saga.current()==143 and g.saga.witness.history.get(Circuit.CORE)==[18,"dungeon",side],"glove after the journey"):break
		await road(w.center(33)+Vector2(1,-17),"jade approach")
		await road(w.center(33)+Vector2(0,-3),"jade square")
		await road(w.center(33)+l.DOOR,"jade gate","door33")
		if not failed.is_empty():break
		await play143(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("LINKED143 ",count," checks ",length_m," m ",reloads," restores ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
