extends "path245.gd"

# Carry the actual market choice through the nave to the original letter.
# Neither promise can be seeded after leaving the Citadel.
func go():
	await start_eight(240,relay245)

func relay245(side:int):
	var future:int=g.saga.promise(246)
	await cross242(side)
	if not failed.is_empty():return
	if not ok(g.saga.promise(245)==side and g.saga.answers[240]==side,"which receipt did the player get at the market?"):return
	await pair243(side,1-side)
	if not failed.is_empty():return
	await journey244(side)
	if not failed.is_empty():return
	await pair244(side,1-side)
	if not failed.is_empty():return
	var history:Dictionary=g.saga.witness.history.duplicate(true)
	await path245(side)
	if not failed.is_empty():return
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.used_paths.get(245)==side and s.promise(246)==future and s.current()==246 and s.paid==246 and not w.travel_target,"mail and keeper remain independent after leaving the post"):return
	for k in history:
		if not ok(s.witness.history.get(k)==history[k],"mail cannot rewrite the nave "+str(k)):return
	print("RELAY245 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
