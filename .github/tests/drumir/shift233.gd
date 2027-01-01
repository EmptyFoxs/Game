extends "hour233.gd"

func go():
	await start_eight(233,shift233)

func switch233(trace:bool):
	var p:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing==trace and p.distance_to(l._pos())<.2 and not g.saga.ready() and w.travel_target==null,"change leads at the arch"):return
	await portable67()
	if not failed.is_empty():return
	ok(l.region==34 and l.kind=="city" and g.saga.tracing==trace and p.distance_to(l._pos())<.2,"resume by the chosen tool")

func shift233(side:int):
	var keys:=Hour233.SITES
	var clock:String=keys[2]
	await station151("landmark")
	await station151(keys[side])
	if not ok(Hour233.stage(g.saga)==2+side,"leave the gong or rope ready"):return
	await switch233(true)
	if not failed.is_empty() or not ok(l.saga_site()=="dungeon","go down to the clock"):return
	await venue("dungeon")
	if not l.done("secret"):await use130("secret")
	await use130(clock)
	steer180(l.sites[clock].pos+Vector2.RIGHT*(.54 if not side else -.54))
	await press("nearby")
	if not ok(Hour233.stage(g.saga,933)==3-side and not g.saga.ready(),"interrupt the clock at its first mark"):return
	await stairs231("down")
	fight_inside()
	if not failed.is_empty():return
	await portable67()
	if not failed.is_empty() or not ok(l.level==1 and not l.sites.has(clock) and l.saga_site()=="exit","no duplicate clock on the next floor"):return
	await stairs231("exit")
	fight_inside()
	if not failed.is_empty() or not ok(l.done("secret") and l.saga_site()==clock,"grille remains open"):return
	await venue("exit")
	await switch233(false)
	if not failed.is_empty():return
	if not ok(l.saga_site()==keys[side] and Hour233.stage(g.saga)==2+side and Hour233.stage(g.saga,933)==3-side,"keep the rescue plan and the unfinished clock"):return
	await switch233(true)
	if not failed.is_empty():return
	await venue("dungeon")
	if not ok(l.done("secret") and l.saga_site()==clock and l.sites[clock].tool.visible and Hour233.stage(g.saga,933)==3-side and g.saga.paid==233 and not g.saga.ready(),"return to the same instrument without credit"):return
	print("SHIFT233 ",side," ",reloads," DR34 ",taps," taps ",local_steps," steps ",underground," attacks")
