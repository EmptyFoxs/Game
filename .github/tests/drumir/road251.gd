extends "bloom250.gd"

# The flower shows the way back. The player still has to travel and
# enter the Citadel. Neither the vision nor the gate earns market credit.
func go():
	await start_eight(250,road251)

func intact251(ledger:Dictionary,recipient:int,side:int)->bool:
	var s=g.saga
	if not ok(s.current()==251 and s.active and s.paid==251 and not s.ready() and not s.receipt and not s.main_count and not s.trace_count and not w.travel_target,"no payment or travel command after the vision"):return false
	if not ok(s.witness.history==ledger and s.traces.get(250)==side and s.promise(253)==recipient,"take the flower, the drop and the whisper across the district boundary"):return false
	return ok(Bloom250.result(s,1000)==side and Bloom250.result(s,1001)==1-side,"two memories of Statue City")

func road251(side:int):
	await pair250(side,1-side)
	if not failed.is_empty():return
	var ledger:Dictionary=g.saga.witness.history.duplicate(true)
	var recipient:int=g.saga.promise(253)
	await venue("exit")
	if not failed.is_empty() or not ok(w.active and w.region(w.pos())==35,"leave by the real gate"):return
	var start:=length_m
	var edges:=crossings
	var feet:Vector2=w.pos()
	var gate:Vector2=w.center(34)+l.DOOR
	for p in [Vector2(348,356),Vector2(380,282),Vector2(425,211),Vector2(498,131),Vector2(570,66),Vector2(608,-22),Vector2(603,-66),Vector2(632,-174),gate]:
		await road(p,"Citadel "+str(p),"door34" if p==gate else "")
		if not failed.is_empty() or not intact251(ledger,recipient,side):return
		if p==Vector2(425,211) or p==Vector2(603,-66):
			await transfer169()
			if not failed.is_empty() or not intact251(ledger,recipient,side):return
	if not ok(l.active and l.region==34 and l.kind=="city" and length_m-start>=feet.distance_to(gate)-2. and crossings>edges,"walk back to the district"):return
	feet=l._pos()
	for trace in [true,false]:
		await menu_action("guide_saga")
		for cmd in ["saga_trace","saga_close"]:await press(cmd)
		if not failed.is_empty() or not intact251(ledger,recipient,side):return
		await portable67()
		if not failed.is_empty() or not intact251(ledger,recipient,side):return
		var target:="house" if trace else "market"
		if not ok(g.saga.tracing==trace and l.region==34 and l.kind=="city" and l.saga_site()==target and l._pos().distance_to(feet)<.3,"return to the gate with the correct lead "+str([trace,l.saga_site()])):return
	print("ROAD251 ",side," ",snappedf(length_m-start,.01)," m ",crossings-edges," edges ",reloads," DR34 ",taps," taps")
