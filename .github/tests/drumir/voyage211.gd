extends "cross211.gd"

func go():
	await start_frontier(207,seraph207)

func thread209(side:int):
	await super.thread209(side)
	if not failed.is_empty():return
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==30 and w.travel_target==null,"leave the Citadel on foot"):return
	var before:Vector2=w.pos()
	var metres:=length_m
	var boating:=sea
	var edges:=crossings
	var gate:Vector2=w.center(19)+l.DOOR
	for p in [Vector2(-707,289),Vector2(-642,233),Vector2(-535,189),Vector2(-397,132),Vector2(-267,76),Vector2(-145,34),Vector2(-30,-22),Vector2(95,-85),Vector2(219,-139),Vector2(337,-186),Vector2(465,-240),Vector2(579,-274),Vector2(685,-310),Vector2(736,-318),Vector2(733,-335)]:
		await road(p,"Dead Lands "+str(p))
		if not failed.is_empty() or not keep_eight(210,side):return
		if p==Vector2(-397,132) or p==Vector2(337,-186):
			var ship:bool=w.sail()
			await transfer169()
			if not failed.is_empty() or not keep_eight(210,side) or not ok(ship==w.sail(),"same surface after resuming"):return
	if not ok(not w.sail() and sea>boating,"cross the sea"):return
	await road(gate,"Dead Lands","door19")
	if not failed.is_empty() or not keep_eight(210,side):return
	if not ok(l.active and l.region==19 and l.kind=="city" and length_m-metres>=before.distance_to(gate)-2. and crossings>edges,"enter through the east gate"):return
	await portable67()
	if not failed.is_empty() or not keep_eight(210,side):return
	print("VOYAGE211 ",side," ",sea-boating," sailing frames ",snappedf(length_m-metres,.01)," m ",crossings-edges," edges ",reloads," DR34 ",taps," taps")
	await journey211(side)
