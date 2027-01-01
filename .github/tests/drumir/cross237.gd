extends "reserve237.gd"

func go():
	await start_eight(235,cross237)

func cross237(side:int):
	for task:Callable in [pair235,pair236,pair237]:
		await task.call(side,1-side)
		if not failed.is_empty():return
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==238 and s.paid==238 and l.region==34 and l.kind=="city" and w.travel_target==null and not g.siege.active and not s.ready(),"rest at the stairs before starting the defence "+str([s.current(),l.region,l.kind,s.ready()])):return
	for id in [235,236,237]:
		if not ok(s.traces.get(id)==side and s.answers[id]==(side if id==235 else -1) and s.witness.history[4*id][2]==side and s.witness.history[4*id+1][2]==1-side,"keep both actions and the decision "+str(id)):return
	print("CROSS237 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
