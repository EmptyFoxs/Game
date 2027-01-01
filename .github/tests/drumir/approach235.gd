extends "lash234.gd"

func go():
	await start_eight(234,approach235)

func approach235(side:int):
	await pair234(side,1-side)
	if not failed.is_empty():return
	var due:int=g.town.data.silver
	for trace in [bool(side),not bool(side)]:
		var pos:Vector2=l._pos()
		if trace!=g.saga.tracing:
			await menu_action("guide_saga")
			for cmd in ["saga_trace","saga_close"]:await press(cmd)
		if not failed.is_empty():return
		var site:String=l.saga_site()
		if not ok(site not in ["","exit",Lash234.SITES[0]] and l.sites.has(site) and l._pos().distance_to(pos)<.2 and w.travel_target==null,"a real destination near the wall "+site):return
		await portable67()
		if not failed.is_empty():return
		if not ok(l.region==34 and l.kind=="city" and g.saga.current()==235 and g.saga.tracing==trace and l.saga_site()==site and l._pos().distance_to(pos)<.2,"resume by the support"):return
		if trace:
			if not ok(site=="market","go to the market"):return
			await venue(site)
			if not failed.is_empty():return
			var task:String=l.saga_site()
			var inside:Vector2=l._pos()
			if not ok(l.kind=="market" and task not in ["","exit"] and l.sites.has(task) and not g.saga.ready(),"find the unfinished task "+task):return
			await portable67()
			if not failed.is_empty():return
			if not ok(l.kind=="market" and l.saga_site()==task and l._pos().distance_to(inside)<.2,"resume inside the market"):return
			await venue("exit")
		else:
			await station151(site)
			if not failed.is_empty():return
			if not ok(g.saga.witness.Bench235.stage(g.saga)==1 and l.near(site) and l.visitor=="Ноль Пятый" and not g.saga.ready(),"meet Zero Five without an automatic verdict"):return
			if g.page=="district":await press("guide_back")
			elif g.page=="saga":await press("saga_close")
		if not failed.is_empty():return
		if not ok(l.kind=="city" and g.saga.paid==235 and g.town.data.silver==due and not g.saga.ready() and not g.saga.main_count and not g.saga.trace_count and Lash234.result(g.saga,936)==side and Lash234.result(g.saga,937)==1-side,"no progress, transfer or second sample on entry"):return
	print("APPROACH235 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
