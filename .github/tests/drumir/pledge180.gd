extends "cross180.gd"

func call179(side:int):
	await super.call179(side)
	if not failed.is_empty():return
	var at:Vector2=l._pos()
	await menu_action("guide_saga")
	await press("saga_oath")
	await press("saga_close")
	if not ok(l.active and l._pos().distance_to(at)<.3 and g.saga.oath and g.saga.promise(180)==side and not g.saga.ready(),"honour the passenger list on site"):return
	var stops:=["landmark","guard2","landmark"] if side else ["companion","citizen1","guard1"]
	for j in stops.size():
		await station151(stops[j])
		if not failed.is_empty():return
		if j<2:
			if not ok(not g.saga.ready() and g.page=="" and not g.saga.main_count and not g.saga.trace_count,"no credit from a single visit"):return
			await portable67()
			if not ok(l.active and l.near(stops[j]) and g.saga.oath and not g.saga.ready() and g.saga.witness.progress.has(722),"save inside the pledge"):return
	if not ok(g.saga.ready() and g.saga.witness.history.get(722)==[22,"city",side] and not g.saga.witness.history.has(720) and g.page=="saga","the promise replaces the forge"):return
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==181 and g.saga.used_paths.get(180)==side,"one receipt for the promise"):return
	await press("saga_next")
	await press("saga_close")
	await portable67()
	ok(g.saga.current()==181 and g.saga.witness.history.get(722)==[22,"city",side] and g.saga.used_paths.get(180)==side and not g.saga.ready(),"promise restored on next chapter")
	if not ok(l.root.has_node("Crossing180") and l.sites.landmark.say==g.saga.witness.Pledge180.AFTER[side],"manifest or mirror still visible"):return
	await venue("landmark")
	if not ok(g.page=="district" and not g.saga.ready() and g.saga.paid==181,"read consequence without duplicate payment"):return
	await press("guide_back")
	print("PLEDGE180 ",side," ",taps," taps ",reloads," DR34")
