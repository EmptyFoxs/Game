extends "quick179.gd"

# Keep both lists from 179. The new volume must start in place.
func call179(side:int):
	await super.call179(side)
	if not failed.is_empty():return
	var start:Vector2=l._pos()
	if not ok(l.active and l.region==21 and not g.saga.active,"new book awaits confirmation"):return
	await menu_action("guide_saga")
	for cmd in ["saga_play","saga_close"]:await press(cmd)
	if not ok(l.active and l.region==21 and l._pos().distance_to(start)<.25 and g.saga.current()==180 and g.saga.active and not g.saga.ready(),"read the list without travel"):return
	await venue("exit")
	var sea_before:int=sea
	await road(Vector2(-423,81),"North of Foamy Pier")
	if not failed.is_empty():return
	var saved:Vector2=w.pos()
	var afloat:bool=w.sail()
	if not ok(afloat,"save aboard a moving vessel"):return
	await transfer169()
	if not ok(w.active and w.pos().distance_to(saved)<.45 and w.sail()==afloat and w.travel_target==null and g.saga.answers[179]==side,"same voyage after DR34"):return
	await road(Vector2(-420,-81),"Mainland landing")
	await road(Vector2(-418,-262),"Western shore")
	await road(w.center(22)+l.DOOR,"Copper Bay","door22")
	if not failed.is_empty():return
	if not ok(l.active and l.region==22 and sea>sea_before and not g.saga.ready() and not g.saga.main_count,"no job just by sailing"):return
	await portable67()
	if not ok(l.active and l.region==22 and g.saga.current()==180 and g.saga.witness.history.get(716)==[21,"city",side],"list kept in district 22"):return
	print("CROSS180 ",side," ",sea-sea_before," sailing frames ",afloat," ",saved," ",length_m)
