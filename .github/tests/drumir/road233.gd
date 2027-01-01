extends "kids232.gd"

func go():
	await start_eight(232,road233)

func intact233(side:int)->bool:
	var s=g.saga
	if not ok(s.active and s.paid==233 and s.current()==233 and not s.receipt and not s.ready() and not s.main_count and not s.trace_count and w.travel_target==null,"no travel command or automatic credit for the arch"):return false
	return ok(s.witness.history.get(928)==[12,"city",side] and s.witness.history.get(929)==[12,"house",1-side] and s.traces.get(232)==side and s.promise(239)==side,"keep the column, the cook and the inscription")

# The ship has to return from the mine. Saving at sea must not return the
# hero to a gate. The last road into the Citadel is a separate interaction.
func road233(side:int):
	await pair232(side,1-side)
	if not failed.is_empty() or not intact233(side):return
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==12,"leave the mining town on foot"):return
	var before:Vector2=w.pos()
	var metres:=length_m
	var boating:=sea
	var edges:=crossings
	var gate:Vector2=w.center(34)+l.DOOR
	for p in [Vector2(-659,-287),Vector2(-654,-264),Vector2(-585,-262),Vector2(-478,-262),Vector2(-358,-263),Vector2(-234,-265),Vector2(-102,-268),Vector2(34,-267),Vector2(165,-265),Vector2(296,-259),Vector2(417,-253),Vector2(535,-239),Vector2(615,-209),Vector2(632,-174)]:
		await road(p,"Return "+str(p))
		if not failed.is_empty() or not intact233(side):return
		if p==Vector2(-478,-262) or p==Vector2(34,-267):
			var afloat:bool=p.x<0
			if not ok(w.sail()==afloat,"a checkpoint at sea and one on land"):return
			await transfer169()
			if not failed.is_empty() or not intact233(side) or not ok(w.sail()==afloat,"the same hero on the same surface"):return
	if not ok(not w.sail() and sea>boating,"land before the Citadel"):return
	await road(gate,"Citadel","door34")
	if not failed.is_empty() or not intact233(side):return
	if not ok(l.active and l.region==34 and l.kind=="city" and length_m-metres>=before.distance_to(gate)-2. and crossings>edges,"walk across the threshold"):return
	var feet:Vector2=l._pos()
	for trace in [true,false]:
		var target:="dungeon" if trace else "landmark"
		await menu_action("guide_saga")
		for cmd in ["saga_trace","saga_close"]:await press(cmd)
		if not failed.is_empty() or not intact233(side):return
		if not ok(g.saga.tracing==trace and l.saga_site()==target and l._pos().distance_to(feet)<.2,"choose clock or patrol in place "+str([g.saga.goal(),l.saga_site()])):return
		await portable67()
		if not failed.is_empty() or not intact233(side):return
		if not ok(l.region==34 and l.kind=="city" and l._pos().distance_to(feet)<.2 and g.saga.tracing==trace and l.saga_site()==target,"restore the correct destination"):return
	print("ROAD233 ",side," ",sea-boating," sailing frames ",snappedf(length_m-metres,.01)," m ",crossings-edges," edges ",reloads," DR34 ",taps," taps")
