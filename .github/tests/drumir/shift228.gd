extends "vow228.gd"

func go():
	await start_eight(228,shift228)

# Only the chosen lead may leave active stations. Test before importing a
# save too, so reloading cannot conceal a stale button or a second result.
func parked228()->bool:
	var s=g.saga
	if not ok(not s.main_count and not s.trace_count and not s.oath_count,"unfinished routes give no credit"):return false
	if not ok(l.sites.has(Vow228.SITES[0])==(s.oath and not s.tracing),"courier belongs only to the promise"):return false
	for key in Tribute228.SITES.slice(3):
		if not ok(l.sites.has(key)==s.tracing,"only a live lead shows "+key):return false
	return true

func switch228(cmd:String):
	var feet:Vector2=l._pos()
	var silver:int=g.town.data.silver
	await menu_action("guide_saga")
	for k in [cmd,"saga_close"]:await press(k)
	if not ok(l.kind=="city" and l.region==12 and feet.distance_to(l._pos())<.2 and not g.saga.ready() and not g.saga.receipt and g.saga.paid==228 and w.travel_target==null,"switch in place without payment "+cmd):return
	if not parked228():return
	await portable67()
	if not failed.is_empty() or not parked228():return
	ok(l.kind=="city" and feet.distance_to(l._pos())<.2 and g.saga.current()==228 and not g.saga.ready() and g.saga.paid==228 and g.town.data.silver==silver,"same square after DR34 "+cmd)

func shift228(side:int):
	var keys:=Tribute228.SITES
	var room:String=Vow228.ROOMS[side]
	var key:String=Vow228.SITES[1+side]
	var partial:=2+2*side
	var oath_stage:=1+4*side
	await venue("dungeon")
	if not l.done("chest"):await use130("chest")
	await use130(keys[0])
	await use130(keys[1+side])
	if not failed.is_empty():return
	if not ok(Tribute228.stage(g.saga)==partial and not g.saga.ready(),"leave the knife or the mouse"):return
	fight_inside()
	await venue("exit")
	await switch228("saga_oath")
	if not failed.is_empty():return
	await venue(room)
	await station151(key)
	if not ok(Vow228.stage(g.saga)==oath_stage and not g.saga.ready(),"leave the stamp or the letters"):return
	await venue("exit")
	await switch228("saga_fight")
	if not failed.is_empty():return
	await switch228("saga_trace")
	if not failed.is_empty():return
	await station151(keys[3])
	await station151(keys[4+side])
	if not ok(Tribute228.stage(g.saga,913)==partial and not g.saga.ready(),"leave the wax or the disc"):return
	await switch228("saga_trace")
	if not failed.is_empty():return
	if not ok(l.saga_site()=="dungeon" and Tribute228.stage(g.saga)==partial and Tribute228.stage(g.saga,913)==partial and Vow228.stage(g.saga)==oath_stage,"all three routes interrupted independently"):return
	if side:
		await switch228("saga_oath")
		if not failed.is_empty():return
		await venue(room)
		var p:Vector2=l.sites[key].pos
		steer180(p+Vow228.HEAT)
		for j in 110:frame_inside()
		await press("nearby")
		steer180(p+Vow228.COOL)
		await press("nearby")
		if not ok(Vow228.stage(g.saga)==7,"the second line is visible"):return
		await venue("exit")
		await station151(Vow228.SITES[0])
	else:
		await venue("dungeon")
		if not ok(l.done("chest") and l.saga_site()==keys[1],"the knife is still out"):return
		await use130(keys[1])
		var p:Vector2=l.sites[keys[1]].pos
		steer180(p)
		for j in 13:
			var a:=PI*j/12.
			steer180(p+Vector2(-cos(a),sin(a))*.72)
		await press("nearby")
		if not ok(Tribute228.stage(g.saga)==3,"carry the slice"):return
		await use130(keys[0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.encounter()[0]=="read","only the finished action allows payment"):return
	var due:int=g.town.data.silver+g.saga.silver(228)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==229 and g.town.data.silver==due,"one payment"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	for k in [912,913,914]:
		if not ok(not s.witness.progress.has(k) and s.witness.history.has(k)==(k==912+2*side),"retire unused work "+str(k)):return
	if l.kind=="dungeon":await venue("exit")
	if not ok(not l.sites.has(keys[3]) and l.sites.has(Vow228.SITES[0])==bool(side) and not s.traces.has(228),"no duplicate witness or unearned clue"):return
	await venue("dungeon")
	if not ok(Tribute228.room(l) and l.done("chest") and l.sites.has(keys[0])==(side==0) and s.paid==229 and not s.ready() and s.current()==229,"a looted chest is not the distributor"):return
	print("SHIFT228 ",side," ",reloads," DR34 ",taps," taps ",local_steps," steps ",underground," attacks")
