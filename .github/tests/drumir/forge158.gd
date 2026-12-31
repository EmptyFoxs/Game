extends "road158.gd"

# Visit the forge before the meeting. Test a cold and an overheated strike.
func errand158(side:int,proof:String):
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(l.saga_site()=="forge","route to Aule's forge"):return
	await venue("forge")
	if not ok(l.kind=="forge" and not g.saga.ready(),"enter the forge on foot"):return
	await inspect_vessel()
	if not failed.is_empty():return
	await press("saga_sign_strike")
	if not ok(not g.saga.ready(),"cold strike"):return
	await press("saga_sign_bellows")
	await press("saga_sign_bellows")
	if side:
		await press("saga_sign_bellows")
		await press("saga_sign_strike")
		if not ok(not g.saga.ready(),"overheated strike"):return
		await press("saga_sign_douse")
		await press("saga_sign_douse")
	await press("saga_sign_strike")
	if not ok(g.saga.ready() and not g.saga.main_count,"working metal cannot finish the meeting"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	await venue("exit")
	if not ok(l.active and l.kind=="city" and g.saga.decision==side and g.saga.echo(158)==proof,"keep both earlier outcomes"):return
