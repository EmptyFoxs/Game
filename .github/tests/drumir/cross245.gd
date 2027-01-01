extends "road244.gd"

func go():
	await start_eight(243,cross245)

func cross245(side:int):
	var promise:int=g.saga.promise(246)
	await pair243(side,1-side)
	if not failed.is_empty():return
	await journey244(side)
	if not failed.is_empty():return
	await pair244(side,1-side)
	if not failed.is_empty():return
	await pair245(side,1-side)
	if not failed.is_empty():return
	var feet:Vector2=l._pos()
	var purse:int=g.town.data.silver
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==246 and s.paid==246 and not s.ready() and l.active and l.kind=="city" and l.region==35 and not w.travel_target and l._pos().distance_to(feet)<.2 and purse==g.town.data.silver and s.promise(246)==promise,"no second ruby, payment or teleport to the forge"):return
	for id in [243,244,245]:
		if not ok(s.traces.get(id)==side and s.answers[id]==-1 and s.witness.history[4*id][2]==side and s.witness.history[4*id+1][2]==1-side,"independent records after return "+str(id)):return
	print("CROSS245 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
