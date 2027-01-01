extends "oathroute228.gd"

# Keep the same hero from the choice at the door to the envoy in Eldorado.
# The chosen name is independent of how the earlier debt was paid.
func go():
	await start_eight(221,shadow228)

func shadow228(side:int):
	await pair221(1-side,side)
	if not failed.is_empty():return
	await vow222(side)
	if not failed.is_empty():return
	await road226(1-side)
	if not failed.is_empty():return
	await oathroute228(1-side)
	if not failed.is_empty():return
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==229 and s.used_paths.get(222)==side and s.used_paths.get(228)==1-side,"separate promises from a single gate crossing"):return
	if not ok(s.witness.history.get(890)==[34,"city",side] and s.witness.history.get(914)==[12,"city",1-side] and not s.witness.history.has(888) and not s.witness.history.has(912),"the courier and envoy have different records, no credit for unused ways"):return
	if not ok(s.echo(229).contains(Vow228.AFTER[1-side]) and not s.ready() and w.travel_target==null,"the corrected tribute remains visible at the distributor"):return
	print("SHADOW228 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
