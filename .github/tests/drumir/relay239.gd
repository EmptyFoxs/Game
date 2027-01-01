extends "cross239.gd"

func go():
	await start_eight(229,relay239)

func relay239(side:int):
	for task:Callable in [cross231,cross234,cross237]:
		await task.call(side)
		if not failed.is_empty():return
	await pair238(side,1-side)
	if not failed.is_empty():return
	await vow239(side)
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.answers[230]==side and s.used_paths.get(239)==side and s.promise(246)==1-side and s.current()==240 and s.paid==240 and not w.travel_target,"Che's signature, relief and keeper survive into book IX"):return
	print("RELAY239 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
