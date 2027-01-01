extends "bench235.gd"

func go():
	await start_eight(235,shift235)

func switch235(trace:bool):
	var p:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing==trace and p.distance_to(l._pos())<.2 and not g.saga.ready() and w.travel_target==null,"change leads at the bench without travel"):return
	await portable67()
	if not failed.is_empty():return
	ok(l.region==34 and l.kind=="city" and g.saga.tracing==trace and p.distance_to(l._pos())<.2,"restore chosen lead on the square")

func shift235(side:int):
	var keys:=Bench235.SITES
	var city:String=keys[side]
	var market:String=keys[4-side]
	await station151("companion")
	await station151(city)
	if not ok(Bench235.stage(g.saga)==2+side,"pick bread or stone"):return
	await switch235(true)
	if not failed.is_empty() or not ok(l.saga_site()=="market" and not l.sites.has(city),"leave the tool on the square"):return
	await venue("market")
	await station151(keys[2])
	await station151(market)
	if not ok(Bench235.stage(g.saga,941)==3-side and Bench235.stage(g.saga)==2+side and not g.saga.ready(),"hold two different tools"):return
	await venue("exit")
	await switch235(false)
	if not failed.is_empty() or not ok(l.saga_site()==city and l.sites[city].part.visible and not l.sites.has(market),"restore bread or hammer instead of the market tool"):return
	await station151(city)
	if not failed.is_empty():return
	var p:Vector2=l.sites[city].pos
	var dir:=Vector2.RIGHT*(.62 if side else -.62)
	steer180(p+dir)
	if side:await press("nearby")
	steer180(p-dir)
	await press("nearby")
	if side:
		if not ok(Bench235.stage(g.saga)==4 and not g.saga.ready(),"keep the rubbing on the way back"):return
		await portable67()
		if not failed.is_empty():return
		await station151(keys[0])
	if not ok(g.page=="saga" and Bench235.result(g.saga,940)==side and Bench235.result(g.saga,941)<0,"only the wall is solved"):return
	await press("saga_close")
	await switch235(true)
	if not failed.is_empty():return
	await venue("market")
	if not ok(l.saga_site()==market and l.sites[market].part.visible and Bench235.stage(g.saga,941)==3-side and g.saga.paid==235 and not g.saga.ready(),"resume the unfinished debt without payment"):return
	print("SHIFT235 ",side," ",reloads," DR34 ",taps," taps ",local_steps," steps")
