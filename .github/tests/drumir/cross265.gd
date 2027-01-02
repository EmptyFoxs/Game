extends "key265.gd"

func go():
	await start_eight(262,cross265)

func cross265(side:int):
	await pair262(1-side,side)
	if not failed.is_empty():return
	var earlier:Dictionary=g.saga.witness.history.duplicate(true)
	await pair263(side,1-side)
	if not failed.is_empty():return
	await pair264(1-side,side)
	if not failed.is_empty():return
	# Each pair verifies its payout immediately. The first descent also grants combat loot.
	var balance:int=g.town.data.silver+g.saga.silver(265)
	await pair265(side,1-side)
	if not failed.is_empty():return
	var feet:Vector2=l._pos()
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==266 and s.active and s.paid==266 and not s.ready() and g.town.data.silver==balance,"one payment each, no credit for the road ahead"):return
	if not ok(l.active and l.kind=="city" and l.region==0 and not w.travel_target and feet.distance_to(l._pos())<.24,"stay in the square across reopen"):return
	if not ok(s.promise(267)==side and s.answers[265]==side,"keep the horn and messenger decisions separate"):return
	for k in earlier:
		if not ok(earlier[k]==s.witness.history.get(k),"preserve earlier sites "+str(k)):return
	for pair in [[1052,side],[1053,1-side],[1056,1-side],[1057,side],[1060,side],[1061,1-side]]:
		if not ok(s.witness.history.get(pair[0],[-1,"",-1])[2]==pair[1] and not s.witness.progress.has(pair[0]),"permanent testimony "+str(pair)):return
	if not space185([Letter260.SITES[1],Tanya261.SITES[0],Tanya261.SITES[1],Palm262.SITES[0],Key265.SITES[0]]):return
	await venue("inn")
	if not failed.is_empty():return
	if not space185([Ash263.SITES[1],Key265.SITES[1]]):return
	for station in [Ash263.SITES[1],Key265.SITES[1]]:
		await station151(station)
		if not failed.is_empty():return
		if not ok(s.paid==266 and not s.ready() and not w.travel_target and g.town.data.silver==balance,"return to both parts of the inn without reward"):return
	await venue("exit")
	print("CROSS265 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
