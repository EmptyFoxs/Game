extends "road216.gd"

func go():
	await start_eight(211,cross213)

func cross213(side:int):
	await super.cross213(side)
	if not failed.is_empty():return
	await journey216(side,1-side)
	if not failed.is_empty():return
	await forest218(side)

func forest218(side:int):
	for task:Callable in [pair216,pair217,pair218]:
		await task.call(side,1-side)
		if not failed.is_empty():return
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(l.active and l.kind=="city" and l.region==8 and s.current()==219 and s.paid==219 and not s.ready() and w.travel_target==null,"walk back to the cart"):return
	if not ok(s.promise(220)==side and s.answers[217]==side and not s.used_paths.has(220),"the new deal cannot spend the old promise"):return
	for id in range(216,219):
		if not ok(s.witness.history[4*id][2]==side and s.witness.history[4*id+1][2]==1-side and s.traces.get(id)==side,"both physical results and testimony "+str(id)):return
	print("CROSS218 ",side," ",snappedf(length_m,.01)," m ",crossings," edges ",reloads," DR34 ",taps," taps ",underground," attacks")
