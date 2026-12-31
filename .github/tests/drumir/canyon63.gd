extends "fromgate34.gd"

# Start at the end of the forest sweep. Only the initial position is a
# fixture. The entrance, district save, return and eastbound walk use HUD.
func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	save="user://canyon63_%d.cfg"%Time.get_ticks_usec()
	await launch()
	for key in ["class0","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume","world_open"]:await press(key)
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	w.enter(Vector2(549.912,290.5825))
	await process_frame
	g.update_camera(2.)
	await road(w.center(10)+l.DOOR,"canyon63-west","door10")
	if ok(l.active and l.kind=="city" and l.region==10 and l.origin=="world","enter the district"):
		await take("canyon63-district")
		var p:Vector2=l._pos()
		await press("pause")
		await press("title")
		await retire()
		await launch()
		await press("continue")
		if ok(l.active and l.kind=="city" and l.region==10 and l.origin=="world" and l._pos().distance_to(p)<.1,"return inside the same district"):
			await venue("exit")
			if ok(w.active and w.pos().distance_to(w.center(10)+l.DOOR)<3.,"back through the same entrance"):
				for x in [565,585,602,616,637,660]:
					await road(Vector2(x,288.),"canyon63-east-"+str(x))
				ok(length_m>132. and crossings>=3 and worst<.45 and w.travel_target==null,"walk east over three seams")
	print("CANYON63 ",count," checks ",taps," taps ",length_m," m ",worst," max ",crossings," seams ",snapshots," frames ",failed.slice(0,5))
	await retire()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	quit(int(not failed.is_empty()))
