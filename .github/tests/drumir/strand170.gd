extends "tide170.gd"

const Salt170=preload("res://saga/strand170.gd")

func strand170(side:int):
	if not failed.is_empty():return
	var opening:=Tide.opening(g.saga)
	var here:Vector2=w.pos()
	var keys:=Salt170.SITES
	var id:=Salt170.KEY
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(w.active and not l.active and w.pos().distance_to(here)<.3 and Salt170.live(g.saga),"selecting the salt mark leaves us at Frontier"):return
	await road(w.center(7)+l.DOOR,"salt170-square","door7")
	if not failed.is_empty():return
	if not ok(Salt170.in_room(l) and l.sites.has_all(keys) and l.saga_site()==keys[0],"instruments on the square "+str(l.sites.keys())):return
	var stations:={}
	for key in keys:
		var pos:Vector2=l.sites[key].pos
		if not ok(l.valid(pos,.42) and not l.nav.plan(l._pos(),pos).is_empty(),"reach "+key):return
		stations[key]=pos
	await station151("landmark")
	if not ok(g.page=="" and not g.saga.ready() and not g.saga.witness.history.has(id),"examining the sign alone earns nothing"):return
	if not side:
		# Pick up the fragment before consulting the register.
		await station151(keys[1])
		if not ok(Salt170.stage(g.saga)==2 and l.saga_site()==keys[0],"read boat fragment first"):return
		await station151(keys[1])
		if not ok(Salt170.stage(g.saga)==2,"one piece cannot replace two"):return
		await station151(keys[0])
		if not ok(Salt170.stage(g.saga)==3 and not g.saga.ready(),"two halves need matching"):return
	else:
		await station151(keys[2])
		await station151(keys[2])
		if not ok(Salt170.stage(g.saga)==8 and not g.saga.ready(),"raise the counterweight by two"):return
	await station151("landmark")
	if not ok(g.page=="" and not g.saga.ready(),"neither a bad join nor a wrong height can be posted"):return
	var n:=Salt170.stage(g.saga)
	await portable67()
	if not failed.is_empty():return
	if not ok(Salt170.stage(g.saga)==n and l.near("landmark"),"restore the incomplete mark"):return
	for key in keys:
		if not ok(l.sites.has(key) and l.sites[key].pos.distance_to(stations[key])<.01,"same station after return "+key):return
	if not side:
		await station151(keys[1])
		if Salt170.raft(g.saga):await station151(keys[1])
		if not ok(Salt170.stage(g.saga)==Salt170.aligned(g.saga),"rotate the halves to match the boat"):return
	else:
		await station151(keys[2])
		if not ok(Salt170.stage(g.saga)==10,"four marks high"):return
		await station151(keys[2])
		if not ok(Salt170.stage(g.saga)==10 and not g.saga.ready(),"upper stop blocks overshoot"):return
		await station151(keys[1])
		if Salt170.raft(g.saga):await station151(keys[2])
		if not ok(Salt170.stage(g.saga)==Salt170.SCALE+Salt170.level(g.saga),"move gauge down before reaching flood mark"):return
	if not ok(l.saga_site()=="landmark" and not g.saga.ready(),"bring evidence to the original landmark"):return
	await view159("strand170-work"+str(side))
	await station151("landmark")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(id)==[7,"city",side] and not g.saga.witness.progress.has(id),"post names or tidal mark "+g.notice):return
	var p:Vector2=l._pos()
	var money:int=g.town.data.silver
	await press("saga_watch" if side else "saga_care")
	if not ok(not g.saga.tracing and g.saga.decision==side and g.saga.paid==170 and g.town.data.silver==money and l._pos().distance_to(p)<.22,"no payment or transfer on posting"):return
	await press("saga_close")
	await portable67()
	if not failed.is_empty():return
	if not ok(l.root.has_node("Salt170") and not g.saga.ready(),"posted mark survives DR34 separately from rescue"):return
	await view159("strand170-mark"+str(side))
	await station151(keys[side])
	if not ok(g.notice==Salt170.AFTER[side] and g.town.data.silver==money and not g.saga.ready(),"remember the mark on return without paying twice "+g.notice):return
	await venue("exit")
	if not ok(w.active and not l.active and w.pos().distance_to(w.center(7)+l.DOOR)<6. and g.saga.current()==170,"leave through the same city gate"):return
	if not ok(Tide.names(g.saga)==(side==0) and (Tide.opening(g.saga)>opening)==bool(side),"the right rescue gains an advantage"):return
	print("STRAND170 ",side," ",taps," taps ",reloads," DR34")
