extends "tanya261.gd"

func go():
	await start_eight(261,switch261)

func change261(i:int):
	var feet:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not failed.is_empty():return
	var k:String=Tanya261.SITES[i]
	if not ok(l.sites.has(k) and l.saga_site()==k and not l.sites.has(Tanya261.SITES[1-i]) and g.saga.tracing==bool(i),"only the selected work is present"):return
	if not ok(feet.distance_to(l._pos())<.2 and not w.travel_target,"journal changes no position"):return
	await resume261(i,Tanya261.stage(g.saga,1044+i),l.sites[k].pos)
	if not failed.is_empty():return
	await station151(k)

func switch261(side:int):
	var clue:=1-side
	var wallet:int=g.town.data.silver
	var archive:Dictionary=g.saga.witness.history.duplicate(true)
	await approach261(0,side)
	if not failed.is_empty():return
	await approach261(1,clue)
	if not failed.is_empty():return
	for i in [0,1,0]:
		await change261(i)
		if not failed.is_empty():return
		var s=g.saga
		if not ok(Tanya261.stage(s)==2+side and Tanya261.stage(s,1045)==2+clue and s.witness.history==archive and s.paid==261 and not s.ready() and not s.main_count and not s.trace_count and g.town.data.silver==wallet,"two incomplete tasks, no premature evidence or pay"):return
	await pair261(side,clue)
	if not failed.is_empty():return
	if not ok(g.town.data.silver==wallet+g.saga.silver(261) and g.saga.paid==262,"one reward after both interruptions"):return
	print("SWITCH261 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")

func approach261(i:int,side:int):
	if not Tanya261.stage(g.saga,1044+i):
		await super.approach261(i,side)
		return
	if i:
		await menu_action("guide_saga")
		for cmd in ["saga_trace","saga_close"]:await press(cmd)
		if not failed.is_empty():return
	var key:String=Tanya261.SITES[i]
	if not ok(l.saga_site()==key and l.sites.has(key) and Tanya261.stage(g.saga,1044+i)==2+side,"no second interview after selecting the route"):return
	await station151(key)
	if not failed.is_empty():return
	var p:Vector2=l.sites[key].pos
	steer180(p+Vector2.RIGHT*(.58 if side else -.58))
	await resume261(i,2+side,p)
