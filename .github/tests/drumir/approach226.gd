extends "road226.gd"

# The gate does not consume the permit. Walk into each room, interrupt
# there, then return to the gate with the same lead and the same hero.
func go():
	await start_eight(223,approach226)

func approach226(side:int):
	await road226(side)
	if not failed.is_empty():return
	var balance:int=g.town.data.silver
	for tracing in [bool(side),not bool(side)]:
		var site:="forge" if tracing else "market"
		var origin:Vector2=l._pos()
		if tracing!=g.saga.tracing:
			await menu_action("guide_saga")
			for cmd in ["saga_trace","saga_close"]:await press(cmd)
		if not failed.is_empty() or not intact226(side):return
		if not ok(l.saga_site()==site and l._pos().distance_to(origin)<.2,"find the other workshop without changing position"):return
		await venue(site)
		if not failed.is_empty() or not intact226(side):return
		var feet:Vector2=l._pos()
		var task:String=l.saga_site()
		if not ok(l.kind==site and l.region==12 and g.page=="" and task!="" and task!="exit" and l.sites.has(task),"a nearby task remains inside "+str([site,g.page,task,l.sites.keys()])):return
		await portable67()
		if not failed.is_empty() or not intact226(side):return
		if not ok(l.kind==site and l.region==12 and l._pos().distance_to(feet)<.2 and l.saga_site()==task and g.saga.tracing==tracing,"same unfinished task after DR34"):return
		await venue("exit")
		if not failed.is_empty() or not intact226(side):return
		if not ok(l.kind=="city" and g.town.data.silver==balance,"no reward on entry or exit"):return
	print("APPROACH226 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
