extends "bloom250.gd"

func go():
	await start_eight(246,cross250)

func cross250(side:int):
	await pair246(side,1-side)
	if not failed.is_empty():return
	await finish248(side,1-side)
	if not failed.is_empty():return
	await finish250(side)

func finish250(side:int):
	var before:Dictionary=g.saga.witness.history.duplicate(true)
	var recipient:int=g.saga.promise(253)
	await pair249(side,1-side)
	if not failed.is_empty():return
	await pair250(side,1-side)
	if not failed.is_empty():return
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==251 and s.paid==251 and not s.ready() and l.kind=="city" and l.region==35 and not w.travel_target,"Citadel waits across the road"):return
	for k in before:
		if not ok(s.witness.history.get(k)==before[k],"unchanged ledger "+str(k)):return
	if not ok(recipient in [0,1] and s.promise(253)==recipient and s.deeds.get(246)==recipient,"the whisper survives the bloom"):return
	for i in [249,250]:
		if not ok(s.answers[i]==-1 and s.traces.get(i)==side and s.witness.history[4*i][2]==side and s.witness.history[4*i+1][2]==1-side,"independent choices in "+str(i)):return
	print("CROSS250 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
