extends "cross237.gd"

func go():
	await start_eight(232,passage237)

# The two heroes take opposite routes. The watchman's promise and the
# samples from the gate must survive a second descent into the nave.
func passage237(side:int):
	await cross234(side)
	if not failed.is_empty():return
	var prior:Dictionary=g.saga.witness.history.duplicate(true)
	await cross237(side)
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.promise(239)==side and s.paid==238 and s.current()==238,"promise retained for the final patrol"):return
	for key in prior:
		if not ok(s.witness.history.get(key)==prior[key],"record survived the return "+str(key)):return
	for id in range(232,238):
		if not ok(s.witness.history.has(4*id) and s.witness.history.has(4*id+1),"both records on the same profile "+str(id)):return
	print("PASSAGE237 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks ",snappedf(length_m,.01)," m")
