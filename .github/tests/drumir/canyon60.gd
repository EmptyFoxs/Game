extends "wide153.gd"
func take(_label:String):pass
func go():
	root.disable_3d=true
	root.size=Vector2i(915,412)
	save="user://canyon60_%d.cfg"%Time.get_ticks_usec()
	scene=load("res://world.tscn")
	await launch()
	for k in ["class1","next","next","enter"]:await press(k)
	for n in 157:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
	g.saga.paid=157
	g.saga._prepare()
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await press("world_open")
	w.enter(Vector2(447.6068,326.7216))
	await menu_action("guide_saga")
	for cmd in ["saga_play","saga_close"]:await press(cmd)
	var goal:Vector2=w.center(10)+l.DEPTH
	await road(goal,"direct route","depth10")
	if not failed.is_empty():
		print("OB ",w.pos()," ",w.blockers(w.pos(),4.5)," ",goal)
		for key in w.objs:
			if w.pos().distance_to(w.objs[key].pos)<7.:print(key," ",w.objs[key].pos)
	else:ok(l.active and l.region==10 and l.kind=="dungeon" and not g.saga.ready(),"arrive at the correct stair")
	await retire()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	print("CANYON60 ",count," ",failed.slice(0,2))
	quit(int(not failed.is_empty()))
