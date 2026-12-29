extends "agate34.gd"

# Leave Zena's bench for the original rubbing in the same chapter.
# A previous implementation used the chapter number as a gesture owner.
func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	await before66(0)
	await venue(M66.BENCH)
	await hit("battle")
	await venue("landmark")
	await take("memory-lun-rubbing-footprint")
	await press("guide_saga")
	if ok(g.saga.plaza.here(g.saga) and not g.saga.ready(),"at landmark"):
		var a=g.saga.plaza
		await slide58(a.direction(66,0),true)
		ok(a.stages.get(66,0)==0,"cancel without move")
		await slide58((a.direction(66,0)+1)%4)
		ok(not a.problem.is_empty(),"off trail")
		await slide58(a.direction(66,0))
		ok(a.stages.get(66)==1,"a swipe must not operate the scales")
		await take("memory-lun-rubbing-sole")
	if failed.is_empty():
		await transfer66()
		ok(g.saga.plaza.stages.get(66)==1 and not g.saga.ready(),"restored one mark")
		await menu_action("guide_saga")
		for j in [1,2]:await slide58(g.saga.plaza.direction(66,j))
		ok(g.saga.ready() and not g.saga.plaza.stages.has(66),"follow footprints")
		await take("memory-lun-rubbing-marks")
		for n in [2,0,3,1]:await press("saga_pick"+str(n))
		ok(g.saga.receipt and g.saga.paid==67 and not g.saga.field.choice.has(66),"classic route earns exactly once")
		await take("memory-lun-rubbing-classic")
		await press("saga_next")
		ok(g.saga.current()==67,"Oksana next")
	await retire()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four shots")
	print("RUBBING34 ",count," checks ",taps," taps ",hands58," gestures ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
