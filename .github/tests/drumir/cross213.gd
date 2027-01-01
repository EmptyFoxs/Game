extends "table220.gd"

# Walk the real road with the Shadow decision still pending downstream.
# Deliberately cross the two physical results for each of the new jobs.
func go():
	await start_eight(211,cross213)

func carry213(side:int)->bool:
	var s=g.saga
	if not ok(s.current()==213 and s.active and s.paid==213 and not s.ready() and not s.receipt and not s.main_count and not s.trace_count,"no progress for crossing a border"):return false
	if not ok(s.promise(222)==1-side and s.answers[211]==side and not s.used_paths.has(212),"keep the promise through the crossing"):return false
	return ok(Bowl212.result(s,848)==side and Bowl212.result(s,849)==1-side and s.traces.get(212)==side and w.travel_target==null,"independent witness and physical clue")

func cross213(side:int):
	await drawing211(side)
	if not failed.is_empty():return
	await pair212(side,1-side)
	if not failed.is_empty() or not carry213(side):return
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==18,"walk out of the First Temple"):return
	var start:=length_m
	var edges:=crossings
	for p in [Vector2(452,-171),Vector2(347,-165),Vector2(228,-163),Vector2(104,-159),Vector2(-25,-161),Vector2(-119,-174),Vector2(-130,-191)]:
		await road(p,"hearth "+str(p))
		if not failed.is_empty() or not carry213(side):return
		if p==Vector2(104,-159):
			await transfer169()
			if not failed.is_empty() or not carry213(side):return
	await road(w.center(16)+l.DOOR,"First city","door16")
	if not failed.is_empty() or not carry213(side):return
	if not ok(l.active and l.kind=="city" and l.region==16 and g.saga.goal()==["room",16,"house"],"reach the old house on foot"):return
	if not ok(length_m-start>550 and crossings-edges>=12,"walk through districts"):return
	await pair213(side,1-side)
	if not failed.is_empty():return
	if not ok(g.saga.paid==214 and g.saga.promise(222)==1-side and g.saga.traces.get(213)==side and w.travel_target==null,"four independent results, one payment each"):return
	print("CROSS213 ",side," ",snappedf(length_m-start,.01)," m ",crossings-edges," edges ",reloads," DR34 ",taps," taps")
