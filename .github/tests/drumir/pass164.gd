extends "fromgate34.gd"

# A straight southwest bearing from gate 10 made the test stick oscillate
# between two collision discs. Check that the actual player can move away
# from that spot both ways, without muting obstacles or using fast travel.
func go():
	root.disable_3d=true
	root.size=Vector2i(915,412)
	scene=load("res://world.tscn")
	var start:=Vector2(523.4037,278.1677)
	for side in 2:
		save="user://pass164_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for cmd in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume","world_open"]:await press(cmd)
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		w.enter(start)
		await process_frame
		g.update_camera(2.)
		if not ok(w.valid(start) and w.pos().distance_to(start)<.05 and w.travel_target==null,"legal start in gap"):break
		if not ok(w.clear(start,start+Vector2.RIGHT*3.,.42) and w.clear(start,start-Vector2.RIGHT*3.,.42),"side passages"):break
		finger(true)
		for step in 32:
			steer(start+Vector2.RIGHT*(8. if side else -8.),false)
			advance()
		finger(false)
		if not ok(w.active and not w.sail() and w.travel_target==null and w.pos().distance_to(start)>3. and (w.pos().x>start.x)==bool(side),"leave rocks by stick "+str(w.pos())):break
		print("PASS164 ",side," reached ",w.pos())
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("PASS164 ",count," checks max step ",worst," failures ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
