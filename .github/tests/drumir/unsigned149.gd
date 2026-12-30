extends "mixed149.gd"

# Returning to the city without giving testimony must not erase material work.
func answer149(_side:int):
	await press("saga_trace")
	if not ok(g.saga.decision<0 and not g.saga.tracing,"no testimony"):return

func detour149(side:int):
	await super.detour149(side)
	if not failed.is_empty():return
	if not ok(not g.saga.traces.has(149) and g.saga.fittings.archive.get(299)==side,"keep the work without adding testimony"):return
	await venue("dungeon")
	await transfer_wax149()
	var f=g.saga.fittings
	if not ok(l.sites.has(f.MARK),"mark exists on return"):return
	await approach77(f.MARK)
	ok(g.notice==Wax.MEMO[side] and g.saga.paid==150,"material clue survives an unsigned account")
