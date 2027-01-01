extends "door222.gd"

const Vow222=preload("res://saga/vow222.gd")

func go():
	await start_eight(222,shift222)

# Only the chosen lead may leave active stations. Test before importing a
# save too, so reloading cannot conceal a stale button or a second result.
func parked222()->bool:
	var s=g.saga
	if not ok(not s.main_count and not s.trace_count and not s.oath_count,"unfinished routes give no credit"):return false
	if not ok(l.sites.has(Vow222.SITES[0])==(s.oath and not s.tracing),"desk belongs only to the promise"):return false
	for key in Door222.SITES.slice(3):
		if not ok(l.sites.has(key)==s.tracing,"only a live lead shows "+key):return false
	return true

func switch222(cmd:String):
	var feet:Vector2=l._pos()
	var silver:int=g.town.data.silver
	await menu_action("guide_saga")
	for k in [cmd,"saga_close"]:await press(k)
	if not ok(l.kind=="city" and l.region==34 and feet.distance_to(l._pos())<.2 and not g.saga.ready() and not g.saga.receipt and g.saga.paid==222 and w.travel_target==null,"switch in place without payment "+cmd):return
	if not parked222():return
	await portable67()
	if not failed.is_empty() or not parked222():return
	ok(l.kind=="city" and feet.distance_to(l._pos())<.2 and g.saga.current()==222 and not g.saga.ready() and g.saga.paid==222 and g.town.data.silver==silver,"same square after DR34 "+cmd)

func shift222(side:int):
	var stairs:=Door222.SITES
	var vow:=Vow222.SITES
	var room:String=Vow222.ROOMS[side]
	var key:String=vow[side+1]
	var partial:=5 if side else 4
	await venue("dungeon")
	if not failed.is_empty():return
	if not l.done("secret"):await use130("secret")
	await use130(stairs[0])
	await use130(stairs[1+side])
	if not failed.is_empty():return
	if not side:
		await use130(stairs[0])
		steer180(l.sites[stairs[0]].pos+Vector2.RIGHT*.5)
		await press("nearby")
	if not ok(Door222.stage(g.saga)==partial and not g.saga.ready(),"leave one pin or the suspended weight "+str([l._pos(),Door222.stage(g.saga)])):return
	fight_inside()
	await venue("exit")
	await switch222("saga_oath")
	if not failed.is_empty():return
	if not ok(Vow222.live(g.saga) and l.saga_site()==room and l.sites.has(vow[0]),"recall the answer from 212"):return
	await venue(room)
	await station151(key)
	if not failed.is_empty():return
	if side:
		steer180(l.sites[key].pos+Vow222.MARKS[0])
		for j in 90:frame_inside()
		await press("nearby")
	var oath_stage:=4 if side else 1
	if not ok(Vow222.stage(g.saga)==oath_stage and not g.saga.ready(),"interrupt the rhythm or stop at the first footprint"):return
	await venue("exit")
	await switch222("saga_fight")
	if not failed.is_empty():return
	if not ok(not l.sites.has(vow[0]) and l.saga_site()=="dungeon" and Door222.stage(g.saga)==partial,"no parcel at the stairs"):return
	await switch222("saga_trace")
	if not failed.is_empty():return
	if not ok(l.saga_site()==stairs[3] and not l.sites.has(vow[0]),"Lilac alone receives the witness"):return
	await station151(stairs[3])
	await station151(stairs[4+side])
	var clue:=4 if side else 2
	if not ok(Door222.stage(g.saga,889)==clue and not g.saga.ready(),"leave the queue or unsealed wax"):return
	await switch222("saga_trace")
	if not failed.is_empty():return
	if not ok(l.saga_site()=="dungeon" and Door222.stage(g.saga)==partial and Door222.stage(g.saga,889)==clue and Vow222.stage(g.saga)==oath_stage,"three independent partial paths after DR34"):return
	for k in [888,889,890]:
		if not ok(not g.saga.witness.history.has(k),"no result yet "+str(k)):return
	if not ok(not l.sites.has(stairs[3]) and not l.sites.has(vow[0]),"no abandoned station after leaving the queue"):return
	if side:
		await switch222("saga_oath")
		if not failed.is_empty():return
		await venue(room)
		if not ok(l.saga_site()==key and Vow222.stage(g.saga)==4,"resume on the second footprint"):return
		steer180(l.sites[key].pos+Vow222.MARKS[1])
		for j in 90:frame_inside()
		await press("nearby")
		if not ok(Vow222.stage(g.saga)==5 and l.saga_site()=="exit" and not g.saga.ready(),"carry the parcel upstairs"):return
		await venue("exit")
		await station151(vow[0])
	else:
		await venue("dungeon")
		if not ok(l.done("secret") and Door222.stage(g.saga)==4 and l.saga_site()==stairs[0],"resume at the remaining pin"):return
		await use130(stairs[0])
		if not failed.is_empty():return
		steer180(l.sites[stairs[0]].pos+Vector2.LEFT*.5)
		await press("nearby")
	var winning:=890 if side else 888
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.encounter()[0]=="read" and g.saga.witness.history.get(winning)==[34,"city" if side else "dungeon",side],"one physical result "+str([g.page,l.kind,l._pos(),g.notice])):return
	var due:int=g.town.data.silver+g.saga.silver(222)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.passed and g.saga.encounter()[0]=="deed" and not g.saga.receipt and g.town.data.silver<due,"no payment before the name is chosen"):return
	await press("saga_pick"+str(1-side))
	if not ok(g.saga.receipt and g.saga.paid==223 and g.town.data.silver==due and l._pos().distance_to(feet)<.2,"pay once without moving"):return
	for k in [888,889,890]:
		if not ok(not g.saga.witness.progress.has(k) and g.saga.witness.history.has(k)==(k==winning),"one winning entry before reload "+str(k)):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==223 and s.paid==223 and g.town.data.silver==due and s.used_paths.get(222,-1)==(1 if side else -1) and not s.traces.has(222) and s.promise(228)==1-side,"only the winning route, name and payment survive"):return
	for k in [888,889,890]:
		if not ok(not s.witness.progress.has(k) and s.witness.history.has(k)==(k==winning),"retire abandoned work "+str(k)):return
	if l.kind=="dungeon":await venue("exit")
	if not ok(not l.sites.has(stairs[3]) and l.sites.has(vow[0])==bool(side),"no unfinished queue in town"):return
	await venue(room)
	if not ok(l.sites.has(key)==bool(side),"abandoned promise does not reappear"):return
	await venue("exit")
	await venue("dungeon")
	if not ok(l.done("secret") and l.sites.has(stairs[0])==(side==0),"permanent grille and only the winning stair"):return
	if side:await venue("exit")
	else:fight_inside()
	var balance:int=g.town.data.silver
	for visit in 2:
		if side:await station151(vow[0])
		else:await use130(stairs[0])
		if not ok(g.notice==(Vow222.AFTER[1] if side else Door222.AFTER[0]) and g.saga.paid==223 and g.town.data.silver==balance,"no duplicate payment on visit "+str(visit+1)+" "+g.notice):return
	print("SHIFT222 ",side," ",reloads," DR34 ",taps," taps ",local_steps," steps ",underground," attacks")
