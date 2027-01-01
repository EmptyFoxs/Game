extends "cross239.gd"

func go():
	await start_eight(235,passage239)

func passage239(side:int):
	await cross237(side)
	if not failed.is_empty():return
	await cross239(side)
	if not failed.is_empty():return
	for id in range(235,240):
		if not ok(g.saga.witness.history[4*id][2]==side and g.saga.witness.history[4*id+1][2]==1-side and g.saga.traces.get(id)==side,"same hero through the final defence "+str(id)):return
	print("PASSAGE239 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
