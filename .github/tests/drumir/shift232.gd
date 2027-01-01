extends "kids232.gd"

func go():
	await start_eight(232,shift232)

func switch232(trace:bool):
	var pos:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(l._pos().distance_to(pos)<.2 and g.saga.tracing==trace and not g.saga.ready() and w.travel_target==null,"leave the escort without jumping"):return
	await portable67()
	if not failed.is_empty():return
	ok(l.kind=="city" and l.region==12 and l._pos().distance_to(pos)<.2 and g.saga.tracing==trace,"same place and lead after import")

func shift232(side:int):
	var keys:=Kids232.SITES
	await station151("companion")
	await station151(keys[side])
	if side:
		steer180(l.sites[keys[1]].pos+Vector2.LEFT*.61)
		await press("nearby")
	var stage:=2+2*side
	if not ok(Kids232.stage(g.saga)==stage,"begin the escort"):return
	await switch232(true)
	if not failed.is_empty() or not ok(l.saga_site()=="house" and not l.sites.has(keys[2]),"hide the unfinished banner while helping the cook"):return
	await venue("house")
	await station151(keys[3+2*side])
	if not ok(Kids232.stage(g.saga,929)==1+side and Kids232.stage(g.saga)==stage,"set aside the bowl or token"):return
	await venue("exit")
	await switch232(false)
	if not failed.is_empty() or not ok(l.saga_site()==keys[2] and l.sites[keys[side]].kids.size()==2-side,"resume the right group"):return
	await station151(keys[2])
	if not g.saga.ready():
		steer180(l.sites[keys[2]].pos)
		for tick in 660:
			if l.sites[keys[2]].ready:break
			frame_inside()
		await press("nearby")
	if not ok(g.page=="saga" and Kids232.result(g.saga,928)==side and Kids232.result(g.saga,929)<0,"only the children arrived"):return
	await press("saga_close")
	await switch232(true)
	if not failed.is_empty():return
	await venue("house")
	if not ok(l.saga_site()==keys[4] and Kids232.stage(g.saga,929)==side+1 and g.saga.paid==232 and not g.saga.ready(),"return to the unfinished meal"):return
	print("SHIFT232 ",side," ",reloads," DR34 ",taps," taps ",local_steps," steps")
