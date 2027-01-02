extends "wall254.gd"

func go():
	await start_eight(254,approach254)

func approach254(side:int):
	await pair254(side,1-side)
	if not failed.is_empty():return
	ok(g.saga.current()==255 and g.saga.paid==255 and not g.siege.active,"finish the rescue after crossing the gate")
	print("APPROACH254 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")

# Interrupt the handoff between the battle and the lift. On the first
# route the roll call is still open. On the other it is already settled.
func defend254(side:int):
	await super.defend254(side)
	if not failed.is_empty():return
	var ledger:Dictionary=g.saga.witness.history.duplicate(true)
	var balance:int=g.town.data.silver
	await venue("exit")
	if not failed.is_empty() or not door254(false):return
	await road(w.center(34)+Vector2(6.,11.),"Leave the wall")
	if not failed.is_empty() or not door254(false):return
	var feet:Vector2=w.pos()
	if not side:
		await menu_action("guide_saga")
		for cmd in ["saga_trace","saga_close"]:await press(cmd)
		if not ok(w.pos().distance_to(feet)<.2,"switch to the castle on foot outside the city"):return
	if not failed.is_empty() or not door254(not bool(side)):return
	await transfer169()
	if not failed.is_empty() or not door254(not bool(side)):return
	var before:=length_m
	if side:await road(w.center(34)+l.DOOR,"Return to the lift","door34")
	else:await guided254()
	if not failed.is_empty():return
	if not ok(l.active and l.kind=="city" and l.region==34 and length_m-before>5.,"walk through the gate"):return
	var key:String=Wall254.SITES[0]
	if not side:
		if not ok(l.saga_site()=="castle" and not l.sites.has(key),"only the roll call is active"):return
		feet=l._pos()
		await menu_action("guide_saga")
		for cmd in ["saga_trace","saga_close"]:await press(cmd)
		if not ok(l._pos().distance_to(feet)<.2,"switch back in the square"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.saga_site()==key and l.sites.has(key) and Wall254.stage(g.saga)==1 and not g.saga.ready() and not g.saga.tracing and g.saga.current()==254 and g.saga.paid==254 and g.saga.witness.history==ledger and g.town.data.silver==balance and not g.siege.active and not l.siege_briefing(),"no second battle or payment on return "+str([l.saga_site(),l.kind,Wall254.stage(g.saga),g.saga.tracing])):return

func door254(trace:bool)->bool:
	var gate:Vector2=w.center(34)+l.DOOR
	if not ok(w.active and not l.active and w.region(w.pos())==34 and g.saga.current()==254 and g.saga.tracing==trace and not w.travel_target,"read the book on foot outside the wall"):return false
	if not ok(l.saga_site()=="door" and l.saga_world_point()==gate and l.saga_hint().contains("ворота") and l.saga_label().contains("ворот"),"mark the Citadel gate "+str([trace,l.saga_site(),l.saga_hint(),l.saga_label(),l.saga_world_point()])):return false
	return ok(Wall254.stage(g.saga)==1 and not g.saga.ready() and not g.saga.main_count and not g.siege.active,"preserve the defence without crediting the rescue")

func guided254():
	var gate:Vector2=w.center(34)+l.DOOR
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
	if not ok(w.focus=="door34" and w.pos().distance_to(gate)<.9 and w.packs._ambushes.is_empty(),"stop by the real city entrance "+str([w.pos(),gate,w.focus,w.travel_target])):return
	await press("world_use")
