extends "spark252.gd"

# Deliberately leave both jobs unfinished. Neither a room transition nor
# changing the tracked job may consume the choices stored for the other job.
func go():
	await start_eight(252,switch252)

func track252(trace:bool,route:String):
	var feet:Vector2=l._pos()
	var room:String=l.kind
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not failed.is_empty():return
	if not ok(g.saga.tracing==trace and l.kind==room and not w.travel_target and feet.distance_to(l._pos())<.2,"switch jobs in place"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.region==34 and l.kind==room and feet.distance_to(l._pos())<.2 and not w.travel_target,"DR34 stays by the unfinished tool"):return
	ok(g.saga.tracing==trace and l.saga_site()==route and g.saga.paid==252 and not g.saga.ready() and not g.saga.receipt,"restore route "+str([route,l.saga_site(),g.saga.tracing]))

func switch252(side:int):
	var cell:String=Spark252.SITES[0]
	var arc:String=Spark252.SITES[1]
	var clue:=1-side
	await venue("dungeon")
	if not failed.is_empty() or not space185([cell]):return
	if not l.done("chest"):await use130("chest")
	if not ok(l.done("chest") and l.saga_site()==cell and not g.saga.main_count,"open the actual chest first"):return
	await choose252(false,side)
	if not failed.is_empty():return
	var p:Vector2=l.sites[cell].pos
	steer180(p if side else p+Vector2.DOWN*.56)
	for j in 180:
		if l.sites[cell].ready:break
		frame_inside()
	await press("nearby")
	await reload252(1008,cell,p,4+side)
	if not failed.is_empty():return
	await track252(true,"exit")
	if not failed.is_empty():return
	if not ok(not l.sites.has(cell) and l.done("chest") and Spark252.stage(g.saga)==4+side,"leave without resetting the open chest or the chosen rescue"):return
	await venue("exit")
	if not failed.is_empty() or not space185([arc]):return
	await choose252(true,clue)
	if not failed.is_empty():return
	var q:Vector2=l.sites[arc].pos
	if clue:
		steer180(q+Vector2.DOWN*.56)
		steer180(q+Vector2.LEFT*.56)
	else:
		steer180(q+Vector2.LEFT*.57)
		for j in 170:
			if l.sites[arc].ready:break
			frame_inside()
	await press("nearby")
	await reload252(1009,arc,q,4+clue)
	if not failed.is_empty():return
	await track252(false,"dungeon")
	if not failed.is_empty():return
	if not ok(not l.sites.has(arc) and Spark252.stage(g.saga)==4+side and Spark252.stage(g.saga,1009)==4+clue and not g.saga.main_count and not g.saga.trace_count,"both incomplete jobs survive the switch"):return
	await venue("dungeon")
	if not failed.is_empty() or not space185([cell]):return
	if not ok(l.done("chest") and l.saga_site()==cell and l.sites[cell].pos.distance_to(p)<.01 and not g.saga.ready(),"return to the original cell without another chest action"):return
	await use130(cell)
	if not ok(not g.saga.ready() and Spark252.stage(g.saga)==4+side,"walking up does not discharge the cell"):return
	if side:
		steer180(p+Vector2.LEFT*.56)
		steer180(p+Vector2.RIGHT*.56)
		steer180(p)
	else:
		steer180(p+Vector2.UP*.56)
		steer180(p+Vector2.DOWN*.56)
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and Spark252.result(g.saga,1008)==side and Spark252.stage(g.saga,1009)==4+clue and not g.saga.trace_count,"only the cell is done"):return
	await track252(true,"exit")
	if not failed.is_empty():return
	await venue("exit")
	if not failed.is_empty() or not space185([arc]):return
	if not ok(l.saga_site()==arc and l.sites[arc].pos.distance_to(q)<.01 and l.sites[arc].sparks[0].visible==bool(clue),"first spark or copper joint survives the detour"):return
	await station151(arc)
	if not ok(not g.saga.ready() and Spark252.stage(g.saga,1009)==4+clue,"returning does not finish the trap"):return
	if clue:
		for point in [Vector2.LEFT,Vector2.UP,Vector2.RIGHT]:steer180(q+point*.56)
	else:
		steer180(q+Vector2.RIGHT*.57)
		for j in 170:
			if l.sites[arc].ready:break
			frame_inside()
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and Spark252.result(g.saga,1009)==clue,"finish the original trap"):return
	await press("saga_watch" if clue else "saga_care")
	if not ok(g.saga.decision==clue and g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","independent support decision"):return
	var due:int=g.town.data.silver+g.saga.silver(252)
	for cmd in ["saga_pick0","saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==253 and s.paid==253 and s.answers[252]==side and s.traces.get(252)==clue and g.town.data.silver==due and not w.travel_target,"pay once after resuming both jobs"):return
	if not ok(s.echo(253).contains(Spark252.AFTER[side]) and s.echo(253).contains(Spark252.SIGNS[clue]),"both world outcomes survive"):return
	print("SWITCH252 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
