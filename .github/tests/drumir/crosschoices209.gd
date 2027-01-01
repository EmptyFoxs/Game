extends "thread209.gd"

# Cross the two previously matching method/trace pairs. Keep the same
# campaign, real district and portable saves for all three assignments.
func go():
	await start_frontier(207,crossed)

func crossed(side:int):
	var clue:=1-side
	# Do the signals before the gate in both runs. The second run takes
	# the healer route while the player chooses to guard the Stone.
	await signal207(clue)
	if not failed.is_empty():return
	await passage207(side)
	if not failed.is_empty():return
	var place:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.answers[207]==side and g.saga.traces[207]==side and l._pos().distance_to(place)<.2,"recipient does not determine the vow"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.echo(208)==Seraph207.AFTER[side]+" "+Seraph207.SIGNS[clue],"two different entries on the arch"):return
	await charcoal208(clue)
	if not failed.is_empty():return
	await rescue208(side)
	if not failed.is_empty():return
	place=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==209 and l._pos().distance_to(place)<.2,"collect on the castle floor"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.echo(209)==Ember208.AFTER[side]+" "+Ember208.SIGNS[clue],"preserve the other inscription"):return
	await venue("exit")
	await palm209(clue)
	if not failed.is_empty():return
	await ring209(side)
	if not failed.is_empty():return
	place=l._pos()
	await press("saga_pick0")
	await press("saga_next")
	if not ok(g.saga.view=="shelf" and g.saga.selected==7 and l._pos().distance_to(place)<.2,"the choice of volume stays with the player"):return
	for cmd in ["saga_play","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==210 and s.paid==210 and l.region==30 and l.kind=="dungeon","new book stays below the Citadel"):return
	for id in range(207,210):
		if not ok(s.witness.history[4*id][2]==side and s.witness.history[4*id+1][2]==clue and s.traces.get(id)==side,"crossed outcomes persist "+str(id)):return
	print("CROSSCHOICES209 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
