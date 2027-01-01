extends "passage234.gd"

# Revisit the same Citadel with the original ransom, permit and mine records.
func go():
	await start_eight(223,round_trip234)

func round_trip234(side:int):
	await road226(side)
	if not failed.is_empty():return
	for task:Callable in [pair226,pair227]:
		await task.call(side,1-side)
		if not failed.is_empty():return
	if side:await vow228(side)
	else:await pair228(side,1-side)
	if not failed.is_empty():return
	var before:Dictionary=g.saga.witness.history.duplicate(true)
	await passage234(side)
	if not failed.is_empty():return
	var s=g.saga
	for key in before:
		if not ok(s.witness.history.get(key)==before[key],"the second crossing changed "+str(key)):return
	if not ok(s.paid==235 and s.current()==235 and s.promise(228)==side and s.promise(239)==side,"the two promises survive the round trip"):return
	if not ok(l.kind=="city" and l.region==34 and w.travel_target==null and not s.ready(),"no credit for the missing wall"):return
	print("RETURN234 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks ",snappedf(length_m,.01)," m")
