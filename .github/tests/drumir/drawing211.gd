extends "names210.gd"

const Drawing211=preload("res://saga/drawing211.gd")

func paper211(side:int):
	var keys:=Drawing211.SITES
	var here:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(here)<.2 and l.saga_site()=="house","choose the child’s drawing in town"):return
	await venue("house")
	if not ok(l.kind=="house" and not g.saga.ready() and not g.saga.trace_count,"entering the house alone cannot reveal the drawing"):return
	if not space185(keys.slice(4)):return
	await station151(keys[6])
	if not ok(not Drawing211.stage(g.saga,845),"no branch without paper"):return
	await station151(keys[4])
	if not ok(Drawing211.stage(g.saga,845)==1 and not g.saga.ready(),"pick up the drawing"):return
	var goal:Vector2=l.sites[keys[6 if side else 5]].pos
	if side:
		await station151(keys[6])
		steer180(goal+Vector2(.63,0.))
		await press("nearby")
		if not ok(Drawing211.stage(g.saga,845)==4 and not g.saga.ready(),"the reversed tracing cannot match"):return
	else:
		await station151(keys[5])
		if Drawing211.stage(g.saga,845)==1:
			steer180(goal-Vector2(.63,0.))
			await press("nearby")
		steer180(goal-Vector2(.63,0.))
		await press("nearby")
		if not ok(Drawing211.stage(g.saga,845)==2 and not g.saga.ready(),"one fold twice cannot seal the letter"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Drawing211.stage(g.saga,845)==(4 if side else 2) and l.saga_site()==keys[6 if side else 5],"resume with branch or first fold"):return
	steer180(goal+Vector2(-.63 if side else .63,0.))
	await view159("drawing211-sheet"+str(side))
	await press("nearby")
	if not side:
		if not ok(Drawing211.stage(g.saga,845)==3 and not g.saga.ready(),"return the folded paper on foot"):return
		await station151(keys[4])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(845)==[18,"house",side],"recipient or tree "+str([g.page,g.notice,l._pos(),l.nearest()])):return
	here=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(g.saga.decision==1-side and not g.saga.tracing and l._pos().distance_to(here)<.2,"independent recipient in the house"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func report211(side:int):
	var keys:=Drawing211.SITES
	if not space185(keys.slice(0,4)):return
	if not ok(l.saga_site()==keys[0],"find Mladkor "+l.saga_site()):return
	await station151(keys[1])
	if not ok(not Drawing211.stage(g.saga) and not g.saga.ready(),"no report before meeting Mladkor"):return
	await station151(keys[0])
	if not ok(Drawing211.stage(g.saga)==1 and not g.saga.ready(),"talk alone cannot fill the report"):return
	await station151(keys[3 if side else 1])
	if not ok(Drawing211.stage(g.saga)==(4 if side else 2),"find the missing list first or bring the child"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Drawing211.stage(g.saga)==(4 if side else 2) and not g.saga.ready(),"carry the sheet or escort through DR34"):return
	if side:
		await station151(keys[3])
		if not ok(Drawing211.stage(g.saga)==4,"same sheet twice cannot count"):return
		await station151(keys[2])
		var other:Vector2=l.sites[keys[2]].pos
		steer180(other-Vector2(.65,0.))
		await press("nearby")
		if not ok(Drawing211.stage(g.saga)==4 and not g.saga.ready(),"misaligned names cannot count "+str([other,l._pos(),Drawing211.stage(g.saga),g.notice])):return
		steer180(other+Vector2(.65,0.))
		for i in 25:frame_inside()
		await view159("drawing211-list")
		await press("nearby")
		if not ok(Drawing211.stage(g.saga)==5 and not g.saga.ready(),"join names by lining up the sheets "+str([other,l._pos(),l.nearest()])):return
	else:
		await station151(keys[0])
		for j in 700:
			if Drawing211.stage(g.saga)==6 or g.saga.ready():break
			frame_inside()
		if not ok(Drawing211.stage(g.saga)==6 or g.saga.ready(),"child reaches the report "+str([l._pos(),l.sites[keys[1]].person.global_position])):return
	if not g.saga.ready():await station151(keys[0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(844)==[18,"city",side],"Mladkor receives the report "+str([g.page,g.notice])):return
	if g.saga.decision<0:await press("saga_close")

func drawing211(side:int):
	await pair211(side,side)

func pair211(side:int,clue:int):
	if w.active:await road(w.center(18)+l.DOOR,"Mladkor","door18")
	if not ok(l.active and l.kind=="city" and l.region==18 and Drawing211.live(g.saga),"start at the gates "+str([l.kind,l.region,g.saga.current(),g.page])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await paper211(clue)
		else:await report211(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","the work decides the report"):return
	var due:int=g.town.data.silver+g.saga.silver(211)
	var here:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==212 and g.town.data.silver==due and l._pos().distance_to(here)<.2,"one payment where the work ended"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==212 and g.saga.traces.get(211)==1-clue and g.saga.answers[211]==side and Drawing211.result(g.saga,844)==side and Drawing211.result(g.saga,845)==clue,"both records survive DR34"):return
	if l.kind=="house":await venue("exit")
	await venue("house")
	await station151(Drawing211.SITES[6 if clue else 4])
	if not ok(g.notice==Drawing211.SIGNS[clue] and g.town.data.silver==due,"read the drawing again "+g.notice):return
	await venue("exit")
	await station151(Drawing211.SITES[0])
	var child:Node3D=l.sites[Drawing211.SITES[1]].person
	var desk:Node3D=l.sites[Drawing211.SITES[0]].node
	if not ok(g.notice==Drawing211.AFTER[side] and g.town.data.silver==due and (child.global_position.distance_to(desk.global_position)<1.)==(side==0),"child’s location after returning "+g.notice):return
	steer180(l.sites[Drawing211.SITES[0]].pos+Vector2(-.85,1.3))
	await view159("drawing211-after"+str(side))
	if not ok(l.kind=="city" and l.region==18 and g.saga.current()==212 and not g.saga.ready(),"next question starts on foot"):return
	print("DRAWING211 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
