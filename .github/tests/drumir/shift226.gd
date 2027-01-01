extends "ore226.gd"

func go():
	await start_eight(226,shift226)

func turn226(trace:bool):
	var feet:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing==trace and feet.distance_to(l._pos())<.2 and not g.saga.ready() and l.kind=="city" and w.travel_target==null,"no automatic travel to the other workshop"):return
	await portable67()
	if not failed.is_empty():return
	ok(g.saga.tracing==trace and feet.distance_to(l._pos())<.2 and l.saga_site()==("forge" if trace else "market"),"keep the chosen shop in the square")

func shift226(side:int):
	var keys:=Ore226.SITES
	var silver:int=g.town.data.silver
	await venue("market")
	await station151(keys[0])
	await station151(keys[1+side])
	var item:Dictionary=l.sites[keys[1+side]]
	if side:
		steer180(item.pos+Vector2.LEFT*.77)
		for j in 340:
			if item.ready:break
			frame_inside()
	else:steer180(item.pos+Vector2(0.,.11))
	await press("nearby")
	var half:=3+2*side
	if not ok(Ore226.stage(g.saga)==half,"split the ingot or dispatch one cart"):return
	await venue("exit")
	await turn226(true)
	if not failed.is_empty():return
	await venue("forge")
	await station151(keys[3])
	await station151(keys[5-side])
	if not ok(Ore226.stage(g.saga,905)==3-side,"pick the other assay"):return
	await venue("exit")
	await turn226(false)
	if not failed.is_empty():return
	await venue("market")
	if not ok(Ore226.stage(g.saga)==half and l.saga_site()==keys[1+side],"resume the unpaid half"):return
	item=l.sites[keys[1+side]]
	if side:
		steer180(item.pos+Vector2.RIGHT*.77)
		for j in 340:
			if item.ready:break
			frame_inside()
	else:steer180(item.pos+Vector2(.63,.11))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and Ore226.result(g.saga,904)==side and Ore226.stage(g.saga,905)==3-side and g.town.data.silver==silver,"the other workshop stays unfinished"):return
	await press("saga_close")
	await venue("exit")
	await turn226(true)
	if not failed.is_empty():return
	await venue("forge")
	if not ok(l.saga_site()==keys[5-side] and Ore226.stage(g.saga,905)==3-side and g.saga.paid==226 and g.saga.main_count==1 and not g.saga.trace_count and not g.saga.receipt,"assay remembers the chosen tool"):return
	print("SHIFT226 ",side," ",reloads," DR34 ",taps," taps ",local_steps," steps")
