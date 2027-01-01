extends "ember208.gd"

const Thread209=preload("res://saga/thread209.gd")

func ember208(side:int):
	await super.ember208(side)
	if failed.is_empty():await thread209(side)

func palm209(side:int):
	var keys:=Thread209.SITES
	if g.page!="saga":await menu_action("guide_saga")
	var here:Vector2=l._pos()
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(here)<.2 and not g.saga.ready(),"select the witness in place"):return
	if l.kind=="dungeon":await leave208()
	if not ok(l.kind=="city" and l.saga_site()==keys[3],"find the Fallen in the city "+l.saga_site()):return
	await station151(keys[3])
	if not ok(Thread209.stage(g.saga,837)==1 and not g.saga.ready(),"meet the Fallen without credit"):return
	await station151(keys[5 if side else 4])
	await portable67()
	if not failed.is_empty():return
	if not ok(Thread209.stage(g.saga,837)==(4 if side else 2) and not g.saga.ready(),"keep bearing or first knock"):return
	if side:
		var dial:Dictionary=l.sites[keys[5]]
		if not ok(not dial.aligned and l.nearest()==keys[5],"pointer starts outside the mark"):return
		await press("nearby")
		if not ok(Thread209.stage(g.saga,837)==4,"early bearing rejected"):return
		for i in 300:
			if dial.aligned:break
			frame_inside()
		if not ok(dial.aligned and not g.saga.ready(),"alignment needs a touch"):return
		await view159("thread209-bearing")
		await press("nearby")
	else:
		await station151(keys[3])
		if not ok(not g.saga.ready() and Thread209.stage(g.saga,837)==2,"one knock is insufficient"):return
		await station151(keys[4])
		await view159("thread209-knocks")
	if not ok(Thread209.stage(g.saga,837)==(5 if side else 3) and l.saga_site()==keys[3],"bring the response to the Fallen"):return
	await station151(keys[3])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(837)==[30,"city",side],"city response "+str([g.page,g.notice])):return
	here=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and l._pos().distance_to(here)<.2,"separate choice on the square"):return
	if not g.saga.ready():await press("saga_close")

func ring209(side:int):
	var keys:=Thread209.SITES
	if not ok(l.saga_site()=="dungeon","head below the Citadel "+l.saga_site()):return
	await venue("dungeon")
	if not ok(l.under_city and Thread209.room(l) and not g.saga.ready() and not Thread209.stage(g.saga),"no credit at the threshold"):return
	var attacks:=underground
	var cleared:=bool(Thread209.cleared(l))
	await use130(keys[0])
	if not failed.is_empty():return
	if not ok(Thread209.cleared(l) and (cleared or underground>attacks) and Thread209.stage(g.saga)==1 and not g.saga.ready(),"clear the first hall and take the thread "+str([cleared,underground,Thread209.stage(g.saga),g.notice])):return
	if side:
		await use130(keys[1])
		await use130(keys[2])
		if not ok(Thread209.stage(g.saga)==4,"first counterweight"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Thread209.cleared(l) and Thread209.stage(g.saga)==4,"weight and cleared hall survive"):return
		await use130(keys[2])
		if not ok(Thread209.stage(g.saga)==5 and not g.saga.ready(),"balanced but not tied"):return
		await use130(keys[2])
		if not ok(Thread209.stage(g.saga)==3,"excess weight releases the spool"):return
		for i in 2:await use130(keys[2])
		await view159("thread209-spool")
	else:
		var center:Vector2=l.sites[keys[0]].pos
		await pull182(center)
		for i in 130:frame_inside()
		if not ok(Thread209.stage(g.saga)==1 and not g.saga.ready(),"slack line cannot hold"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Thread209.cleared(l) and Thread209.stage(g.saga)==1,"transfer with loose thread"):return
		for d:Vector2 in [Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT,Vector2.UP]:
			var to:=center+d*1.28
			if not l.valid(to,.41) or not l.clear_path(center,to,.3):continue
			await pull182(to)
			break
		await view159("thread209-hold")
		for i in 160:
			if Thread209.stage(g.saga)==2:break
			frame_inside()
	if not ok(Thread209.stage(g.saga)==(5 if side else 2) and not g.saga.ready() and l.saga_site()==keys[0],"secure the free end "+str([l._pos(),l.sites[keys[0]].pos,Thread209.stage(g.saga)])):return
	await use130(keys[0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(836)==[30,"dungeon",side],"ring or spool "+str([g.notice,g.page])):return

func thread209(side:int):
	if not ok(l.active and l.kind=="city" and l.region==30 and Thread209.live(g.saga),"start at the Citadel "+str([l.kind,l.region,g.saga.current(),g.page])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await palm209(side)
		else:await ring209(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","finish the book at the last site"):return
	var due:int=g.town.data.silver+g.saga.silver(209)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==210 and g.town.data.silver==due and l._pos().distance_to(feet)<.2,"one reward in place"):return
	await press("saga_next")
	if not ok(g.saga.view=="shelf" and not g.saga.active and g.saga.selected==7 and feet.distance_to(l._pos())<.2,"open book VIII only by consent"):return
	for cmd in ["saga_play","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.active and g.saga.current()==210 and g.saga.completed(6)==30 and g.saga.traces.get(209)==1-side and Thread209.result(g.saga,836)==side and Thread209.result(g.saga,837)==side,"enter book VIII with both results"):return
	if l.kind=="dungeon":await leave208()
	var city_coins:int=g.town.data.silver
	await station151(Thread209.SITES[3])
	if not ok(g.notice==Thread209.SIGNS[side] and g.town.data.silver==city_coins and g.saga.paid==210,"inspect the reply on return "+g.notice):return
	await view159("thread209-city"+str(side))
	await venue("dungeon")
	await use130(Thread209.SITES[0])
	var balance:int=g.town.data.silver
	await use130(Thread209.SITES[0])
	if not ok(g.notice==Thread209.AFTER[side] and g.town.data.silver==balance and not g.saga.ready() and g.saga.paid==210,"the thread stays tied "+g.notice):return
	await view159("thread209-hall"+str(side))
	await leave208()
	if not ok(l.kind=="city" and l.region==30 and g.saga.current()==210,"new book does not move the hero"):return
	print("THREAD209 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")

func start_eight(id:int,play:Callable):
	await start_frontier(id,play)
