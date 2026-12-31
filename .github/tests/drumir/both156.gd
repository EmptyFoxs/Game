extends "manifest156.gd"

# Same profile throughout each trip. Finish the market lead before the
# manifest in one run. In the other, leave the sealed cargo, then return.
const Market=preload("res://saga/trade156.gd")

func visit_market(side:int):
	if not failed.is_empty():return
	var where:Vector2=w.pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(Market.live(g.saga) and w.pos()==where and w.travel_target==null,"manual detour"):return
	await road(w.center(3)+l.DOOR,"market road","door3")
	await venue("market")
	if not ok(l.sites.has_all(Market.SITES) and Market.live(g.saga),"enter forum market"):return
	if side==0:
		await station151(Market.SITES[1])
		await station151(Market.SITES[0])
	else:
		await station151(Market.SITES[2])
		await station151(Market.SITES[4])
		for i in 350:frame_inside()
		if not ok(Market.stage(g.saga)==Market.DELIVERED,"observe delivery"):return
		await station151(Market.SITES[3])
	if not ok(g.page=="saga" and g.saga.witness.history.get(625)==[3,"market",side],"market proof"):return
	# Choose the other journal alignment. It cannot rewrite a physical outcome.
	await press("saga_watch" if not side else "saga_care")
	await press("saga_close")
	await venue("exit")
	await venue("exit")
	if not ok(w.active and not l.active and g.saga.decision==1-side and w.travel_target==null,"return to road"):return
	await road(w.center(3)+l.DEPTH,"back to arch","depth3")

func orders156(side:int):
	var m=g.saga.witness.Manifest
	if side==0:
		await crossing_inside("exit")
		await visit_market(side)
		if not failed.is_empty():return
		await super.orders156(side)
	else:
		for i in [2,1,0]:await use130(m.SITES[i])
		if not ok(m.stage(g.saga)==7 and not g.saga.ready(),"park before collecting cargo"):return
		await crossing_inside("exit")
		await visit_market(side)
		if not failed.is_empty():return
		if not ok(here156() and m.stage(g.saga)==7 and l.saga_site()==m.SITES[3],"seal survived the market detour"):return
		await transfer156()
		await use130(m.SITES[3])
		await transfer156()
		await use130(m.SITES[2])
		if not ok(g.saga.ready() and g.saga.witness.history.get(624)==[3,"dungeon",side],"destroy after return"):return
		for cmd in ["saga_pick0","saga_next","saga_close"]:await press(cmd)
		await transfer156()
		var models:=[]
		for i in [1,2]:models.append(hash(l.sites[m.SITES[i]].node.mesh.get_faces()))
		outcomes156.append(models)
	if not failed.is_empty():return
	if not ok(g.saga.current()==157 and g.saga.paid==157 and g.saga.traces.get(156)==1-side and g.saga.echo(157)==m.AFTER[side]+" "+Market.AFTER[side],"both outcomes across DR34"):return
	var coins:int=g.town.data.silver
	await crossing_inside("exit")
	await road(w.center(3)+l.DOOR,"revisit after 157","door3")
	await venue("market")
	await station151(Market.SITES[3 if side else 0])
	ok(g.notice==Market.AFTER[side] and g.town.data.silver==coins and g.saga.paid==157,"neither verdict nor reward changes on return")
	print("BOTH156 ",side," ",g.saga.echo(157))
