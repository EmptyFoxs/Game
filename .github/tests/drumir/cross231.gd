extends "rat231.gd"

func go():
	await start_eight(229,cross231)

func cross231(side:int):
	for task:Callable in [pair229,pair230,pair231]:
		await task.call(side,1-side)
		if not failed.is_empty():return
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==232 and s.paid==232 and s.promise(239)==side and not w.travel_target and l.region==12 and l.kind=="city","stay at the gate to the next chapter "+str([l.kind,l.region,s.current()])):return
	for id in [229,230,231]:
		if not ok(s.traces.get(id)==side and s.answers[id]==(-1 if id==229 else side) and s.witness.history[4*id][2]==side and s.witness.history[4*id+1][2]==1-side,"remember each choice independently "+str(id)):return
	print("CROSS231 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
