extends "power229.gd"

func go():
	await start_eight(229,shift229)

func turn229(trace:bool):
	var feet:Vector2=l._pos()
	if g.saga.tracing!=trace:
		await menu_action("guide_saga")
		for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(l.kind=="city" and g.saga.tracing==trace and not g.saga.ready() and feet.distance_to(l._pos())<.2 and w.travel_target==null,"change the lead on foot in the square"):return
	await portable67()
	if not failed.is_empty():return
	ok(g.saga.tracing==trace and l.kind=="city" and l.region==12 and feet.distance_to(l._pos())<.2 and l.saga_site()==("forge" if trace else "dungeon"),"restore the district and destination")

func charge229(side:int):
	var keys:=Power229.SITES
	await venue("dungeon")
	if not ok(Power229.room(l) and l.sites.has_all(keys.slice(0,2)),"enter beside the drive"):return
	if not l.done("secret"):await use130("secret")
	await use130(keys[0])
	await use130(keys[side])
	if not ok(Power229.stage(g.saga)==2+2*side and l.done("secret"),"choose the drive"):return
	var item:Dictionary=l.sites[keys[side]]
	if side:
		steer180(item.pos+Power229.PLATE)
		for j in 100:
			if item.ready:break
			frame_inside()
	else:
		for j in 27:steer180(item.pos+Vector2.RIGHT.rotated(TAU*j/24.)*.64)
	if not ok(item.ready and l.nearest()==keys[side],"reach the coupling point"):return
	await press("nearby")
	if not ok(Power229.stage(g.saga)==3+2*side and not g.saga.ready(),"leave the drive charged but uncoupled"):return
	await venue("exit")

func leave_coin229(clue:int):
	var k:String=Power229.SITES[2]
	await venue("forge")
	await station151(k)
	if not ok(Power229.stage(g.saga,917)==1,"inspect the coin"):return
	steer180(l.sites[k].pos+Vector2.RIGHT*(.62 if clue else -.62))
	await press("nearby")
	if not clue:
		frame_inside()
		await press("nearby")
	if not ok(Power229.stage(g.saga,917)==3+clue and not g.saga.ready(),"leave the wire loose or the die raised"):return
	await venue("exit")

func finish_coin229(clue:int):
	var k:String=Power229.SITES[2]
	await venue("forge")
	if not ok(l.saga_site()==k and Power229.stage(g.saga,917)==3+clue,"resume the same unfinished job"):return
	await station151(k)
	if g.page=="":
		var item:Dictionary=l.sites[k]
		if clue:
			for j in 220:
				if item.ready:break
				frame_inside()
		else:steer180(item.pos+Vector2.RIGHT*.62)
		if not ok(item.ready and l.nearest()==k,"reach the punch or the right post"):return
		await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and Power229.result(g.saga,917)==clue,"finish only the copper"):return
	await press("saga_care" if clue else "saga_watch")
	ok(not g.saga.tracing and g.saga.decision==1-clue,"support remains separate from the coin")

func shift229(side:int):
	var clue:=1-side
	var silver:int=g.town.data.silver
	var order:=[bool(side),not bool(side)]
	for trace in order:
		await turn229(trace)
		if not failed.is_empty():return
		if trace:await leave_coin229(clue)
		else:await charge229(side)
		if not failed.is_empty():return
	await portable67()
	if not failed.is_empty():return
	if not ok(Power229.stage(g.saga)==3+2*side and Power229.stage(g.saga,917)==3+clue and not g.saga.main_count and not g.saga.trace_count and not g.saga.receipt,"DR34 keeps two independent unfinished tools"):return
	for trace in order:
		await turn229(trace)
		if not failed.is_empty():return
		if trace:await finish_coin229(clue)
		else:
			await venue("dungeon")
			var key:String=Power229.SITES[0]
			if not ok(l.done("secret") and l.saga_site()==key and Power229.stage(g.saga)==3+2*side,"same grille and stored energy after the forge"):return
			await use130(key)
			if not ok(g.page=="saga" and g.saga.ready() and Power229.result(g.saga,916)==side,"couple the old drive without charging again"):return
		if not failed.is_empty():return
		if trace==order[0]:
			if not ok(Power229.stage(g.saga,916 if trace else 917)==(3+2*side if trace else 3+clue) and g.saga.paid==229 and g.town.data.silver==silver,"other job remains unfinished and unpaid"):return
			await press("saga_close")
			await venue("exit")
	if not ok(g.saga.ready() and g.saga.encounter()[0]=="read" and not g.saga.receipt and g.town.data.silver==silver,"both jobs before one report"):return
	var due:int=silver+g.saga.silver(229)
	await press("saga_pick0")
	if not ok(g.saga.paid==230 and g.saga.receipt and g.town.data.silver==due,"report paid once"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==230 and s.answers[229]==-1 and s.traces.get(229)==1-clue and Power229.result(s,916)==side and Power229.result(s,917)==clue and g.town.data.silver==due,"crossed outcomes and silver after DR34"):return
	print("SHIFT229 ",side,"/",clue," ",reloads," DR34 ",taps," taps ",local_steps," steps")
