extends "burrow78.gd"

# Keep the two starting histories of burrow78. After the keeper there is no
# new fixture: the same profile must carry the packing material all the way to Anunakh.
const Basket79=preload("res://saga/parcel79.gd")

# burrow78 already captures the descent. Its eight capture slots here
# document the new return route instead, four per starting history.
func take(label:String):
	if not label.begins_with("memory-lun-arha-"):await super.take(label)

func climb79(floor_id:int):
	if not ok(l.active and l.region==13 and l.level==floor_id and l.kind=="dungeon","start on the right floor"):return
	for attempt in 10:
		fight_inside()
		if not failed.is_empty():return
		await menu_action("guide_walk:exit")
		if not failed.is_empty():return
		for i in 2200:
			if not l.active or l.level!=floor_id or l.danger() or g.page!="" or (l.target=="" and l.trail.is_empty()):break
			frame_inside()
		if not l.active or l.level!=floor_id:break
	if floor_id>0:
		ok(l.active and l.region==13 and l.level==floor_id-1 and l.kind=="dungeon","only one flight up")
	else:
		ok(w.active and not l.active and w.pos().distance_to(w.center(13)+l.DEPTH)<w.DIST,"walked out through the cave mouth")

func cross79(side:int):
	var start_m:=length_m
	var at_sea:=sea
	var coast:float=-188. if side else -104.
	await road(Vector2(-556,coast),"western shore")
	await road(Vector2(-466,coast),"channel")
	if not failed.is_empty():return
	if not ok(w.sail() and not w.travel_target and g.saga.current()==79,"boarded along the coast"):return
	await transfer_arha()
	if not failed.is_empty():return
	if not ok(w.sail() and g.saga.echo(79)==Clutch.NOTE[side],"the same cargo at sea"):return
	await take("memory-lun-passage79-boat-"+str(side))
	await road(Vector2(-380,coast),"eastern shore")
	await road(w.center(16)+Vector2(6,11),"First City road")
	if not failed.is_empty():return
	if not ok(length_m-start_m>470. and sea-at_sea>110 and not w.sail() and w.region(w.pos())==16,"cross on foot and by boat"):return
	await road(w.center(16)+l.DOOR,"First City gate","door16")
	ok(l.active and l.region==16 and l.kind=="city" and l.origin=="world" and not g.saga.ready(),"enter without completing the parcel")

func jug79(side:int):
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	await venue("house")
	await venue("witness34")
	await press("saga_sign_turn")
	await transfer_arha()
	if not failed.is_empty():return
	if not ok(g.saga.witness.progress.get(Basket79.JUG)==1 and g.saga.tracing,"turned handle at the house"):return
	await venue("witness34")
	await press("saga_sign_handle")
	if not ok(g.saga.ready() and not g.saga.receipt,"only the household clue is ready"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	await venue("exit")

func market79(side:int):
	await venue("market")
	if not failed.is_empty():return
	if not ok(l.sites.has_all(Basket79.STALLS) and Basket79.side(g.saga)==side and Basket79.phase(g.saga)==0,"the nest controls the packing material"):return
	await revisit(Basket79.STALLS[side])
	await transfer_arha()
	if not failed.is_empty():return
	if not ok(Basket79.phase(g.saga)==1<<side and l.sites[Basket79.STALLS[side]].served,"the first order survives"):return
	await revisit(Basket79.STALLS[1-side])
	await venue("witness34")
	await take("memory-lun-passage79-wrap-"+str(side))
	await press("saga_sign_wrap")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Basket79.KEY)==[16,"market",side],"both products packed using Arha's supplies"):return
	await press("saga_close")
	await venue("exit")

func trail77(side:int):
	await super.trail77(side)
	if not failed.is_empty():return
	for floor_id in [3,2,1]:
		await climb79(floor_id)
		if not failed.is_empty():return
		if floor_id==2:await transfer_arha()
		if not failed.is_empty():return
	if not ok(l.sites.has(Fit.MARK) and l.sites[Fit.MARK].ticket==Burrow.SHELL,"a new sign at the cave entrance"):return
	var cash:int=g.town.data.silver
	await approach77(Fit.MARK)
	if not ok(g.notice==Burrow.REPORT[1][side] and g.town.data.silver==cash and g.saga.paid==79,"the second trace is remembered only once"):return
	await take("memory-lun-passage79-shell-"+str(side))
	await climb79(0)
	if not failed.is_empty():return
	await cross79(side)
	if not failed.is_empty():return
	for activity:Callable in ([jug79,market79] if side else [market79,jug79]):
		await activity.call(side)
		if not failed.is_empty():return
	await menu_action("guide_saga")
	if not ok(g.saga.ready() and g.saga.decision==side and g.saga.current()==79,"market and house complete without a jump"):return
	var due:int=g.town.data.silver+g.saga.silver(79)
	for cmd in ["saga_pick1","saga_next","saga_close"]:await press(cmd)
	await transfer_arha()
	if not failed.is_empty():return
	for room in ["market","house"]:
		await venue(room)
		await revisit("witness34")
		if room=="house":await take("memory-lun-passage79-home-"+str(side))
		if not ok(g.notice==(Basket79.REPORT[side] if room=="market" else Basket79.JUG_REPORT[side]),"visible consequences at "+room):return
		await venue("exit")
	await venue("exit")
	await transfer_arha()
	if not failed.is_empty():return
	if not ok(w.active and w.pos().distance_to(w.center(16)+l.DOOR)<w.DIST and g.saga.current()==80 and g.saga.echo(80)==Basket79.REPORT[side],"the order persists outside the city"):return
	if not ok(g.saga.paid==80 and g.town.data.silver==due and g.saga.traces.get(79)==side and g.saga.traces.get(78)==side and g.saga.traces.get(77)==1-side,"no duplicate claim or lost choice"):return
	print("PASSAGE79 ",side," ",length_m," m ",sea," boat frames ",reloads," DR34 ",local_steps," steps ",taps," taps")
