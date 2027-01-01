extends "quick182.gd"

# Only the opening of 182 is seeded. Leave the merchant, sail across the
# western channel, save mid-passage and walk into South Castle via its gate.
func debt182(side:int):
	await super.debt182(side)
	if not failed.is_empty():return
	if not ok(l.active and l.kind=="city" and l.region==22 and g.saga.active and g.saga.current()==183,"start beside the ledger"):return
	var paid:int=g.saga.paid
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==22 and w.travel_target==null,"leave the harbour under player control"):return
	var sea_before:int=sea
	var metres:=length_m
	await road(Vector2(-418,-262),"Western shore")
	await road(Vector2(-420,-81),"Western channel")
	await road(Vector2(-423,81),"Foamy Pier strait")
	if not failed.is_empty():return
	var saved:Vector2=w.pos()
	if not ok(w.sail() and sea>sea_before,"save while afloat"):return
	await transfer169()
	if not failed.is_empty():return
	if not ok(w.sail() and w.pos().distance_to(saved)<.4 and w.travel_target==null and g.saga.traces.get(182)==side and g.saga.current()==183,"same voyage with receipt and no auto travel"):return
	for p in [Vector2(-405,193),Vector2(-291,224),Vector2(-188,253),Vector2(-80,265)]:
		await road(p,"Eastbound "+str(p))
	await road(w.center(31)+Vector2(0,-18),"South Castle north road")
	await road(w.center(31)+l.DOOR,"South Castle","door31")
	if not failed.is_empty():return
	if not ok(l.active and l.kind=="city" and l.region==31 and g.page=="" and g.saga.active and not g.saga.ready() and not g.saga.main_count and g.saga.paid==paid,"arrival must not solve the cart"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.active and l.region==31 and g.saga.current()==183 and not g.saga.ready() and g.saga.witness.history.get(728)==[22,"market",side] and g.saga.witness.history.get(729)==[22,"city",side],"both accounts intact in South Castle"):return
	print("CROSS183 ",side," ",sea-sea_before," sailing frames ",saved," ",snappedf(length_m-metres,.01)," m")
