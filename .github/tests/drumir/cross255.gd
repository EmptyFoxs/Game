extends "cross254.gd"

func go():
	await start_eight(251,cross255)

func cross255(side:int,pledged:=false):
	await cross254(side,pledged)
	if not failed.is_empty():return
	var archive:Dictionary=g.saga.witness.history.duplicate(true)
	await pair255(side,1-side)
	if not failed.is_empty():return
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(l.kind=="city" and l.region==34 and s.current()==256 and not w.travel_target and not s.ready() and s.answers[255]==-1,"return by the dungeon exit before Erlost"):return
	if not ok(s.witness.history.get(1020)==[34,"dungeon",side] and s.witness.history.get(1021)==[34,"dungeon",1-side] and s.promise(260)==1-side,"hour independent of physical outcome"):return
	for k in archive:
		if not ok(s.witness.history.get(k)==archive[k],"archive after the siege "+str(k)):return
	print("CROSS255 ",side," ",pledged," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
