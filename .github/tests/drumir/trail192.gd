extends "wagon191.gd"

const Trail192=preload("res://saga/trail192.gd")

func wagon191(side:int):
	await super.wagon191(side)
	if failed.is_empty():await trail192(side)

func statue192(side:int):
	var keys:=Trail192.SITES
	if g.page!="saga":await menu_action("guide_saga")
	var feet:Vector2=l._pos()
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and not g.saga.ready() and l._pos().distance_to(feet)<.2 and l.saga_site()==keys[0],"no jump to the plinth "+str([l.kind,l.saga_site(),g.notice])):return
	if not space185(keys):return
	g.saga.signal_event("landmark",35,"")
	await station151(keys[1])
	if not ok(not g.saga.ready() and not Trail192.stage(g.saga,769),"no rubbing before inspection"):return
	await station151(keys[2 if side else 0])
	await portable67()
	if not failed.is_empty():return
	if not ok(Trail192.stage(g.saga,769)==1+side*2,"return to the same tool after DR34"):return
	await station151(keys[2 if side else 1])
	if not ok(Trail192.stage(g.saga,769)==2+side*2,"rubbing or sharp edge before sample"):return
	await view159("trail192-tool"+str(side))
	await station151(keys[0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(769)==[35,"city",side],"scratch outcome "+g.notice):return
	feet=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and l._pos().distance_to(feet)<.2,"support independent of sample"):return
	if not g.saga.ready():await press("saga_close")

func step192(j:int,dx:=0.,wait:=false):
	if not failed.is_empty():return
	await along169(Trail192.PLACES[j]+Vector2(dx,0.))
	if not ok(w.focus==Trail192.STANDS[j] and w.travel_target==null,"focus on "+str([j,w.focus,w.pos()])):return
	if wait:
		for i in 260:
			if w.objs[w.focus].wind:break
			advance()
		if not ok(w.objs[w.focus].wind,"wait for gust"):return
	await press("world_use")

func hunt192(side:int):
	await venue("exit")
	if not ok(w.active and w.objs.has_all(Trail192.STANDS) and w.travel_target==null,"step out to the plateau"):return
	var points:=Trail192.PLACES
	for key in Trail192.STANDS:
		var item:Dictionary=w.objs[key]
		if not ok(w.valid(item.pos,.48) and w.data.land(item.pos) and item.node.is_visible_in_tree(),"open plateau "+key+" "+str(item.pos)):return
	for i in 2:g.saga.signal_event("kill",35,"")
	if not ok(not g.saga.main_count and not g.saga.ready(),"ordinary kills do not rescue Stas"):return
	for point in [Vector2(340.,385.),Vector2(340.,392.),Vector2(351.,392.),Vector2(351.,383.)]:
		await along169(point)
		if not failed.is_empty():return
	await step192(2)
	if not ok(not Trail192.stage(g.saga) and not g.saga.ready(),"Stas still invisible"):return
	if side:
		await step192(1)
		await along169(points[1]+Vector2(1.,2.))
		if not ok(Trail192.stage(g.saga)==4,"wrong foot cannot start decoy"):return
		await along169(points[1]+Vector2(-1.,2.))
		if not ok(Trail192.stage(g.saga)==6 and not g.saga.ready(),"stone dust carries next mark"):return
	else:
		await step192(0)
		await step192(1,1.,true)
		if not ok(Trail192.stage(g.saga)==3,"wrong side of the gust"):return
		await step192(1,-1.,true)
		if not ok(Trail192.stage(g.saga)==1 and not g.saga.ready(),"one pursuer left"):return
	await transfer169()
	if not failed.is_empty():return
	if not ok(Trail192.stage(g.saga)==(6 if side else 1) and l.saga_world_point()==points[1-side],"resume at the chase "+str([l.saga_world_point(),w.pos(),Trail192.stage(g.saga)])):return
	await view159("trail192-chase"+str(side))
	if side:await step192(0)
	else:
		await step192(1,1.,true)
		if not ok(Trail192.stage(g.saga)==2 and not g.saga.ready() and w.objs[Trail192.STANDS[2]].stas.visible,"Stas revealed after two gusts"):return
		await step192(2)
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(768)==[35,"field",side],"rescue on plateau "+g.notice):return
	await press("saga_close")
	await step192(2)
	if not ok(g.notice==Trail192.AFTER[side] and w.objs[Trail192.STANDS[2]].stas.visible,"Stas remains on the plateau "+g.notice):return
	await view159("trail192-stas"+str(side))
	for point in [Vector2(351.,383.),Vector2(351.,392.),Vector2(340.,392.),Vector2(340.,385.)]:
		await along169(point)
		if not failed.is_empty():return
	await road(w.center(35)+l.DOOR,"gate after Stas","door35")

func trail192(side:int):
	if not ok(l.active and l.kind=="city" and l.region==35 and Trail192.live(g.saga),"start 192 in the square "+str([l.kind,g.page,g.saga.current()])):return
	var due:int=g.town.data.silver+g.saga.silver(192)
	for trace in [bool(side),not bool(side)]:
		if trace:await statue192(side)
		else:await hunt192(side)
		if not failed.is_empty():return
	if g.page!="saga":await menu_action("guide_saga")
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","report to Stas"):return
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==193 and g.town.data.silver==due and l._pos().distance_to(feet)<.2,"one field reward in town"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	await station151(Trail192.SITES[0])
	if not ok(g.notice==Trail192.SIGNS[side] and g.saga.traces.get(192)==1-side and g.saga.witness.history.get(768)==[35,"field",side] and g.saga.witness.history.get(769)==[35,"city",side] and g.town.data.silver==due and g.saga.current()==193 and not g.saga.ready() and g.page=="","revisit the plinth "+g.notice):return
	print("TRAIL192 ",side," ",taps," taps ",reloads," DR34 ",local_steps," local steps")
