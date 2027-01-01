extends "bead242.gd"

func go():
	await start_eight(240,cross242)

func cross242(side:int):
	await pair240(side,1-side)
	if not failed.is_empty():return
	await pair241(side,1-side)
	if not failed.is_empty():return
	await pair242(side,1-side)
	if not failed.is_empty():return
	var feet:Vector2=l._pos()
	var purse:int=g.town.data.silver
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==243 and s.paid==243 and not s.ready() and l.active and l.kind=="city" and l.region==34 and not w.travel_target and l._pos().distance_to(feet)<.2 and purse==g.town.data.silver,"return to the square before Shad, no automatic duel"):return
	for id in [240,241,242]:
		if not ok(s.traces.get(id)==side and s.answers[id]==(side if id<242 else -1) and s.witness.history[4*id][2]==side and s.witness.history[4*id+1][2]==1-side,"independent outcomes after return "+str(id)):return
	print("CROSS242 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
