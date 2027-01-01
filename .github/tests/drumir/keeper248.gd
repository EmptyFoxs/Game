extends "passage248.gd"

# Appoint the actual keeper on the previous page of the book. The route
# crosses the book shelf, the market, the nave and the district boundary.
func go():
	await start_eight(239,keeper248)

func keeper248(seed:int):
	await pair239(seed,1-seed)
	if not failed.is_empty():return
	var side:int=g.saga.promise(246)
	if not ok(side==1-seed and g.saga.deeds.get(239)==side,"keeper selected at the helmet"):return
	await passage248(seed)
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.used_paths.get(246)==side and s.witness.history.get(986)==[35,Watch246.ROOMS[side],side],"keeper answered in person"):return
	if not ok(s.witness.history.get(956)==[34,"city",seed] and s.witness.history.get(957)==[34,"dungeon",1-seed],"still on the rolls of the previous book"):return
	print("KEEPER248 ",side," ",reloads," DR34 ",taps," taps ",local_steps," steps ",underground," attacks")
