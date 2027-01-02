extends "bread258.gd"

func go():
	await start_eight(256,cross258)

func cross258(side:int):
	var hour:int=g.saga.promise(260)
	await pair256(side,1-side)
	if not failed.is_empty():return
	var archive:Dictionary=g.saga.witness.history.duplicate(true)
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==34 and not w.travel_target,"leave Erlost on foot"):return
	var before:Vector2=w.pos()
	var metres:=length_m
	var edges:=crossings
	var gate:Vector2=w.center(19)+l.DOOR
	for p in [Vector2(663,-246),Vector2(685,-310),Vector2(736,-318),Vector2(733,-335),gate]:
		await road(p,"Dead Lands "+str(p),"door19" if p==gate else "")
		if not failed.is_empty():return
		if p==Vector2(685,-310):await transfer169()
		var s=g.saga
		if not ok(s.current()==257 and s.active and s.paid==257 and not s.ready() and s.promise(260)==hour and not w.travel_target and s.witness.history==archive,"no reward in transit"):return
	if not ok(l.active and l.region==19 and l.kind=="city" and length_m-metres>=before.distance_to(gate)-2. and crossings>edges,"enter through the gate"):return
	await portable67()
	if not failed.is_empty():return
	await pair257(side,1-side)
	if not failed.is_empty():return
	await pair258(side,1-side)
	if not failed.is_empty():return
	await portable67()
	if not failed.is_empty():return
	var saga=g.saga
	if not ok(l.kind=="city" and l.region==19 and saga.current()==259 and not w.travel_target and not saga.ready() and saga.answers[257]==side and saga.promise(260)==hour,"the token does not send the hero home"):return
	for i in [256,257,258]:
		if not ok(saga.witness.history[4*i][2]==side and saga.witness.history[4*i+1][2]==1-side,"separate evidence "+str(i)):return
	print("CROSS258 ",side," ",snappedf(length_m-metres,.01)," m ",crossings-edges," edges ",taps," taps ",reloads," DR34 ",local_steps," steps")
