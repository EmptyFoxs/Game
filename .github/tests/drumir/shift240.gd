extends "cage240.gd"

func go():
	await start_eight(240,shift240)

var offer240:=0
var crossed240:=false

# Interrupt the normal spare-key route while both objectives have an
# unfinished physical action. Restore once with each lead selected.
func portable67():
	await super.portable67()
	if not failed.is_empty() or not offer240 or crossed240:return
	var k:String=Cage240.SITES[2]
	var n:=Cage240.stage(g.saga,961)
	if not ok(n in [2,3] and Cage240.stage(g.saga)==offer240 and g.saga.tracing,"the desk and lock both survive DR34"):return
	var p:Vector2=l._pos()
	for trace in [false,true]:
		await menu_action("guide_saga")
		for cmd in ["saga_trace","saga_close"]:await press(cmd)
		if not ok(g.saga.tracing==trace and not g.saga.ready() and l._pos().distance_to(p)<.2 and not w.travel_target,"change leads at the lock without moving"):return
		await super.portable67()
		if not failed.is_empty():return
		if not ok(Cage240.room(l) and l.done("chest") and l._pos().distance_to(p)<.2 and l.sites.has(k)==trace and l.saga_site()==(k if trace else "exit"),"restore only the selected tool in the nave"):return
		if not ok(Cage240.stage(g.saga,961)==n and Cage240.stage(g.saga)==offer240 and not g.saga.main_count and not g.saga.trace_count,"neither unfinished action gives credit"):return
	crossed240=true

func shift240(side:int):
	var keys:=Cage240.SITES
	crossed240=false
	offer240=0
	await venue("market")
	await station151(keys[0])
	await station151(keys[1])
	if not failed.is_empty():return
	if not ok(Cage240.stage(g.saga)==1,"inspect the collar before approaching the seller"):return
	var desk:Vector2=l.sites[keys[1]].pos
	steer180(desk+Vector2.RIGHT*(.6 if side else -.6))
	await press("nearby")
	if side:
		steer180(desk+Vector2.RIGHT*.6)
		await press("nearby")
	offer240=6 if side else 2
	if not ok(Cage240.stage(g.saga)==offer240 and not g.saga.ready(),"interrupt the trade with a single invoice or key"):return
	await spare240(1-side)
	if not failed.is_empty():return
	if not ok(crossed240 and not g.saga.tracing and not g.saga.ready() and not g.saga.main_count and g.saga.paid==240 and Cage240.stage(g.saga)==offer240,"finish only the independent clue"):return
	await venue("exit")
	await venue("market")
	await portable67()
	if not failed.is_empty():return
	if not ok(l.saga_site()==keys[side] and Cage240.stage(g.saga)==offer240 and Cage240.result(g.saga,961)==1-side and g.saga.decision==side,"resume exactly at the interrupted action"):return
	if side:
		await station151(keys[1])
		steer180(desk+Vector2.RIGHT*.6)
		await press("nearby")
		if not ok(Cage240.stage(g.saga)==6,"the retained right slip cannot be counted again"):return
		steer180(desk+Vector2.LEFT*.6)
		await press("nearby")
		if not ok(Cage240.stage(g.saga)==5 and l.saga_site()==keys[0],"present both slips"):return
	await station151(keys[0])
	if not side:
		for d:Vector2 in Cage240.TURN:steer180(l.sites[keys[0]].pos+d)
		await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and Cage240.result(g.saga,960)==side,"free the bear without trading twice"):return
	var due:int=g.town.data.silver+g.saga.silver(240)
	for cmd in ["saga_pick0","saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==241 and s.paid==241 and s.answers[240]==side and s.traces.get(240)==side and Cage240.result(s,961)==1-side and g.town.data.silver==due and not s.ready(),"single payment after resuming both leads"):return
	print("SHIFT240 ",side," ",reloads," DR34 ",taps," taps ",local_steps," steps ",underground," attacks")
