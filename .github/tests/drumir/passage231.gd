extends "cross231.gd"

func go():
	await start_eight(226,passage231)

func passage231(side:int):
	for task:Callable in [pair226,pair227]:
		await task.call(side,1-side)
		if not failed.is_empty():return
	if side:await vow228(side)
	else:await pair228(side,1-side)
	if not failed.is_empty():return
	await cross231(side)
	if not failed.is_empty():return
	for id in range(226,232):
		if id==228 and side:
			if not ok(Vow228.result(g.saga)==side and not g.saga.witness.history.has(912) and not g.saga.witness.history.has(913),"envoy retained without an invented tribute"):return
			continue
		if not ok(g.saga.witness.history.has(4*id) and g.saga.witness.history.has(4*id+1),"both actions retained "+str(id)):return
	print("PASSAGE231 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
