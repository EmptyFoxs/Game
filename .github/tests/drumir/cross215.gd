extends "cross213.gd"

# Reuse one real hero and one set of dungeon marks for all four jobs.
func cross213(side:int):
	await super.cross213(side)
	if not failed.is_empty():return
	await pair214(side,1-side)
	if not failed.is_empty():return
	await pair215(side,1-side)
	if not failed.is_empty():return
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(l.active and l.kind=="city" and l.region==16 and s.current()==216 and s.paid==216 and not s.ready() and w.travel_target==null,"manual exit from the city is still required"):return
	if not ok(s.promise(222)==1-side and not s.used_paths.has(212) and s.answers[211]==side,"independent Shadow decision"):return
	for id in range(212,216):
		if not ok(s.witness.history[4*id][2]==side and s.witness.history[4*id+1][2]==1-side and s.traces.get(id)==side,"keep both physical results "+str(id)):return
	print("CROSS215 ",side," ",snappedf(length_m,.01)," m ",crossings," edges ",reloads," DR34 ",taps," taps ",underground," attacks")
