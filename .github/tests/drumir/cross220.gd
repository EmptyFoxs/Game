extends "cross218.gd"

# One hero keeps every choice and the original dungeon state on this route.
func cross213(side:int):
	await super.cross213(side)
	if not failed.is_empty():return
	await supper220(side)
	if not failed.is_empty():return
	if not ok(g.saga.promise(222)==1-side and not g.saga.used_paths.has(212),"save the Shadow decision for the Citadel"):return
	for id in range(212,221):
		if not ok(g.saga.witness.history[4*id][2]==side and g.saga.witness.history[4*id+1][2]==1-side and g.saga.traces.get(id)==side,"all nine reports after the road "+str(id)):return
	print("CROSS220 ",side," ",snappedf(length_m,.01)," m ",crossings," edges ",reloads," DR34 ",taps," taps ",underground," attacks")

func supper220(side:int):
	await pair219(side,1-side)
	if not failed.is_empty():return
	await pair220(side,1-side)
	if not failed.is_empty():return
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(l.active and l.kind=="city" and l.region==8 and s.current()==221 and s.paid==221 and not s.ready() and w.travel_target==null,"the Citadel still requires a walk"):return
	if not ok(s.promise(220)==side and not s.used_paths.has(220) and not s.witness.history.has(882),"dinner without spending the earlier promise"):return
	print("SUPPER220 ",side," ",reloads," DR34 ",taps," taps ",underground," attacks")
