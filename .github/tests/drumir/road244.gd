extends "letter245.gd"

func go():
	await start_eight(243,probe244)

# The scouting pass starts at the same door as the full crossing.
func probe244(side:int):
	await journey244(side,false)

func journey244(side:int,after_duel:=true):
	var id:=244 if after_duel else 243
	var ledger:Dictionary=g.saga.witness.history.duplicate(true)
	if after_duel:
		if not ok(ledger.get(972)==[34,"dungeon",side] and ledger.get(973)==[34,"dungeon",1-side] and g.saga.traces.get(243)==side,"keep the duel and the lock separate"):return
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==34,"leave the citadel on foot"):return
	var feet:Vector2=w.pos()
	var start:=length_m
	var edges:=crossings
	var gate:Vector2=w.center(35)+l.DOOR
	for p in [Vector2(632,-174),Vector2(603,-66),Vector2(608,-22),Vector2(570,66),Vector2(498,131),Vector2(425,211),Vector2(380,282),Vector2(348,356),gate]:
		await road(p,"Statues "+str(p),"door35" if p==gate else "")
		if not failed.is_empty():return
		if p==Vector2(498,131):
			await transfer169()
			if not failed.is_empty():return
		var s=g.saga
		if not ok(s.active and s.paid==id and s.current()==id and not s.ready() and not s.main_count and not s.trace_count and s.witness.history==ledger and not w.travel_target,"no automatic travel or credit on the road"):return
	if not ok(l.active and l.region==35 and l.kind=="city" and length_m-start>=feet.distance_to(gate)-2. and crossings>edges,"walk through the gate, no jump"):return
	print("ROAD244 ",side," ",snappedf(length_m-start,.01)," m ",crossings-edges," edges ",reloads," DR34 ",taps," taps")
