extends "cross255.gd"

# Start before choosing the keeper. Do not seed either appointment.
func go():
	await start_eight(246,ruby255)

func ruby255(side:int):
	await pair246(side,1-side)
	if not failed.is_empty():return
	await finish248(side,1-side)
	if not failed.is_empty():return
	await pair249(side,1-side)
	if not failed.is_empty():return
	await road251(side)
	if not failed.is_empty():return
	await cross255(side,true)
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.deeds.get(246)==1-side and s.used_paths.get(253)==1-side and s.answers[252]==side,"the rescue does not pick the keeper"):return
	if not ok(s.witness.history.get(1014)==[34,s.witness.Vow253.ROOMS[1-side],1-side] and s.deeds.get(255)==1-side,"keeper and hour across the road"):return
	print("RUBY255 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
