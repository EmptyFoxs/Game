extends "cross252.gd"

# The keeper selected before the first journey must still be known after
# the return to the Citadel, even if the rescue changes the next vow.
func go():
	await start_eight(239,keeper252)

func keeper252(side:int):
	await keeper248(side)
	if not failed.is_empty():return
	var recipient:int=g.saga.promise(253)
	await pair249(side,1-side)
	if not failed.is_empty():return
	await road251(side)
	if not failed.is_empty():return
	await repair252(side)
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.deeds.get(239)==1-side and s.used_paths.get(246)==1-side and s.promise(253)==recipient and recipient==1-side,"keep both appointments across two journeys"):return
	if not ok(s.answers[252]==side and s.witness.history.get(986)==[35,Watch246.ROOMS[recipient],recipient],"rescue and the keeper are independent"):return
	print("KEEPER252 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
