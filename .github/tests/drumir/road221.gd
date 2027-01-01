extends "cross220.gd"

# Approach the new chapter on foot after both alternatives from the roll call.
# Arrival, reloading outdoors and changing leads must not choose for Jean.
func go():
	await start_eight(220,road221)

func intact221(side:int,from_supper:bool)->bool:
	var s=g.saga
	if not ok(s.active and s.current()==221 and s.paid==221 and not s.receipt and not s.ready() and not s.trace_count and not s.main_count and w.travel_target==null,"no free credit on the road to Jean"):return false
	if from_supper:
		return ok(s.promise(222)==1-side and not s.used_paths.has(220) and s.witness.history.get(880)==[8,"house",side] and s.witness.history.get(881)==[8,"inn",1-side],"keep the meal and both promises")
	return ok(s.used_paths.get(220)==side and s.promise(222)==side and Vow220.result(s)==side and not s.witness.history.has(880),"keep the sign or provisions apart from the next promise")

func road221(side:int):
	await vow220(side)
	await journey221(side,false)

func journey221(side:int,from_supper:bool):
	if not failed.is_empty() or not intact221(side,from_supper):return
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==8,"leave the forest on foot"):return
	var start:=length_m
	var edges:=crossings
	var goal:Vector2=w.center(34)+l.DOOR
	var from:Vector2=w.pos()
	for p in [Vector2(682,120),Vector2(666,71),Vector2(627,16),Vector2(608,-22),Vector2(603,-66),Vector2(628,-130),Vector2(632,-174)]:
		await road(p,"citadel "+str(p))
		if not failed.is_empty() or not intact221(side,from_supper):return
		if p==Vector2(603,-66):
			await transfer169()
			if not failed.is_empty() or not intact221(side,from_supper):return
	await road(goal,"Citadel","door34")
	if not failed.is_empty() or not intact221(side,from_supper):return
	if not ok(l.active and l.kind=="city" and l.region==34 and length_m-start>=from.distance_to(goal)-2. and crossings>edges,"reach Jean's gate without travel commands"):return
	var feet:Vector2=l._pos()
	for tracing in [true,false]:
		await menu_action("guide_saga")
		for cmd in ["saga_trace","saga_close"]:await press(cmd)
		if not failed.is_empty() or not intact221(side,from_supper):return
		if not ok(g.saga.tracing==tracing and l._pos().distance_to(feet)<.2 and g.saga.goal()[0]==("room" if tracing else "meet"),"read the castle lead in place "+str([g.saga.goal(),l.saga_site()])):return
		await portable67()
		if not failed.is_empty() or not intact221(side,from_supper):return
		if not ok(l.region==34 and l.kind=="city" and l._pos().distance_to(feet)<.2 and g.saga.tracing==tracing,"resume outside Jean's office"):return
	print("ROAD221 ",side," ",snappedf(length_m-start,.01)," m ",crossings-edges," edges ",reloads," DR34 ",taps," taps")
