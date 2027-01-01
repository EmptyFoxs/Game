extends "reserve237.gd"

func go():
	await start_eight(237,approach238)

# Follow the real stair out of the nave. The player can leave the city,
# return and decline the defence without undoing the restored reserve.
func approach238(side:int):
	await pair237(side,1-side)
	if not failed.is_empty():return
	var desk:Array=g.saga.witness.Door222.SITES
	if not ok(l.sites.has("companion") and not l.sites.has(desk[3]) and l.sites.has(desk[4+side]),"one commander, earlier evidence intact"):return
	var due:int=g.town.data.silver
	var ledger:Dictionary=g.saga.witness.history.duplicate(true)
	var p:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(l.sites.has(desk[3]) and l.visitor!="Сиреневый" and g.saga.tracing and l.saga_site()=="exit" and l._pos().distance_to(p)<.2 and w.travel_target==null and not g.siege.active,"choose the wave at the stair"):return
	await portable67()
	if not failed.is_empty():return
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==34 and l.saga_site()=="kill" and not g.saga.ready(),"walk to the field, no auto credit"):return
	await transfer169()
	if not failed.is_empty():return
	p=w.pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(not g.saga.tracing and w.pos().distance_to(p)<.2 and l.saga_site()=="door" and w.travel_target==null,"switch back at the gate"):return
	await road(w.center(34)+l.DOOR,"Dome","door34")
	if not failed.is_empty():return
	for visit in 2:
		if not ok(l.active and l.region==34 and l.kind=="city" and l.saga_site()=="companion" and not g.siege.active,"walk back to the commander"):return
		await venue("companion")
		if not ok(l.siege_briefing() and g.hud.zones.has("guide_siege") and l.visitor=="Сиреневый" and not g.siege.active,"consent before defence"):return
		if not ok(not g.saga.ready() and g.saga.current()==238 and g.saga.paid==238 and g.town.data.silver==due and g.saga.witness.history==ledger,"no payout or changed bypass"):return
		if visit:break
		await press("guide_siege")
		if not ok(g.siege.active and g.siege.defending and g.siege.region==34,"voluntary defence at the wall"):return
		for cmd in ["pause","home","guide_retreat"]:await press(cmd)
		await process_frame
		await process_frame
		await portable67()
		if not failed.is_empty():return
	print("APPROACH238 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
