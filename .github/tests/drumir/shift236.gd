extends "saw236.gd"

func go():
	await start_eight(236,shift236)

func switch236(trace:bool):
	var p:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing==trace and p.distance_to(l._pos())<.2 and not g.saga.ready() and w.travel_target==null,"switch between the yard and smithy on foot"):return
	await portable67()
	if not failed.is_empty():return
	ok(l.region==34 and l.kind=="city" and g.saga.tracing==trace and p.distance_to(l._pos())<.2,"resume at the same spot in the yard")

func shift236(side:int):
	var keys:=Saw236.SITES
	var cash:int=g.town.data.silver
	await venue("forge")
	await station151(keys[1])
	await station151(keys[0])
	if not failed.is_empty():return
	var p:Vector2=l.sites[keys[0]].pos
	steer180(p+Vector2.RIGHT*(.58 if side else -.58))
	await press("nearby")
	if side:
		for j in 48:frame_inside()
		if not ok(l.sites[keys[0]].age>.2,"tension the wire before leaving"):return
	else:
		for j in 5:frame_inside()
		await press("nearby")
	if not ok(Saw236.stage(g.saga)==2+side*2 and not g.saga.ready(),"interrupt the first tooth or the wire "+str([side,Saw236.stage(g.saga),g.notice])):return
	await venue("exit")
	await switch236(true)
	if not failed.is_empty() or not ok(l.saga_site()==keys[2],"leave the blade at the vise"):return
	await station151(keys[2])
	steer180(l.sites[keys[2]].pos+Vector2.RIGHT*(-.58 if side else .58))
	await press("nearby")
	if not ok(Saw236.stage(g.saga,945)==3-side and l.saga_site()==keys[3],"carry the other tool from the box"):return
	await switch236(false)
	if not failed.is_empty() or not ok(l.saga_site()=="forge" and not l.sites.has(keys[3]),"the inactive tray cannot be used"):return
	await venue("exit")
	await transfer169()
	if not failed.is_empty():return
	var gate:Vector2=w.center(34)+l.DOOR
	if not ok(l.saga_world_point()==gate and not g.saga.ready(),"return to the Citadel after exporting both jobs"):return
	await road(gate,"Witness","door34")
	if not failed.is_empty():return
	await venue("forge")
	if not failed.is_empty():return
	if not ok(l.saga_site()==keys[0] and l.sites[keys[0]].tool.visible and Saw236.stage(g.saga)==2+side*2,"the correct workpiece survives the trip"):return
	if side and not ok(is_zero_approx(l.sites[keys[0]].age),"loose wire must be tensioned again"):return
	await venue("exit")
	await switch236(true)
	if not failed.is_empty():return
	if not ok(l.saga_site()==keys[3] and l.sites[keys[3]].tool.visible and Saw236.stage(g.saga,945)==3-side and Saw236.stage(g.saga)==2+side*2,"resume at the tray without losing the blade"):return
	if not ok(g.saga.paid==236 and g.town.data.silver==cash and not g.saga.ready() and Saw236.result(g.saga,944)<0 and Saw236.result(g.saga,945)<0,"no work or payout by reloading"):return
	print("SHIFT236 ",side," ",reloads," DR34 ",taps," taps ",local_steps," steps")
