extends "cross201.gd"

const Wing201=preload("res://saga/wing201.gd")

func gate200(side:int):
	await super.gate200(side)
	if failed.is_empty():await wing201(side)

func lock201(side:int):
	var keys:=Wing201.SITES
	if g.page!="saga":await menu_action("guide_saga")
	var origin:Vector2=l._pos()
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(origin)<.2 and l.saga_site()=="dungeon","trace without transfer"):return
	await venue("dungeon")
	if not ok(l.under_city and Wing201.room(l) and l.sites.has_all(keys),"tools beside the chest"):return
	if not l.done("chest"):
		await use130(keys[0])
		if not ok(not Wing201.stage(g.saga,805),"no cast before chest"):return
		await use130("chest")
	if not ok(l.done("chest") and not g.saga.ready() and not g.saga.trace_count,"chest alone not enough"):return
	await use130(keys[side])
	await portable67()
	if not failed.is_empty():return
	if not ok(Wing201.stage(g.saga,805)==(3 if side else 1) and l.saga_site()==keys[1],"tool saved"):return
	if side:
		await press("nearby")
		if not ok(not g.saga.ready() and Wing201.stage(g.saga,805)==3,"too early to extract spring"):return
		for frame in 210:
			if l.sites[keys[1]].open:break
			frame_inside()
		if not ok(l.sites[keys[1]].open and l.sites[keys[1]].spring.scale.y<.39,"spring compressed"):return
		await view159("wing201-coil")
		await press("nearby")
	else:
		await use130(keys[1])
		if not ok(Wing201.stage(g.saga,805)==2 and not g.saga.ready(),"copy grooves first"):return
		await use130(keys[0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(805)==[7,"dungeon",side],"recover spare part "+g.notice):return
	origin=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and origin.distance_to(l._pos())<.2,"choose at workbench"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func act201(j:int,dx:=0.):
	if not failed.is_empty():return
	await along169(Wing201.PLACES[j]+Vector2(dx,0.))
	if not ok(w.focus==Wing201.STANDS[j] and w.travel_target==null,"focus on "+str([j,w.focus,w.pos()])):return
	await press("world_use")

func lift201(side:int):
	await venue("exit")
	if not ok(w.active and w.objs.has_all(Wing201.STANDS) and w.travel_target==null,"walk out of Frontier"):return
	for key in Wing201.STANDS:
		var item:Dictionary=w.objs[key]
		if not ok(w.valid(item.pos,.48) and w.data.land(item.pos) and item.node.is_visible_in_tree(),"wreck on land "+key):return
	for i in 2:g.saga.signal_event("gather",7,"")
	if not ok(not g.saga.main_count and not g.saga.ready(),"ordinary resources cannot lift hatch"):return
	for point in [Vector2(8.3,292.),Vector2(8.3,297.)]:await along169(point)
	if side:
		await act201(2)
		await along169(Vector2(1.,304.))
		if not ok(not Wing201.stage(g.saga),"rope slips sideways"):return
		await act201(2)
		await along169(Vector2(-1.,302.2))
		if not ok(Wing201.stage(g.saga)==7,"first catch"):return
		await transfer169()
		if not failed.is_empty():return
		if not ok(Wing201.stage(g.saga)==7,"hold rope through DR34"):return
		await along169(Vector2(-1.,300.4))
		if not ok(Wing201.stage(g.saga)==9 and not g.saga.ready(),"spring saves final pull"):return
		await view159("wing201-counterweight")
		await act201(2)
	else:
		await act201(1)
		await act201(1)
		if not ok(Wing201.stage(g.saga)==2,"cannot take one hinge twice"):return
		await transfer169()
		if not failed.is_empty():return
		if not ok(Wing201.stage(g.saga)==2 and l.saga_world_point()==Wing201.PLACES[0],"recover spar hinge"):return
		await act201(0)
		await act201(2)
		if not ok(Wing201.stage(g.saga)==3,"cannot hammer from centre"):return
		await act201(2,-1.2)
		await press("world_use")
		if not ok(Wing201.stage(g.saga)==4 and not g.saga.ready(),"one hinge only"):return
		await act201(2,1.2)
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(804)==[7,"field",side],"hatch opened "+g.notice):return
	await press("saga_close")
	await act201(2)
	if not ok(g.notice==Wing201.AFTER[side] and w.objs[Wing201.STANDS[2]].lid.rotation.x>1.2,"look into cabin "+g.notice):return
	await view159("wing201-open"+str(side))
	for point in [Vector2(8.3,297.),Vector2(8.3,292.)]:await along169(point)
	await road(w.center(7)+l.DOOR,"return to Frontier","door7")

func wing201(side:int):
	if not ok(l.active and l.kind=="city" and l.region==7 and Wing201.live(g.saga),"start 201 in Frontier"):return
	for clue in [bool(side),not bool(side)]:
		if clue:await lock201(side)
		else:await lift201(side)
		if not failed.is_empty():return
	if g.page!="saga":await menu_action("guide_saga")
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no ordeal after the wreck"):return
	var feet:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(201)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==202 and g.town.data.silver==due and l._pos().distance_to(feet)<.2,"pay once in Frontier"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==202 and g.saga.traces.get(201)==1-side and Wing201.result(g.saga,804)==side and Wing201.result(g.saga,805)==side,"save hatch and tool"):return
	if l.kind=="city":await venue("dungeon")
	await use130(Wing201.SITES[0])
	if not ok(g.notice==Wing201.SIGNS[side] and g.town.data.silver==due and not g.saga.ready(),"return to workshop "+g.notice):return
	await venue("exit")
	if not ok(l.active and l.kind=="city" and l.region==7,"back in Frontier"):return
	print("WING201 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
