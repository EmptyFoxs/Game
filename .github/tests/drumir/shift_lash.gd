extends "lash234.gd"

func go():
	await start_eight(234,shift_lash)

func change_lash(trace:bool):
	var p:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing==trace and p.distance_to(l._pos())<.2 and not g.saga.ready() and w.travel_target==null,"change the sample without travel"):return
	await portable67()
	if not failed.is_empty():return
	ok(l.region==34 and l.kind=="city" and g.saga.tracing==trace and p.distance_to(l._pos())<.2,"keep the active sample in the city")

func choose_lash(k:String,side:int):
	await station151(k)
	if not failed.is_empty():return
	steer180(l.sites[k].pos+Vector2.RIGHT*(.57 if side else -.57))
	await press("nearby")

func shift_lash(side:int):
	var post:String=Lash234.SITES[0]
	var forge:String=Lash234.SITES[1]
	await sting234()
	if not failed.is_empty():return
	await choose_lash(post,side)
	if not ok(Lash234.stage(g.saga)==4+side,"keep the scraper or vial"):return
	await change_lash(true)
	if not failed.is_empty() or not ok(l.saga_site()=="forge","forge lead after the fight"):return
	await venue("forge")
	await choose_lash(forge,1-side)
	if not ok(Lash234.stage(g.saga,937)==3-side and not g.saga.ready(),"interrupt the smith"):return
	await venue("exit")
	await change_lash(false)
	if not failed.is_empty() or not ok(l.saga_site()==post and Lash234.stage(g.saga)==4+side,"go back for evidence instead of starting a new fight"):return
	await venue("exit")
	await transfer169()
	if not failed.is_empty():return
	var gate:Vector2=w.center(34)+l.DOOR
	var group:String=w.packs._quest_key(Lash234.den(w))
	for frame in 130:advance()
	if not ok(l.saga_world_point()==gate and not w.packs._ambushes.has(group) and not g.saga.ready(),"no second ambush after changing samples"):return
	await road(gate,"Witness","door34")
	if not failed.is_empty() or not ok(l.saga_site()==post and Lash234.stage(g.saga)==4+side,"resume the unfinished sample on foot"):return
	await change_lash(true)
	if not failed.is_empty():return
	await venue("forge")
	if not ok(l.saga_site()==forge and Lash234.stage(g.saga,937)==3-side and g.saga.paid==234 and not g.saga.ready(),"both unfinished samples survive the trip"):return
	print("SHIFT_LASH ",side," ",reloads," DR34 ",taps," taps ",local_steps," steps")
