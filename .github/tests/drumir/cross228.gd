extends "tribute228.gd"

func go():
	await start_eight(226,cross228)

func cross228(side:int):
	for task:Callable in [pair226,pair227,pair228]:
		await task.call(side,1-side)
		if not failed.is_empty():return
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==229 and s.paid==229 and l.region==12 and l.kind=="city","stay at the gate to the next chapter "+str([l.kind,l.region,s.current()])):return
	for id in [226,227,228]:
		if not ok(s.traces.get(id)==side and s.answers[id]==-1 and s.witness.history[4*id][2]==side and s.witness.history[4*id+1][2]==1-side,"remember each choice independently "+str(id)):return
	print("CROSS228 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
