extends "bread258.gd"

func go():
	await start_eight(258,switch258)

func pause258(i:int,side:int):
	var key:String=Bread258.SITES[i]
	await venue(Bread258.ROOMS[i])
	if not failed.is_empty() or not space185([key]):return
	await station151(key)
	if not failed.is_empty():return
	var p:Vector2=l.sites[key].pos
	steer180(p+Vector2.RIGHT*(.56 if side else -.56))
	await press("nearby")
	await restore258(i,p,2+side)

func change258(i:int):
	var feet:Vector2=l._pos()
	var old:String=Bread258.SITES[1-i]
	var finished:bool=Bread258.result(g.saga,1033-i)>=0
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not failed.is_empty():return
	if not ok(l.kind==Bread258.ROOMS[1-i] and g.saga.tracing==bool(i) and feet.distance_to(l._pos())<.2 and not w.travel_target,"select the other address without moving"):return
	if not ok(l.saga_site()=="exit" and l.sites.has(old)==finished and not g.saga.ready(),"only completed stations remain on switching jobs"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.saga_site()=="exit" and l.sites.has(old)==finished and feet.distance_to(l._pos())<.2 and not g.saga.ready(),"restore the route out of the room"):return
	await venue("exit")
	if not failed.is_empty():return
	if not ok(l.kind=="city" and l.saga_site()==Bread258.ROOMS[i] and not w.travel_target,"return through the district"):return

func switch258(side:int):
	var wallet:int=g.town.data.silver
	var ledger:Dictionary=g.saga.witness.history.duplicate(true)
	var clue:=1-side
	for i in 2:
		await pause258(i,clue if i else side)
		if not failed.is_empty():return
		await change258(1-i)
		if not failed.is_empty():return
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(Bread258.stage(s)==2+side and Bread258.stage(s,1033)==2+clue and s.paid==258 and s.witness.history==ledger and not s.main_count and not s.trace_count,"keep both unfinished orders and no testimony"):return
	for i in 2:
		var key:String=Bread258.SITES[i]
		if i:await change258(i)
		await venue(Bread258.ROOMS[i])
		if not failed.is_empty() or not space185([key]):return
		var p:Vector2=l.sites[key].pos
		await station151(key)
		if not failed.is_empty():return
		steer180(p+Vector2.RIGHT*(.56 if (clue if i else side) else -.56))
		await restore258(i,p,2+(clue if i else side))
		if not failed.is_empty():return
		if i:await market258(clue,p)
		else:await bowl258(side,p)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.paid==258 and not g.saga.receipt and g.town.data.silver==wallet and g.saga.decision==side,"both orders finished before payment"):return
	await press("saga_pick0")
	var due:int=wallet+g.saga.silver(258)
	if not ok(g.saga.receipt and g.saga.paid==259 and g.town.data.silver==due,"one payment after resuming both orders"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==259 and Bread258.result(g.saga,1032)==side and Bread258.result(g.saga,1033)==clue and g.saga.traces.get(258)==side and g.town.data.silver==due,"retain both results and no extra coin"):return
	print("SWITCH258 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
