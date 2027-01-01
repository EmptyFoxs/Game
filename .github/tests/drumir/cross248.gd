extends "hunters248.gd"

func go():
	await start_eight(245,cross248)

func cross248(side:int):
	await pair245(side,1-side)
	if not failed.is_empty():return
	await pair246(side,1-side)
	if not failed.is_empty():return
	await finish248(side,1-side)

func finish248(side:int,recipient:int):
	var before:Dictionary=g.saga.witness.history.duplicate(true)
	await pair247(side,1-side)
	if not failed.is_empty():return
	await pair248(side,1-side)
	if not failed.is_empty():return
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==249 and s.paid==249 and not s.ready() and l.kind=="city" and l.region==35 and not w.travel_target,"Lana waits below, no teleport or old lever credit"):return
	for k in before:
		if not ok(s.witness.history.get(k)==before[k],"unchanged ledger "+str(k)):return
	if not ok(s.answers[247]==side and s.answers[248]==-1 and s.promise(253)==recipient and s.deeds.get(246)==recipient,"the whisper survives both rescues"):return
	for i in [247,248]:
		if not ok(s.witness.history[4*i][2]==side and s.witness.history[4*i+1][2]==1-side,"two different choices in "+str(i)):return
	print("CROSS248 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
