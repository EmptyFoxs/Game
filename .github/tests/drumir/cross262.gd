extends "palm262.gd"

func go():
	await start_eight(256,cross262)

func cross262(side:int):
	await cross259(side)
	if not failed.is_empty():return
	await finish262(side,OS.get_environment("WATCH260")=="1")

func finish262(side:int,pledged:bool):
	var previous:Dictionary=g.saga.witness.history.duplicate(true)
	var watch:int=g.saga.promise(260)
	await pair260(side,1-side,pledged)
	if not failed.is_empty():return
	await pair261(side,1-side)
	if not failed.is_empty():return
	var print_side:=1-side if pledged else side
	await pair262(1-side,print_side)
	if not failed.is_empty():return
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(l.active and l.region==0 and l.kind=="city" and s.current()==263 and not s.ready() and not w.travel_target and s.paid==263,"no teleport or credit for the next task"):return
	if not ok(s.promise(260)==watch and s.used_paths.get(260,-1)==(watch if pledged else -1) and s.answers[261]==side,"honour the hour and Tanya's independent answer"):return
	for k in previous:
		if not ok(s.witness.history.get(k)==previous[k],"retain pre-letter evidence "+str(k)):return
	for row in [[1042 if pledged else 1040,watch if pledged else side],[1041,1-side],[1044,side],[1045,1-side],[1048,1-side],[1049,print_side]]:
		if not ok(s.witness.history.get(row[0],[-1,"",-1])[2]==row[1] and not s.witness.progress.has(row[0]),"independent outcome "+str(row)):return
	if not space185([Letter260.SITES[1],Tanya261.SITES[0],Tanya261.SITES[1],Palm262.SITES[0]]):return
	print("CROSS262 ",side," pledged ",pledged," hour ",watch," ",taps," taps ",reloads," DR34 ",local_steps," steps")
