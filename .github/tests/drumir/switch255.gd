extends "braces255.gd"

func go():
	await start_eight(255,switch255)

func switch_job255(i:int):
	var feet:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not failed.is_empty():return
	var key:String=Braces255.SITES[i]
	if not ok(l.kind=="dungeon" and g.saga.tracing==bool(i) and l._pos().distance_to(feet)<.2 and not w.travel_target,"stay by the last tool"):return
	if not ok(l.sites.has(key) and not l.sites.has(Braces255.SITES[1-i]) and not g.saga.ready(),"keep just the selected unfinished job"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.sites.has(key) and l.saga_site()==key and l._pos().distance_to(feet)<.2 and g.saga.paid==255,"restore the active job"):return
	await use130(key)

func switch255(side:int):
	var tool:String=Braces255.SITES[0]
	var plumb:String=Braces255.SITES[1]
	await venue("dungeon")
	if not failed.is_empty() or not space185([tool]):return
	await use130(tool)
	var a:Vector2=l.sites[tool].pos
	steer180(a+Vector2.RIGHT*(.56 if side else -.56))
	await press("nearby")
	await reload255(0,2+side,a)
	if not failed.is_empty():return
	if not l.done("chest"):await use130("chest")
	if not ok(l.done("chest") and not g.saga.trace_count,"loot is not testimony"):return
	await switch_job255(1)
	if not failed.is_empty():return
	var b:Vector2=l.sites[plumb].pos
	steer180(b+Vector2.RIGHT*(-.56 if side else .56))
	await press("nearby")
	await reload255(1,3-side,b)
	if not failed.is_empty():return
	await venue("exit")
	await portable67()
	if not failed.is_empty():return
	if not ok(l.kind=="city" and l.saga_site()=="dungeon" and not g.saga.ready(),"no automatic descent"):return
	await venue("dungeon")
	if not failed.is_empty():return
	for i in [0,1]:
		await switch_job255(i)
		if not failed.is_empty():return
		var s=g.saga
		var key:String=Braces255.SITES[i]
		if not ok(l.sites[key].pos.distance_to(b if i else a)<.01 and l.done("chest") and Braces255.stage(s)==2+side and Braces255.stage(s,1021)==3-side,"both choices survive and both stations keep their positions"):return
		if not ok(not s.ready() and not s.receipt and not s.main_count and not s.trace_count and s.paid==255,"no double payment for two partial jobs"):return
	await survey255(1-side)
	if not failed.is_empty():return
	if not ok(l.sites.has(tool) and l.sites.has(plumb) and l.saga_site()==tool and g.saga.decision==side,"resume the arch beside the finished survey"):return
	await use130(tool)
	await brace255(side)
	if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.paid==255 and not g.saga.receipt,"the hour still belongs to the player"):return
	print("SWITCH255 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
