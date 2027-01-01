extends "cross234.gd"

func go():
	await start_eight(229,passage234)

func passage234(side:int):
	await cross231(side)
	if not failed.is_empty():return
	await cross234(side)
	if not failed.is_empty():return
	for id in range(229,235):
		var s=g.saga
		if not ok(s.witness.history.get(4*id,[]).size()==3 and s.witness.history.get(4*id+1,[]).size()==3,"both actions retained "+str(id)):return
		if not ok(s.witness.history[4*id][2]==side and s.witness.history[4*id+1][2]==1-side and s.traces.get(id)==side,"each hero retains his own decisions "+str(id)):return
	print("PASSAGE234 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," underground attacks")
