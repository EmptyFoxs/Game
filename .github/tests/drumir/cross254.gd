extends "braces255.gd"

func go():
	await start_eight(251,cross254)

func cross254(side:int,pledged:=false):
	var ledger:Dictionary=g.saga.witness.history.duplicate(true)
	var keeper:int=g.saga.promise(253)
	await pair251(side,1-side)
	if not failed.is_empty():return
	await pair252(side,1-side)
	if not failed.is_empty():return
	if pledged:await path253(side)
	else:await pair253(side,1-side)
	if not failed.is_empty():return
	await pair254(side,1-side)
	if not failed.is_empty():return
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(l.kind=="city" and l.region==34 and not w.travel_target and s.current()==255 and not s.ready() and s.paid==255,"no advance or travel credit"):return
	for k in ledger:
		if not ok(s.witness.history.get(k)==ledger[k],"earlier testimony "+str(k)):return
	if not ok(keeper in [0,1] and s.deeds.get(246)==keeper and s.used_paths.has(253)==pledged,"ruby keeper and actual choice"):return
	for id in [251,252,253,254]:
		if id==253 and pledged:
			if not ok(s.witness.history[1014][2]==keeper and s.witness.history[1013][2]==1-keeper and not s.witness.history.has(1012),"independent promise"):return
		elif not ok(s.answers[id]==(side if id==252 else -1) and s.traces.get(id)==side and s.witness.history[4*id][2]==side and s.witness.history[4*id+1][2]==1-side,"independent decisions "+str(id)):return
	print("CROSS254 ",side," ",pledged," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
