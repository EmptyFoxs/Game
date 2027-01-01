extends "cross222.gd"

# No fresh chapter state between the first drawing and the small door.
func go():
	await start_eight(211,passage222)

func passage222(side:int):
	await cross213(side)
	if not failed.is_empty():return
	await journey221(side,true)
	if not failed.is_empty():return
	await office222(side,true)
	if not failed.is_empty():return
	var s=g.saga
	for id in range(212,223):
		if not ok(s.witness.history[4*id][2]==side and s.witness.history[4*id+1][2]==1-side and s.traces.get(id)==side,"all eleven reports on return "+str(id)):return
	if not ok(s.promise(222)==1-side and s.promise(228)==1-side and not s.used_paths.has(212),"both choices on the same hero"):return
	print("PASSAGE222 ",side," ",snappedf(length_m,.01)," m ",crossings," edges ",reloads," DR34 ",taps," taps ",underground," attacks")
