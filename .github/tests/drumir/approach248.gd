extends "hunters248.gd"

func go():
	await start_eight(247,approach248)

func approach248(side:int):
	await gate248(247,side)
	if not failed.is_empty():return
	await pair247(side,1-side)
	if not failed.is_empty():return
	await gate248(248,side)
	if not failed.is_empty():return
	print("APPROACH248 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")

func door248(id:int,trace:bool)->bool:
	var gate:Vector2=w.center(35)+l.DOOR
	if not ok(w.active and not l.active and w.region(w.pos())==35 and g.saga.current()==id and g.saga.tracing==trace and not w.travel_target,"read the book on foot outside the city"):return false
	if not ok(l.saga_site()=="door" and l.saga_world_point()==gate and l.saga_hint().contains("ворота") and l.saga_label().contains("ворот"),"mark the city gate "+str([id,trace,l.saga_site(),l.saga_hint(),l.saga_label(),l.saga_world_point()])):return false
	return ok(w.packs._ambushes.is_empty() and not g.saga.ready() and not g.saga.main_count and not g.saga.trace_count,"no patrol or credit outside the walls")

func change248():
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)

func gate248(id:int,side:int):
	var key:String=Gear247.SITES[0] if id==247 else Hunters248.SITES[0]
	var hall:="forge" if id==247 else "dungeon"
	if not ok(l.active and l.kind=="city" and l.region==35 and l.saga_site()==key and l.sites.has(key),"begin inside the gate "+key):return
	var ledger:Dictionary=g.saga.witness.history.duplicate(true)
	var due:int=g.town.data.silver
	await venue("exit")
	if not failed.is_empty() or not door248(id,false):return
	var start:=length_m
	await road(w.center(35)+Vector2(6.,11.),"Statue road "+str(id))
	if not failed.is_empty() or not door248(id,false):return
	var feet:Vector2=w.pos()
	if side:await change248()
	if not failed.is_empty() or not door248(id,bool(side)):return
	await transfer169()
	if not failed.is_empty() or not door248(id,bool(side)):return
	if not ok(w.pos().distance_to(feet)<.4 and g.saga.witness.history==ledger,"resume on the same stretch of road"):return
	if side:await road(w.center(35)+l.DOOR,"City gate "+str(id),"door35")
	else:await guided248()
	if not failed.is_empty():return
	if not ok(l.active and l.region==35 and l.kind=="city" and l.saga_site()==(hall if side else key) and length_m-start>10.,"walk through the marked door "+str([l.saga_site(),length_m-start])):return
	if side:await change248()
	if not failed.is_empty():return
	if not ok(l.saga_site()==key and l.sites.has(key) and not l.nav.plan(l._pos(),l.sites[key].pos).is_empty(),"resume work by the gate"):return
	if not ok(g.saga.current()==id and g.saga.paid==id and g.saga.active and not g.saga.ready() and not g.saga.main_count and not g.saga.trace_count and not w.travel_target and g.saga.witness.history==ledger and g.town.data.silver==due,"crossing the gate cannot complete either task"):return

func guided248():
	var gate:Vector2=w.center(35)+l.DOOR
	await menu_action("guide_saga")
	await press("saga_go")
	if not ok(w.active and w.travel_target==gate and w.auto_interact.is_empty(),"walk to the city without selecting a deposit or a target"):return
	for j in 500:
		if w.travel_target==null:break
		var before:Vector2=w.pos()
		g.step(DELTA)
		g.update_camera(DELTA)
		var delta:float=w.pos().distance_to(before)
		if not ok(w.active and delta<.45 and g.page=="" and g.hp>0.,"guided walk on foot"):return
		length_m+=delta
	if not ok(w.focus=="door35" and w.pos().distance_to(gate)<.9 and w.packs._ambushes.is_empty(),"stop by the real city entrance "+str([w.pos(),gate,w.focus,w.travel_target])):return
	await press("world_use")
