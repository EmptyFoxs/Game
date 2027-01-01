extends "cross245.gd"

func go():
	await start_eight(240,passage245)

func passage245(side:int):
	await cross242(side)
	if not failed.is_empty():return
	var ledger:Dictionary=g.saga.witness.history.duplicate(true)
	await cross245(side)
	if not failed.is_empty():return
	for key in ledger:
		if not ok(g.saga.witness.history.get(key)==ledger[key],"crossing preserved earlier work "+str(key)):return
	if not ok(g.saga.promise(246)==1-side and g.saga.paid==246,"the choice at the siege still reaches Durin"):return
	print("PASSAGE245 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
