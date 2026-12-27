extends "log28.gd"

# Two continuous trips from the city. Start with the lamp, solve the
# waterfall and the cabin through the same inputs, then use the actual
# workshop outcome at the coast. These two trips set neither hero positions nor quest flags. A third
# case stages a boat and the clock to check the exact sunrise boundary.
const WAY=preload("shore28.gd").WAY
const SOLUTION=[[],["cloth","port","port","port","starboard","starboard","starboard","port"],["iron","pin0","pin2"]]

func inspect_shore(id:int):
	w.refresh()
	await process_frame
	verify(w.focus==a.pier.KEYS[id-13],"coast focus "+str(id)+" "+str(w.pos())+" got "+w.focus)
	if not failures.is_empty():return
	await press("world_use")
	verify(a.scene==id and g.page=="wander28","visit "+str(id))

func journey(outcome:int):
	await trip(outcome,outcome)
	if not failures.is_empty():return
	verify(a.village.paid and a.village.promised==outcome,"family before departure")
	if outcome==1:
		steer(Vector2(-25.2,2.34))
		steer(Vector2(-18.5,2.))
	trail()
	if not failures.is_empty():return
	var scene_root=w.root
	for p in WAY.slice(1,-1):
		steer(p)
		if not failures.is_empty():return
	steer(Vector2(-232.22,9.2))
	await inspect_shore(14)
	if not failures.is_empty():return
	await press("wander28_pier_count")
	await press("wander28_pier_next")
	verify(("Домна учит" if outcome==1 else "мостки мерили") in a.pier.line(a)[0],"remembers the family")
	await press("wander28_back")
	steer(Vector2(-238,9.65))
	await inspect_shore(15)
	if not failures.is_empty():return
	await press("wander28_pier_feather")
	await press("wander28_back")
	steer(Vector2(-241.25,15.5))
	await inspect_shore(13)
	if not failures.is_empty():return
	var blocked:="iron" if outcome==1 else "cloth"
	verify(not g.hud.zones.has("wander28_pier_"+blocked),"opposite workshop not offered")
	g.command("wander28_pier_"+blocked)
	verify(a.pier.work==0,"missing tools cannot be forced")
	for action in SOLUTION[outcome]:await press("wander28_pier_"+action)
	verify(a.pier.repair==outcome and a.pier.found,"bring actual tools to landing")
	await press("wander28_back")
	steer(Vector2(-238,9.65))
	steer(Vector2(-232.22,9.2))
	await inspect_shore(14)
	if not failures.is_empty():return
	await press("wander28_pier_flag" if outcome==1 else "wander28_pier_pair")
	await press("wander28_back")
	verify(w.root==scene_root and g.hp>0 and not w.sail(),"walked back to the landing on one map")
	await transfer_back()
	await process_frame
	await process_frame
	verify(a.pier.answer==outcome and not a.pier.paid and a.pier.repair==outcome,"intact reply")
	verify(a.result==outcome and a.grotto.choice==outcome and a.village.ending==outcome and a.village.paid,"all earlier choices remain")
	steer(Vector2(-234.3,10.6))
	for i in 2:
		if not a.pier.dawn(a):await wait_at_camp()
	if not failures.is_empty():return
	steer(Vector2(-232.22,9.2))
	await inspect_shore(14)
	if not failures.is_empty():return
	await press("wander28_pier_gift")
	await press("wander28_back")
	steer(WAY[-2])
	steer(WAY[-1])
	verify(a.pier.paid and w.sail(),"reward and launch after dawn")
	print("COAST_ROUTE ",outcome," lamp ",a.result," water ",a.grotto.choice," workshop ",a.village.ending," repair ",a.pier.repair," answer ",a.pier.answer," sailing ",w.sail())

func first_by_water():
	path="user://swallow28_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.draft.preset()
	g.command("enter")
	g.muted=true
	await press("world_open")
	w.enter(WAY[-1])
	await process_frame
	await process_frame
	verify(w.sail(),"independent approach by boat")
	for key in a.pier.KEYS:
		g.command("site:"+key)
		verify(w.travel_target==null and g.page=="","hidden location cannot be selected remotely")
	steer(Vector2(-238,9.65))
	await inspect_shore(15)
	if not failures.is_empty():return
	await press("wander28_pier_feather")
	await press("wander28_back")
	steer(Vector2(-241.25,15.5))
	await inspect_shore(13)
	if not failures.is_empty():return
	for cmd in ["rope","ahead","west","ahead","east","ahead"]:await press("wander28_pier_"+cmd)
	await press("wander28_back")
	verify(a.pier.repair==3 and not a.pier.story and not a.village.ending,"can skip the interview and workshop")
	steer(Vector2(-238,9.65))
	steer(Vector2(-232.22,9.2))
	g.watch.elapsed=480.-w.travel_time-192.-1.
	await inspect_shore(14)
	if not failures.is_empty():return
	await press("wander28_pier_pair")
	var door:Mesh=a.pier.hamlet._door.mesh
	verify(not a.pier.story and a.pier.answer==2,"deliver with no previous questions")
	await press("wander28_back")
	for hour in [0.,5.99,6.,23.,24.]:
		g.watch.elapsed=480.-w.travel_time-192.+hour*20.
		a.pier.update(w,.1)
		verify(a.pier.dawn(a)==(hour>=6.) and is_instance_valid(a.pier.boy.nina)==(hour>=6.),"sister after sunrise only "+str(hour))
	steer(Vector2(-238,9.65))
	await inspect_shore(15)
	if not failures.is_empty():return
	verify(a.pier.hamlet._door.mesh==door and not g.hud.zones.has("wander28_pier_feather"),"empty nest remains open")
	await press("wander28_back")
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func run():
	for outcome in [1,2]:
		root.size=Vector2i(1280,720) if outcome==1 else Vector2i(2400,1080)
		await journey(outcome)
		on_bank=false
		outside=null
		await finish()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		if not failures.is_empty():break
	if failures.is_empty():await first_by_water()
	terrain.free()
	print("COAST28 ",checks," checks ",steps," steps, failures ",failures)
	quit(int(not failures.is_empty()))
