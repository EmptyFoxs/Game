extends "cross225.gd"

# The new permit must survive leaving the Citadel, sailing and changing leads.
func go():
	await start_eight(223,road226)

func intact226(side:int)->bool:
	var s=g.saga
	if not ok(s.active and s.current()==226 and s.paid==226 and not s.receipt and not s.ready() and not s.trace_count and not s.main_count and w.travel_target==null,"no mining credit or travel order on the road"):return false
	return ok(s.promise(228)==side and s.witness.history.get(900)==[34,"castle",side] and s.witness.history.get(901)==[34,"city",1-side],"keep the grant, the missing number and the courier's decision")

func road226(side:int):
	await cross225(side)
	if not failed.is_empty() or not intact226(side):return
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==34,"walk out of the Citadel"):return
	var before:Vector2=w.pos()
	var metres:=length_m
	var boating:=sea
	var edges:=crossings
	var gate:Vector2=w.center(12)+l.DOOR
	for p in [Vector2(615,-209),Vector2(535,-239),Vector2(417,-253),Vector2(296,-259),Vector2(165,-265),Vector2(34,-267),Vector2(-102,-268),Vector2(-234,-265),Vector2(-358,-263),Vector2(-478,-262),Vector2(-585,-262),Vector2(-654,-264),Vector2(-659,-287)]:
		await road(p,"Eldorado "+str(p))
		if not failed.is_empty() or not intact226(side):return
		if p==Vector2(34,-267) or p==Vector2(-478,-262):
			var afloat:bool=p.x<0
			if not ok(w.sail()==afloat,"save on land then at sea"):return
			await transfer169()
			if not failed.is_empty() or not intact226(side) or not ok(w.sail()==afloat,"return on the same surface"):return
	if not ok(not w.sail() and sea>boating,"land on the far bank"):return
	await road(gate,"Eldorado","door12")
	if not failed.is_empty() or not intact226(side):return
	if not ok(l.active and l.region==12 and l.kind=="city" and length_m-metres>=before.distance_to(gate)-2. and crossings>edges,"enter the mining town through its gate"):return
	var feet:Vector2=l._pos()
	for tracing in [true,false]:
		var target:="forge" if tracing else "market"
		await menu_action("guide_saga")
		for cmd in ["saga_trace","saga_close"]:await press(cmd)
		if not failed.is_empty() or not intact226(side):return
		if not ok(g.saga.tracing==tracing and g.saga.goal()==["room",12,target] and l.saga_site()==target and l._pos().distance_to(feet)<.2,"change lead at the gate "+str([g.saga.goal(),l.saga_site()])):return
		await portable67()
		if not failed.is_empty() or not intact226(side):return
		if not ok(l.region==12 and l.kind=="city" and l._pos().distance_to(feet)<.2 and g.saga.tracing==tracing,"keep the lead after returning"):return
	print("ROAD226 ",side," ",sea-boating," sailing frames ",snappedf(length_m-metres,.01)," m ",crossings-edges," edges ",reloads," DR34 ",taps," taps")
