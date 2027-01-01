extends "lash234.gd"

func go():
	await start_eight(232,cross234)

func cross234(side:int):
	await road233(side)
	if not failed.is_empty():return
	await pair233(side,1-side)
	if not failed.is_empty():return
	await pair234(side,1-side)
	if not failed.is_empty():return
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==235 and s.paid==235 and s.promise(239)==side and w.travel_target==null and l.active and l.region==34 and l.kind=="city","remain by the wall on foot"):return
	for id in [232,233,234]:
		if not ok(s.traces.get(id)==side and s.answers[id]==-1 and s.witness.history[4*id][2]==side and s.witness.history[4*id+1][2]==1-side,"separate outcomes and support for "+str(id)):return
	print("CROSS234 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
