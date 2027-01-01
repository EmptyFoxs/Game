extends "durin181.gd"

const Debt182=preload("res://saga/debt182.gd")

func durin181(side:int):
	await super.durin181(side)
	if failed.is_empty():await debt182(side)

func pull182(to:Vector2):
	finger(true)
	for i in 160:
		var aim:Vector2=to-l._pos()
		if aim.length()<.21 or not failed.is_empty():break
		var point:Vector3=g.hero.position+Vector3(aim.x,0.,aim.y)
		drag.position=stick.position+g.camera.unproject_position(g.hero.position).direction_to(g.camera.unproject_position(point))*72.
		g.hud._input(drag)
		frame_inside()
	finger(false)
	for j in 6:frame_inside()

func bill182(side:int):
	var keys:=Debt182.SITES
	if not ok(l.saga_site()=="market","market opens from the street"):return
	await venue("market")
	if not ok(l.kind=="market" and not g.saga.ready() and l.sites.has_all(keys.slice(0,5)),"no credit for market entry"):return
	for key in keys.slice(0,5):
		var p:Vector2=l.sites[key].pos
		if not ok(l.valid(p,.42) and not l.nav.plan(l._pos(),p).is_empty(),"way to "+key):return
		for other in l.sites:
			if other!=key and not ok(p.distance_to(l.sites[other].pos)>1.85,"site overlap "+str([key,other,p,l.sites[other].pos])):return
	await station151(keys[0])
	if not ok(not Debt182.stage(g.saga) and not g.saga.ready(),"an empty pan cannot settle the account"):return
	if side:
		await station151(keys[3])
		for i in 80:frame_inside()
		if not ok(Debt182.stage(g.saga)==4,"no idle progress at spool"):return
		await pull182(Vector2(-1.8,.7))
		if not ok(not Debt182.stage(g.saga),"leaving the brass line unwinds the tape"):return
		await station151(keys[3])
		await pull182(Vector2(0.,3.84))
		if not ok(Debt182.stage(g.saga)==5,"reach midpoint "+str(l._pos())):return
		await portable67()
		if not ok(Debt182.stage(g.saga)==5,"partial measurement survived DR34"):return
		await view159("debt182-rule")
		await pull182(Debt182.SPOTS[4])
		if not ok(Debt182.stage(g.saga)==6 and not g.saga.ready(),"frame aligned, still open"):return
	else:
		await station151(keys[2])
		await station151(keys[0])
		if not ok(Debt182.stage(g.saga)==2 and not g.saga.ready(),"50 alone will not balance the scales"):return
		await view159("debt182-balance")
		await portable67()
		if not ok(Debt182.stage(g.saga)==2,"50 retained on pan"):return
		for n in [3,2,3]:
			await station151(keys[1])
			if not ok(Debt182.stage(g.saga)==n and not g.saga.ready(),"30 removable until sealed"):return
	await view159("debt182-bill"+str(side))
	await station151(keys[4 if side else 0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(728)==[22,"market",side],"seal bill in market "+g.notice):return

func second182(side:int):
	var keys:=Debt182.SITES
	var point:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(point)<.2,"trace in place"):return
	if l.kind=="market":await venue("exit")
	if not ok(l.kind=="city" and l.saga_site()=="merchant1" and l.sites.has_all(keys.slice(5)),"town merchant has second signature"):return
	await station151(keys[5])
	if not ok(not Debt182.stage(g.saga,729) and not g.saga.ready(),"no refund before merchant"):return
	await station151("merchant1")
	if not ok(Debt182.stage(g.saga,729)==1 and not g.saga.ready(),"check second signature "+g.notice):return
	if side:await station151(keys[6])
	await portable67()
	if not ok(Debt182.stage(g.saga,729)==1+side,"save the copy or wax"):return
	await view159("debt182-signature"+str(side))
	await station151("merchant1" if side else keys[5])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(729)==[22,"city",side],"record real payment "+g.notice):return
	if not ok(not g.hud.zones.has("saga_care" if side else "saga_watch"),"cannot reverse refund"):return
	point=l._pos()
	await press("saga_watch" if side else "saga_care")
	if not ok(not g.saga.tracing and g.saga.decision==side and l._pos().distance_to(point)<.2,"report in place"):return
	if not g.saga.ready():await press("saga_close")

func debt182(side:int):
	if not ok(l.active and l.kind=="city" and l.region==22 and Debt182.live(g.saga),"payment starts in Copper Bay"):return
	for trace in [bool(side),not bool(side)]:
		if trace:await second182(side)
		else:await bill182(side)
		if not failed.is_empty():return
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.encounter()[0]=="read","no old arena"):return
	var due:int=g.town.data.silver+g.saga.silver(182)
	var point:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==183 and g.town.data.silver==due and l._pos().distance_to(point)<.2,"single reward in place"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.answers[182]==-1 and g.saga.traces.get(182)==side and not Debt182.stage(g.saga),"payment and trace on reload"):return
	if l.kind=="city":await venue("market")
	await station151(Debt182.SITES[4 if side else 0])
	if not ok(g.notice==Debt182.AFTER[side],"revisit the market "+g.notice):return
	await venue("exit")
	await station151(Debt182.SITES[5+side])
	if not ok(g.notice==Debt182.SIGNS[side] and g.town.data.silver==due and g.saga.current()==183 and not g.saga.ready(),"revisit the ledger "+g.notice):return
	print("DEBT182 ",side," ",taps," taps ",reloads," DR34 ",local_steps," local steps")

func voyage183(side:int):
	if not failed.is_empty():return
	if not ok(l.active and l.kind=="city" and l.region==22 and g.saga.active and g.saga.current()==183,"start beside the ledger"):return
	var paid:int=g.saga.paid
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==22 and w.travel_target==null,"leave the harbour under player control"):return
	var sea_before:int=sea
	var metres:=length_m
	await road(Vector2(-418,-262),"Western shore")
	await road(Vector2(-420,-81),"Western channel")
	await road(Vector2(-423,81),"Foamy Pier strait")
	if not failed.is_empty():return
	var saved:Vector2=w.pos()
	if not ok(w.sail() and sea>sea_before,"save while afloat"):return
	await transfer169()
	if not failed.is_empty():return
	if not ok(w.sail() and w.pos().distance_to(saved)<.4 and w.travel_target==null and g.saga.traces.get(182)==side and g.saga.current()==183,"same voyage with receipt and no auto travel"):return
	for p in [Vector2(-405,193),Vector2(-291,224),Vector2(-188,253),Vector2(-80,265)]:
		await road(p,"Eastbound "+str(p))
	await road(w.center(31)+Vector2(0,-18),"South Castle north road")
	await road(w.center(31)+l.DOOR,"South Castle","door31")
	if not failed.is_empty():return
	if not ok(l.active and l.kind=="city" and l.region==31 and g.page=="" and g.saga.active and not g.saga.ready() and not g.saga.main_count and g.saga.paid==paid,"arrival must not solve the cart"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.active and l.region==31 and g.saga.current()==183 and not g.saga.ready() and g.saga.witness.history.get(728)==[22,"market",side] and g.saga.witness.history.get(729)==[22,"city",side],"both accounts intact in South Castle"):return
	print("CROSS183 ",side," ",sea-sea_before," sailing frames ",saved," ",snappedf(length_m-metres,.01)," m")
