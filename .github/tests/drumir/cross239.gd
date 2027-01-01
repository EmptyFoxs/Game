extends "vow239.gd"

func go():
	await start_eight(238,cross239)

func cross239(side:int):
	await pair238(side,1-side)
	if not failed.is_empty():return
	await pair239(side,1-side)
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==240 and s.paid==240 and s.promise(246)==1-side and not s.ready() and l.active and l.kind=="city" and l.region==34 and not g.siege.active and not w.travel_target,"book IX stays at the helmet, the keeper receives the message"):return
	for id in [238,239]:
		if not ok(s.traces.get(id)==side and s.answers[id]==(side if id==238 else -1) and s.witness.history[4*id][2]==side and s.witness.history[4*id+1][2]==1-side,"independent choices at the wall "+str(id)):return
	print("CROSS239 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
