extends "approach248.gd"

# Both the old kill counter and the chest must lead through the Citadel gate.
func go():
	await start_eight(252,approach252)

func approach252(side:int):
	var id:int=g.saga.current()
	var ledger:Dictionary=g.saga.witness.history.duplicate(true)
	var silver:int=g.town.data.silver
	if not ok(l.kind=="city" and l.region==34 and l.saga_site()==("market" if id==251 else "dungeon"),"start on the Citadel square"):return
	await venue("exit")
	if not failed.is_empty() or not door252(id,false):return
	await road(w.center(34)+Vector2(6.,11.),"Go beyond the gate "+str(id))
	if not failed.is_empty() or not door252(id,false):return
	var p:Vector2=w.pos()
	if side:await change248()
	if not failed.is_empty() or not door252(id,bool(side)):return
	await transfer169()
	if not failed.is_empty() or not door252(id,bool(side)):return
	if not ok(w.pos().distance_to(p)<.4,"restore outside the walls"):return
	await guided252()
	if not failed.is_empty():return
	var target:="market" if id==251 else "dungeon"
	if side:target="house" if id==251 else "spark252_arc"
	if not ok(l.active and l.kind=="city" and l.region==34 and l.saga_site()==target and l.sites.has(target),"mark the right place after entering "+str([id,side,l.saga_site()])):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.saga_site()==target and g.saga.current()==id and g.saga.paid==id and not g.saga.ready() and not g.saga.trace_count and not g.saga.main_count and not w.travel_target and g.saga.witness.history==ledger and g.town.data.silver==silver,"no automatic payment at either gate"):return
	print("APPROACH252 ",id," ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")

func door252(id:int,trace:bool)->bool:
	var gate:Vector2=w.center(34)+l.DOOR
	if not ok(w.active and not l.active and w.region(w.pos())==34 and g.saga.current()==id and g.saga.tracing==trace and not w.travel_target,"read the book on foot outside the city"):return false
	if not ok(l.saga_site()=="door" and l.saga_world_point()==gate and l.saga_hint().contains("ворота") and l.saga_label().contains("ворот"),"mark the city gate "+str([id,trace,l.saga_site(),l.saga_hint(),l.saga_label(),l.saga_world_point()])):return false
	return ok(w.packs._ambushes.is_empty() and not g.saga.ready() and not g.saga.main_count and not g.saga.trace_count,"no patrol or credit outside the walls")

func guided252():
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
