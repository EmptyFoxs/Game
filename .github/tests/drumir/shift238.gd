extends "evac238.gd"

func go():
	await start_eight(238,shift238)

func resume238(trace:bool,party:int,wave:int):
	var cash:int=g.town.data.silver
	var p:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing==trace and p.distance_to(l._pos())<.2 and not g.saga.ready() and not w.travel_target,"stay in place while changing orders"):return
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(l.kind=="city" and l.region==34 and l._pos().distance_to(p)<.35 and not g.siege.active and not l.siege_briefing() and not w.travel_target,"resume inside the Citadel after defending it"):return
	if not ok(s.current()==238 and s.paid==238 and s.tracing==trace and not s.ready() and g.town.data.silver==cash and not s.main_count and not s.trace_count,"no repeat defence or early reward"):return
	if not ok(Evac238.stage(s)==party and Evac238.stage(s,953)==wave and not s.witness.history.has(952) and not s.witness.history.has(953),"both unfinished orders are saved independently"):return
	ok(not w.packs._ambushes.has(w.packs._quest_key(Evac238.den(w))),"no unattended wave")

func shift238(side:int):
	var keys:=Evac238.SITES
	await venue("companion")
	await defend238(side)
	if not failed.is_empty():return
	await select238(keys[0],side,952,1)
	if not failed.is_empty():return
	await resume238(true,2+side,0)
	if not failed.is_empty() or not ok(l.saga_site()=="exit" and not l.sites.has(keys[0]),"leave to intercept the wave"):return
	await wave238()
	if not failed.is_empty():return
	await select238(keys[2],1-side,953,2)
	if not failed.is_empty():return
	var support:Vector2=l.sites[keys[2]].pos
	await resume238(false,2+side,4-side)
	if not failed.is_empty():return
	if not ok(l.saga_site()==keys[1-side] and l.sites.has_all(keys.slice(0,2)) and not l.sites.has(keys[2]) and l.sites[keys[0]].party.size()==2-side,"meet the same group at the breach"):return
	if side:
		var p:Vector2=l.sites[keys[0]].pos
		await station151(keys[0])
		steer180(p+Vector2(.46,.52))
		for j in 75:frame_inside()
		await press("nearby")
		if not ok(Evac238.stage(g.saga)==4 and l.saga_site()==keys[1],"lift after returning from the wave"):return
	await resume238(true,2+2*side,4-side)
	if not failed.is_empty() or not ok(l.saga_site()==keys[2] and l.sites[keys[2]].pos.distance_to(support)<.01,"resume the same tool, no second patrol"):return
	await resume238(false,2+2*side,4-side)
	if not failed.is_empty() or not ok(l.saga_site()==keys[1] and not l.sites[keys[1]].ready,"escort still required after the interruption"):return
	await station151(keys[1])
	if not failed.is_empty():return
	var stairs:Dictionary=l.sites[keys[1]]
	steer180(stairs.pos)
	for j in 940:
		if stairs.ready:break
		frame_inside()
	if not ok(stairs.ready and not g.saga.ready(),"the group can still reach the stairs"):return
	await press("nearby")
	if not ok(g.saga.ready() and Evac238.result(g.saga,952)==side and Evac238.stage(g.saga,953)==4-side and not g.saga.trace_count and g.saga.paid==238,"only the escort is resolved"):return
	print("SHIFT238 ",side," ",reloads," DR34 ",taps," taps ",local_steps," steps")
