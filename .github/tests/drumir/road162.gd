extends "acid161.gd"

# Continue with the same heroes, gear, health and rooms. The keeper must
# still be alive after reloading the last set of stairs.
func free_pin(side:int):
	await super.free_pin(side)
	if not failed.is_empty():return
	if not ok(g.saga.current()==162 and l.region==10 and l.level==0 and not g.saga.ready(),"continue in the kilns"):return
	var initial:=local_steps
	for floor_id in [1,2]:
		if not ok(l.saga_site()=="down" and not g.saga.ready(),"stairs before keeper "+l.saga_site()):return
		fight_inside()
		if not failed.is_empty():return
		for attempt in 10:
			# A patrol can interrupt the walk halfway across the hall.
			await menu_action("guide_walk:down")
			if not failed.is_empty():return
			for frame in 1500:
				if l.level==floor_id or l.danger() or g.page!="" or (l.target=="" and l.trail.is_empty()):break
				frame_inside()
			if l.level==floor_id:break
			fight_inside()
			if not failed.is_empty():return
		if not ok(l.active and l.region==10 and l.level==floor_id and l.kind=="dungeon","descend one floor"):return
		fight_inside()
		if not failed.is_empty():return
		var p:Vector2=l._pos()
		await portable67()
		if not ok(l.level==floor_id and l.region==10 and l._pos().distance_to(p)<.2 and not g.saga.ready(),"same floor and position after DR34"):return
		if not ok(g.saga.witness.history[644][2]==side and g.saga.witness.history[645][2]==side and g.saga.paid==162,"both outcomes survive stairs"):return
		print("ROAD162 ",side," floor ",floor_id+1," at ",p," goal ",l.saga_site())
	if not ok(l.sites.has("boss") and l.saga_site()=="boss" and not l.done("boss"),"keeper still on watch"):return
	await crossing_inside("boss")
	if not failed.is_empty():return
	if not ok(l.done("boss") and g.saga.ready() and g.saga.current()==162 and g.saga.paid==162 and local_steps>initial,"keeper before reply"):return
	if g.page=="saga":await press("saga_close")
	await portable67()
	if not ok(l.level==2 and l.done("boss") and g.saga.ready() and g.saga.paid==162,"kill survives transfer without paying"):return
	print("ROAD162 keeper ",side," ",local_steps-initial," steps ",taps," taps ",reloads," DR34")
