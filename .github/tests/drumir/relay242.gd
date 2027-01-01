extends "cross242.gd"

# Carry the actual forge and first-floor props into the ninth book.
# Av's optional path and the ordinary patrol share the same market door.
func go():
	await start_eight(235,relay242)

func relay242(side:int):
	await cross237(side)
	if not failed.is_empty():return
	await pair238(side,1-side)
	if not failed.is_empty():return
	await vow239(side)
	if not failed.is_empty():return
	await cross242(side)
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.used_paths.get(239)==side and s.promise(246)==1-side and s.current()==243 and not w.travel_target,"Av's relief and keeper remain independent of the bear and necklace"):return
	for id in range(235,243):
		if id==239:continue
		if not ok(s.witness.history[4*id][2]==side and s.witness.history[4*id+1][2]==1-side and s.traces.get(id)==side,"the same hero after the siege "+str(id)):return
	print("RELAY242 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
