extends "spark252.gd"

func go():
	await start_eight(246,cross252)

func cross252(side:int):
	await pair246(side,1-side)
	if not failed.is_empty():return
	await finish248(side,1-side)
	if not failed.is_empty():return
	await pair249(side,1-side)
	if not failed.is_empty():return
	await road251(side)
	if not failed.is_empty():return
	await repair252(side)

func repair252(side:int):
	var ledger:Dictionary=g.saga.witness.history.duplicate(true)
	var keeper:int=g.saga.promise(253)
	await pair251(side,1-side)
	if not failed.is_empty():return
	await pair252(side,1-side)
	if not failed.is_empty():return
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(l.kind=="city" and l.region==34 and not w.travel_target and s.current()==253 and not s.ready() and s.paid==253,"no clock or travel credit"):return
	for k in ledger:
		if not ok(s.witness.history.get(k)==ledger[k],"earlier testimony "+str(k)):return
	if not ok(keeper in [0,1] and s.promise(253)==keeper and s.deeds.get(246)==keeper,"whisper reaches Chronos"):return
	for id in [251,252]:
		if not ok(s.answers[id]==(side if id==252 else -1) and s.traces.get(id)==side and s.witness.history[4*id][2]==side and s.witness.history[4*id+1][2]==1-side,"independent decisions "+str(id)):return
	print("CROSS252 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
