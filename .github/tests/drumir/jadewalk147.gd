extends "prism147.gd"

# A single hero walks both sides of the siege, from the first seal up to
# the report in 148. No optional tackle is issued on this route.
func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		await route144(side)
		await play145(side)
		await venue("exit")
		await venue("companion")
		await press("guide_siege")
		await hold146(side)
		if not failed.is_empty():break
		if not ok(not g.saga.witness.history.has(g.saga.witness.Tackle.KEY),"no optional receipt"):break
		await menu_action("guide_saga")
		await press("saga_trace")
		await press("saga_close")
		await ray147(1-side,side)
		if not failed.is_empty():break
		var logbook=g.saga.witness.history
		ok(g.saga.current()==148 and g.saga.paid==148 and logbook.get(584)==[33,"city",side] and Price.result(g.saga)==1-side,"contract and order survive the garden")
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():ok(exhibited.size()==2 and exhibited[0]!=exhibited[1],"both temple outcomes")
	print("JADEWALK147 ",count," checks ",length_m," m ",reloads," DR34 ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
