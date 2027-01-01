extends "bead242.gd"

# There is no duel at the inn. Check the descent and return with the finished
# necklace on the same hero, without taking credit for Shad or the catch.
func go():
	await start_eight(242,approach243)

func approach243(side:int):
	await pair242(side,1-side)
	if not failed.is_empty():return
	var s=g.saga
	var ledger:Dictionary=s.witness.history.duplicate(true)
	if not ok(l.saga_site()=="dungeon" and l.kind=="city" and s.current()==243 and not w.travel_target,"choose to descend before meeting Shad "+l.saga_site()):return
	await venue("dungeon")
	if not failed.is_empty():return
	if not ok(l.under_city and l.region==34 and not l.level and l.saga_site()=="down" and l.sites.has(Cage240.SITES[2]),"first floor remembers the spare key "+l.saga_site()):return
	fight_inside()
	await stairs243("down")
	if not failed.is_empty():return
	if not ok(l.kind=="dungeon" and l.level==1 and l.region==34 and not l.sites.has(Cage240.SITES[2]) and not g.saga.ready(),"the cage stays upstairs"):return
	fight_inside()
	var pos:Vector2=l._pos()
	var money:int=g.town.data.silver
	await portable67()
	if not failed.is_empty():return
	if not ok(l.level==1 and l._pos().distance_to(pos)<.2 and money==g.town.data.silver and not g.saga.ready() and g.saga.witness.history==ledger,"return on floor two, no duel credit "+str([l.level,l._pos(),pos])):return
	fight_inside()
	await stairs243("exit")
	if not failed.is_empty():return
	if not ok(not l.level and l.kind=="dungeon" and l.sites.has(Cage240.SITES[2]) and not g.saga.ready(),"return to the same nave"):return
	fight_inside()
	await stairs243("exit")
	if not failed.is_empty():return
	if not ok(l.kind=="city" and l.region==34 and g.saga.paid==243 and not g.saga.main_count and not g.saga.trace_count and not w.travel_target and g.saga.witness.history==ledger,"back without completing 243"):return
	print("APPROACH243 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")

func stairs243(key:String):
	var start:int=l.root.get_instance_id()
	for attempt in 12:
		fight_inside()
		if not failed.is_empty():return
		await menu_action("guide_walk:"+key)
		if not failed.is_empty():return
		for j in 1500:
			if l.root.get_instance_id()!=start:return
			if l.danger() or g.page!="" or (l.trail.is_empty() and l.target==""):break
			frame_inside()
		if l.root.get_instance_id()!=start:return
		if not l.danger():break
	ok(false,"stairs blocked "+str([key,l._pos(),l.nearest(),g.notice]))
