extends "ruby246.gd"

func go():
	await start_eight(246,shift246)

func pending246(main:int,clue:int)->bool:
	var s=g.saga
	if not ok(s.active and s.paid==246 and s.current()==246 and not s.ready() and not s.receipt and not s.passed and not s.main_count and not s.trace_count and s.decision<0,"no credit or payment while both tools are in use"):return false
	if not ok(Ruby246.stage(s)==main and Ruby246.stage(s,985)==clue and Ruby246.result(s,984)<0 and Ruby246.result(s,985)<0,"two separate unfinished actions "+str(s.witness.progress)):return false
	return ok(not s.oath and not s.scout and not s.witness.progress.has(986) and not s.witness.history.has(986) and not s.deeds.has(246),"no shortcut or decision by switching leads")

func switch246(trace:bool):
	var main:=Ruby246.stage(g.saga)
	var clue:=Ruby246.stage(g.saga,985)
	var feet:Vector2=l._pos()
	var before:String=g.saga.instructions()
	var cash:int=g.town.data.silver
	var floor_id:bool=l.kind=="dungeon"
	var key:String=Ruby246.SITES[int(floor_id)]
	var here:=floor_id==trace
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not failed.is_empty() or not pending246(main,clue):return
	for restore in 2:
		if restore:await portable67()
		if not failed.is_empty() or not pending246(main,clue):return
		if not ok(l.active and l.region==35 and l.kind==("dungeon" if floor_id else "forge") and g.saga.tracing==trace and l._pos().distance_to(feet)<.3 and not w.travel_target and g.town.data.silver==cash,"stay in place on switching and importing"):return
		if not ok(l.sites.has(key)==here and l.saga_site()==(key if here else "exit") and not l.sites.has(Ruby246.SITES[int(not floor_id)]),"remove the unused tool or resume on this floor"):return
		if not ok(g.saga.instructions()!=before and g.saga.instructions()==Ruby246.hint(g.saga),"update the current hint "+g.saga.instructions()):return
		if not here and not ok(("сундук" if trace else "кузниц") in g.saga.instructions(),"point to the other room"):return
		if floor_id and not ok(Ruby246.room(l) and l.done("chest"),"the chest remains open"):return

func shift246(side:int):
	var comb:String=Ruby246.SITES[0]
	var bead:String=Ruby246.SITES[1]
	var main:=6 if side else 4
	var clue:=4-side
	await venue("forge")
	await choose246(false,side)
	if not failed.is_empty():return
	var p:Vector2=l.sites[comb].pos
	if side:
		for stroke in 2:
			steer180(p+Vector2.UP*.58)
			steer180(p+Vector2.DOWN*.58)
		await press("nearby")
	else:
		for offset in [Vector2.UP*.6,Vector2.ZERO]:
			steer180(p+offset)
			await press("nearby")
	if not pending246(main,0):return
	await switch246(true)
	if not failed.is_empty():return
	await venue("exit")
	await venue("dungeon")
	if not failed.is_empty() or not ok(Ruby246.room(l),"go down from the city"):return
	if not l.done("chest"):await use130("chest")
	if not failed.is_empty() or not pending246(main,0):return
	await choose246(true,1-side)
	if not failed.is_empty():return
	var tray:Dictionary=l.sites[bead]
	var q:Vector2=tray.pos
	if side:
		steer180(q)
		for tick in 150:
			if tray.ready:break
			frame_inside()
		await press("nearby")
	else:
		steer180(q+Ruby246.MARKS[0])
		if not ok(tray.count==1,"begin with the left thread"):return
	if not pending246(main,clue):return
	await switch246(false)
	if not failed.is_empty():return
	await switch246(true)
	if not failed.is_empty():return
	tray=l.sites[bead]
	if not ok(tray.tool.visible and tray.pos.distance_to(q)<.01 and pending246(main,clue),"recover the chosen device beside the chest"):return
	if side:
		for tick in 150:
			if tray.ready:break
			frame_inside()
		if not ok(tray.ready and tray.title=="Ми!","resume with the second syllable"):return
	else:
		for offset in Ruby246.MARKS:steer180(q+offset)
		if not ok(tray.ready and tray.count==3,"retrace the sight lines in reverse order"):return
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and Ruby246.result(g.saga,985)==1-side and Ruby246.stage(g.saga)==main,"only the bead is complete"):return
	for cmd in ["saga_care" if side else "saga_watch","saga_close"]:await press(cmd)
	if not ok(g.saga.decision==1-side and not g.saga.ready() and not g.saga.main_count and l.sites.has(bead) and l.saga_site()=="exit" and g.saga.paid==246,"the permanent clue stays after support"):return
	await march243("exit")
	await venue("forge")
	await portable67()
	if not failed.is_empty():return
	if not ok(l.saga_site()==comb and l.sites[comb].pos.distance_to(p)<.01 and l.sites[comb].tool.visible and Ruby246.stage(g.saga)==main and Ruby246.result(g.saga,985)==1-side,"resume just before the final reveal"):return
	await station151(comb)
	steer180(p+(Vector2.LEFT if side else Vector2.DOWN)*.6)
	if not side:
		for tick in 55:frame_inside()
	var balance:int=g.town.data.silver
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and Ruby246.result(g.saga,984)==side and not g.saga.witness.progress.has(984) and not g.saga.witness.progress.has(985) and g.saga.paid==246 and g.town.data.silver==balance,"clear both orders before reporting"):return
	var due:int=balance+g.saga.silver(246)
	for cmd in ["saga_pick0","saga_pick"+str(side),"saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==247 and s.paid==247 and s.deeds.get(246)==side and s.traces.get(246)==1-side and Ruby246.result(s,984)==side and Ruby246.result(s,985)==1-side and g.town.data.silver==due,"one payment for both recovered jobs"):return
	print("SHIFT246 ",side," ",reloads," DR34 ",taps," taps ",local_steps," steps ",underground," attacks")
