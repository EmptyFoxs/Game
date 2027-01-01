extends "vow210.gd"

# Arrive at the promise with a decision made at the actual gate in 200.
# Follow both convoys from the Valley of Fear, with no further fixture.
func go():
	await start_frontier(200,gate200)

func journey211(side:int):
	if not ok(g.saga.answers[200]==side and g.saga.promise(210)==side and g.saga.witness.history.get(800)==[17,"city",side],"a decision from the valley reached the dead"):return
	if not ok(g.saga.promise(212)==1-side and g.saga.completed(6)==30,"the wizard's decision is independent"):return
	await vow210(side)
	if not failed.is_empty():return
	if not ok(g.saga.current()==211 and g.saga.promise(220)==side and g.saga.promise(212)==1-side,"distinct consequences survive a return"):return
	print("THROUGH211 ",side," ",snappedf(length_m,.01)," m ",crossings," edges ",reloads," DR34 ",taps," taps")
