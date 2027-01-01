extends "nata177.gd"

func nata177(side:int):
	await super.nata177(side)
	if failed.is_empty():await ray178(side)

const Beam178=preload("res://saga/ray178.gd")

func forge178(side:int):
	var keys:=Beam178.SITES
	var start:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and not g.saga.ready() and l._pos().distance_to(start)<.25 and l.saga_site()=="forge","walk from the quay to the forge "+l.saga_site()):return
	await venue("forge")
	if not ok(l.kind=="forge" and l.sites.has_all(keys) and not g.saga.ready(),"door cannot repair the mirror "+str([g.page,l.sites.keys(),g.saga.ready()])):return
	for key in keys:
		var p:Vector2=l.sites[key].pos
		if not ok(l.valid(p,.42) and not l.nav.plan(l.data.start,p).is_empty(),"reachable "+key):return
		for other in l.sites:
			if other!=key and not ok(l.sites[other].pos.distance_to(p)>1.85,"crowded "+key+" "+other):return
	await station151(keys[2])
	if not ok(not Beam178.stage(g.saga,713),"nothing to mount yet"):return
	await station151(keys[side])
	await portable67()
	if not failed.is_empty():return
	if not ok(l.near(keys[side]) and Beam178.stage(g.saga,713)==1+2*side,"same form or key after save"):return
	await station151(keys[2-side])
	if not ok(Beam178.stage(g.saga,713)==2+2*side and not g.saga.ready() and l.saga_site()==keys[side*2],"finish at the correct bench"):return
	await view159("ray178-forge"+str(side))
	await station151(keys[side*2])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(713)==[21,"forge",side],"forge proof before testimony "+str([g.page,g.notice])):return
	var silver:int=g.town.data.silver
	var feet:Vector2=l._pos()
	for cmd in ["saga_care" if side else "saga_watch","saga_close"]:await press(cmd)
	if not ok(not g.saga.tracing and g.saga.decision==1-side and g.town.data.silver==silver and l._pos().distance_to(feet)<.25,"testimony leaves the player in the forge"):return
	await venue("exit")
	await venue("forge")
	await station151(keys[2])
	if not ok(g.notice==Beam178.SIGNS[side] and g.town.data.silver==silver,"inspect completed mount on return "+g.notice):return
	await venue("exit")

func aim178(j:int,offset:=Vector2.ZERO):
	if not failed.is_empty():return
	await along169(Beam178.PLACES[j]+offset)
	if not ok(w.focus==Beam178.STANDS[j],"focus on the shore "+str([w.focus,w.pos()])):return
	await press("world_use")

func ray178(side:int):
	await signal178(side,side)

func signal178(side:int,bench:int):
	if not ok(l.active and l.kind=="city" and l.region==21 and Beam178.live(g.saga) and not g.saga.tracing,"178 starts at the port "+str([g.page,l.kind,g.saga.current()])):return
	if bench>=0:await forge178(bench)
	if not failed.is_empty():return
	await venue("exit")
	await road(Vector2(-449,240),"Ray desert road")
	await road(Vector2(-463,240),"Ray western landing")
	if not failed.is_empty():return
	if not ok(w.objs.has_all(Beam178.STANDS) and w.travel_target==null and not g.saga.main_count,"walk to signal"):return
	for key in Beam178.STANDS:
		var item:Dictionary=w.objs[key]
		if not ok(w.valid(item.pos,.45) and w.data.land(item.pos) and item.node.is_visible_in_tree(),"open shore "+key+" "+str(item.pos)):return
	g.saga.signal_event("gather",21,"")
	if not ok(not g.saga.main_count and not Beam178.stage(g.saga),"ordinary gathering grants no reflection"):return
	await aim178(2)
	if not ok(not Beam178.stage(g.saga),"no empty sail"):return
	await aim178(side)
	await aim178(side)
	if not ok(Beam178.stage(g.saga)==1+side and not g.saga.ready(),"cannot count the same mirror twice"):return
	await transfer169()
	if not failed.is_empty():return
	if not ok(Beam178.stage(g.saga)==1+side and l.saga_world_point()==Beam178.PLACES[1-side],"second shard after transfer"):return
	await aim178(1-side)
	if not ok(Beam178.stage(g.saga)==3 and not g.saga.ready(),"both mirrors standing"):return
	if side:
		await aim178(2,Vector2(0,1.48))
		if bench!=1:
			if not ok(Beam178.stage(g.saga)==5 and not g.saga.ready(),"the sail needs tension without the counterweight"):return
			await aim178(1)
		if not ok(Beam178.stage(g.saga)==6 and not g.saga.ready(),"tension on the wet cloth "+str([Beam178.stage(g.saga),w.pos()])):return
		await view159("ray178-wet")
		await aim178(2)
	else:
		await aim178(2)
		await press("world_use")
		if not ok(Beam178.stage(g.saga)==4 and not g.saga.ready() and (Beam178.width(g.saga)>.5)==(bench==0),"early flash misses"):return
		for frame in 190:
			if w.objs[Beam178.STANDS[2]].matched:break
			advance()
		if not ok(w.objs[Beam178.STANDS[2]].matched and g.page.is_empty(),"moving glints overlap"):return
		await view159("ray178-flash")
		await press("world_use")
	if not ok(Beam178.forged(g.saga)==bench,"independent choice at the forge"):return
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(712)==[21,"city",side],"signal saved "+str([g.page,g.notice])):return
	var silver:int=g.town.data.silver+g.saga.silver(178)
	var feet:Vector2=w.pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==179 and g.town.data.silver==silver and w.pos().distance_to(feet)<.15,"one reward at the mast"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await transfer169()
	if not failed.is_empty():return
	await aim178(2)
	if not ok(g.saga.current()==179 and not g.saga.ready() and w.travel_target==null and g.notice==Beam178.AFTER[side] and g.town.data.silver==silver and (g.saga.traces.get(178)==1-bench if bench>=0 else not g.saga.traces.has(178)),"signal and independent report survived "+str([g.notice,g.saga.current(),g.saga.traces.get(178)])):return
	await view159("ray178-answer"+str(side))
	print("RAY178 ",side," forge ",bench," ",taps," taps ",reloads," DR34 ",snappedf(length_m,.01)," m")
