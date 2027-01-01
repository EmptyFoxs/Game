extends "vow212.gd"

# Only the entry before the wizard is staged. The name/number comes
# from a decision in 205 after leaving the actual dungeon.
func go():
	await start_frontier(205,from_wizard)

func from_wizard(side:int):
	await spirit205(side)
	if not failed.is_empty():return
	await reach206(side)
	if not failed.is_empty():return
	await soul206(side)

func journey211(side:int):
	await super.journey211(side)
	if not failed.is_empty():return
	if not ok(g.saga.promise(212)==1-side and g.saga.deeds.get(205)==1-side and g.saga.promise(220)==side,"two separate promises from the wizard and the runner"):return
	await vow212(1-side)
	if not failed.is_empty():return
	if not ok(g.saga.current()==213 and g.saga.promise(220)==side and g.saga.promise(222)==side and g.saga.used_paths.get(212)==1-side,"answers cross three towns without changing the runner"):return
	print("THROUGH212 ",side," ",snappedf(length_m,.01)," m ",crossings," edges ",reloads," DR34 ",taps," taps")
