extends "deal224.gd"

func go():
	await start_eight(224,shift224)

func swap224(tracing:bool):
	var feet:Vector2=l._pos()
	var balance:int=g.town.data.silver
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	for reload in 2:
		if reload:await portable67()
		if not failed.is_empty():return
		var s=g.saga
		if not ok(l.kind=="city" and l.region==34 and l._pos().distance_to(feet)<.2 and w.travel_target==null,"switch on the square without moving"):return
		if not ok(s.tracing==tracing and not s.ready() and not s.receipt and not s.main_count and not s.trace_count and s.paid==224 and g.town.data.silver==balance,"no credit for switching"):return
		for key in Deal224.SITES.slice(0,3):
			if not ok(l.sites.has(key)!=tracing,"only the active lead gets a button "+key):return

func shift224(side:int):
	var keys:=Deal224.SITES
	await station151(keys[0])
	await station151(keys[1+side])
	if not failed.is_empty():return
	var street:=2+2*side
	var vault:=2+2*(1-side)
	if not ok(Deal224.stage(g.saga)==street,"leave the bait or the glass"):return
	await swap224(true)
	if not failed.is_empty():return
	await venue("dungeon")
	if not l.done("chest"):await use130("chest")
	await use130(keys[3])
	await use130(keys[5-side])
	if not failed.is_empty():return
	if not ok(Deal224.stage(g.saga,897)==vault,"pause at the first lock or the spool"):return
	fight_inside()
	await venue("exit")
	for tracing in [false,true]:
		await swap224(tracing)
		if not failed.is_empty():return
		if not ok(Deal224.stage(g.saga)==street and Deal224.stage(g.saga,897)==vault and Deal224.result(g.saga,896)<0 and Deal224.result(g.saga,897)<0,"two independent unfinished leads"):return
	await venue("dungeon")
	if not ok(l.done("chest") and l.saga_site()==keys[5-2*side],"revisit the opened chest and pick up exactly where we stopped"):return
	if side:
		await use130(keys[3])
		await use130(keys[4])
	else:
		await use130(keys[5])
		# Walking to the spool also pulls the thread. Recover if taut on arrival.
		if Deal224.stage(g.saga,897)==1:
			await use130(keys[5])
		if not g.saga.ready():
			for j in 260:
				if l.sites[keys[5]].ready:break
				frame_inside()
			await press("nearby")
	if not ok(g.saga.ready() and g.page=="saga" and Deal224.result(g.saga,897)==1-side,"resume the interrupted evidence"):return
	await press("saga_care" if side==0 else "saga_watch")
	await press("saga_close")
	await venue("exit")
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.paid==224 and not g.saga.tracing and g.saga.decision==side and not g.saga.ready() and Deal224.result(g.saga,897)==1-side and Deal224.stage(g.saga)==street,"complete only the clue and keep the other half"):return
	print("SHIFT224 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
