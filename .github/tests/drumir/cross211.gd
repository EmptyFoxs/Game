extends "drawing211.gd"

func go():
	await start_eight(210,journey211)

func keep_eight(id:int,side:int)->bool:
	var s=g.saga
	if not ok(s.current()==id and s.active and s.paid==id and not s.ready() and not s.main_count and not s.trace_count and not g.siege.active and w.travel_target==null,"no automatic travel or credit between gates"):return false
	if not ok(Thread209.result(s,836)==side and Thread209.result(s,837)==side,"the thread holds across the sea"):return false
	return id==210 or ok(Names210.result(s,840)==side and Names210.result(s,841)==1-side,"keep separate temple and memorial decisions")

func journey211(side:int):
	await pair210(side,1-side)
	if not failed.is_empty():return
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==19 and w.travel_target==null,"walk out of the Dead Lands"):return
	var before:Vector2=w.pos()
	var metres:=length_m
	var edges:=crossings
	var gate:Vector2=w.center(18)+l.DOOR
	for p in [Vector2(735,-317),Vector2(657,-290),Vector2(557,-249),Vector2(465,-214),Vector2(446,-191)]:
		await road(p,"temple "+str(p))
		if not failed.is_empty() or not keep_eight(211,side):return
		if p==Vector2(557,-249):
			await transfer169()
			if not failed.is_empty() or not keep_eight(211,side):return
	await road(gate,"First Temple","door18")
	if not failed.is_empty() or not keep_eight(211,side):return
	if not ok(l.active and l.region==18 and l.kind=="city" and length_m-metres>=before.distance_to(gate)-2. and crossings>edges,"reach Mladkor on foot"):return
	await portable67()
	if not failed.is_empty() or not keep_eight(211,side):return
	await pair211(side,1-side)
	if not failed.is_empty():return
	print("CROSS211 ",side," ",snappedf(length_m-metres,.01)," m ",crossings-edges," edges ",reloads," DR34 ",taps," taps")
