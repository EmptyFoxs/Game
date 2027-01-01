extends "cross228.gd"

func go():
	await start_eight(223,passage228)

func passage228(side:int):
	await road226(side)
	if not failed.is_empty():return
	await cross228(side)
	if not failed.is_empty():return
	for id in range(223,229):
		if not ok(g.saga.witness.history.has(4*id) and g.saga.witness.history.has(4*id+1),"all twelve actions retained "+str(id)):return
	print("PASSAGE228 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
