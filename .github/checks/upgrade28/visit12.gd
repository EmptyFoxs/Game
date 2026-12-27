extends "return11.gd"

# Walk back to the two women with work left at home, in the pack and
# at the landing. Wait for the HUD to rebuild before pressing the stick.
func visit_family(dest:int):
	steer(HOME+PORCH)
	trail(true)
	steer(a.POINTS[v.site(a)]+Vector2(1.55,.65))
	await talk()
	if not failures.is_empty():return
	for i in 4:await press("wander28_kin_next")
	var fam=v.family._family(a)
	verify(fam.beat==4 and fam.parcel==dest and v.fourth.state==dest,"expected parcel after walking")
	fam.set_process(false)
	for i in 68:fam._process(1./60.)
	verify((fam.mother().salute>.9)==(dest==1),"kept at home")
	verify((fam.get_node("Stesha").look<-.67)==(dest==3),"look downriver")
	print("VISIT12 ",v.ending," ",dest," ",v._dialogue(a)[1],"  steps ",steps)
	fam.set_process(true)
	await press("wander28_back")
	await wake(false)
	await process_frame
	await process_frame
	verify(v.fourth.state==dest,"saved")
	steer(Vector2(-16,8))
	trail()

func route12(mark:int,carry:bool):
	root.size=Vector2i(1280,720)
	on_bank=false
	await trip(mark,mark)
	if not failures.is_empty():return
	steer(Vector2(-16,8))
	trail()
	steer(HOME)
	steer(HOME+(Vector2(-1.30,-.74) if mark==1 else Vector2(1.28,-1.15)))
	await inspect_room(Site.BENCH if mark==1 else Site.KILN)
	if not failures.is_empty():return
	for op in (["left","right","right","left"] if mark==1 else ["west","outer","outer"]):
		await press(CRAFT+op)
	await press(CRAFT+("carry" if carry else "home"))
	await press(CRAFT+"confirm")
	await press("wander28_back")
	steer(HOME)
	await visit_family(2 if carry else 1)
	if not failures.is_empty():return
	if carry:
		walk_to_dock()
		await repair(mark)
		await berth()
		await press(DOCK+"deliver")
		await press("wander28_back")
		await wake(false)
		await process_frame
		await process_frame
		for n in range(Pier.WAY.size()-2,-1,-1):steer(Pier.WAY[n])
		await visit_family(3)
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func run():
	for mark in [1,2]:
		for carry in [true,false]:
			await route12(mark,carry)
			if not failures.is_empty():break
		if not failures.is_empty():break
	terrain.free()
	print("VISIT12 ",checks," checks ",failures.size()," failures")
	quit(int(not failures.is_empty()))
