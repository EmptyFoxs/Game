extends "murash202.gd"

const Tail203=preload("res://saga/tail203.gd")

func murash202(side:int):
	await super.murash202(side)
	if failed.is_empty():await tail203(side)

func stride203(side:int):
	var keys:=Tail203.SITES
	if g.page!="saga":await menu_action("guide_saga")
	var origin:Vector2=l._pos()
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(origin)<.2 and l.saga_site()==keys[1],"trace without transfer"):return
	if not space185(keys):return
	g.saga.signal_event("landmark",7,"")
	await station151(keys[0])
	if not ok(not g.saga.ready() and not Tail203.stage(g.saga,813),"no measure from stone alone"):return
	await station151(keys[1+side])
	await portable67()
	if not failed.is_empty():return
	if not ok(Tail203.stage(g.saga,813)==(4 if side else 1),"cord or drum restored"):return
	if side:
		var item:Dictionary=l.sites[keys[2]]
		for beat in [4,5]:
			await press("nearby")
			if not ok(Tail203.stage(g.saga,813)==beat,"early beat ignored"):return
			for frame in 140:
				if item.hit:break
				frame_inside()
			if not ok(item.hit and item.stick.rotation.z<.22,"mallet on skin"):return
			await view159("tail203-beat"+str(beat))
			await press("nearby")
			if not ok(Tail203.stage(g.saga,813)==beat+1,"count the beat"):return
	else:
		await station151(keys[0])
		if not ok(Tail203.stage(g.saga,813)==1 and not g.saga.ready(),"one knot too short"):return
		await station151(keys[1])
		if not ok(Tail203.stage(g.saga,813)==2,"two knots"):return
		await view159("tail203-cord")
	await station151(keys[0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(813)==[7,"city",side],"measure the last child "+g.notice):return
	origin=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and origin.distance_to(l._pos())<.2,"choose beside stone"):return
	if not g.saga.ready():await press("saga_close")

func net203(j:int):
	if not failed.is_empty():return
	await along169(Tail203.PLACES[j])
	if not ok(w.focus==Tail203.STANDS[j] and w.travel_target==null,"stand by "+str([j,w.focus,w.pos()])):return
	var item:Dictionary=w.objs[w.focus]
	var prev:=Tail203.stage(g.saga)
	for frame in 230:
		if not item.inside:break
		advance()
	await press("world_use")
	if not ok(Tail203.stage(g.saga)==prev,"missed pounce"):return
	for frame in 230:
		if item.inside:break
		advance()
	if not ok(item.inside and absf(item.beast.position.z)<.73,"catch at centre"):return
	await view159("tail203-net"+str(j))
	await press("world_use")

func herd203(side:int):
	await venue("exit")
	if not ok(w.active and w.objs.has_all(Tail203.STANDS) and w.travel_target==null,"walk out of Frontier"):return
	for key in Tail203.STANDS:
		var item:Dictionary=w.objs[key]
		if not ok(w.valid(item.pos,.48) and w.data.land(item.pos) and item.node.is_visible_in_tree(),"snares on land "+key):return
	for i in 2:g.saga.signal_event("kill",7,"")
	if not ok(not g.saga.main_count and not g.saga.ready(),"ordinary kills give no credit"):return
	for point in [Vector2(9.,291.3),Vector2(13.6,290.7),Vector2(14.,286.)]:await along169(point)
	var pen:Vector2=Tail203.PLACES[2]
	if side:
		await along169(pen)
		await press("world_use")
		if not ok(Tail203.stage(g.saga)==4,"bait from pen"):return
		await along169(Tail203.CROSS)
		if not ok(Tail203.stage(g.saga)==6,"drum brings pack to crossroads"):return
		await along169(Tail203.CROSS+Vector2(-2.,0.))
		if not ok(Tail203.stage(g.saga)==4,"pack lost on turn"):return
		await along169(Tail203.CROSS)
	else:
		await net203(1)
		await press("world_use")
		if not ok(Tail203.stage(g.saga)==2,"same animal cannot count twice"):return
	await transfer169()
	if not failed.is_empty():return
	if not ok(Tail203.stage(g.saga)==(6 if side else 2) and l.saga_world_point()==(pen if side else Tail203.PLACES[0]),"resume with same quarry"):return
	if side:
		await along169(Vector2(17.5,283.))
		await view159("tail203-follow")
	else:
		await net203(0)
		if not ok(Tail203.stage(g.saga)==3,"both nets closed"):return
	await along169(pen)
	for frame in 180:
		if not side or Tail203.stage(g.saga)==7:break
		advance()
	if not ok(w.focus==Tail203.STANDS[2] and not g.saga.ready() and Tail203.stage(g.saga)==(7 if side else 3),"only at pen "+str([w.focus,w.pos(),Tail203.stage(g.saga)])):return
	await press("world_use")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(812)==[7,"field",side],"tail safe "+g.notice):return
	await press("saga_close")
	await press("world_use")
	if not ok(g.notice==Tail203.AFTER[side],"pen revisited "+g.notice):return
	await view159("tail203-safe"+str(side))
	for point in [Vector2(14.,286.),Vector2(13.6,290.7),Vector2(9.,291.3)]:await along169(point)
	await road(w.center(7)+l.DOOR,"return to Frontier","door7")

func tail203(side:int):
	if not ok(l.active and l.kind=="city" and l.region==7 and Tail203.live(g.saga),"start 203 in Frontier"):return
	for clue in [bool(side),not bool(side)]:
		if clue:await stride203(side)
		else:await herd203(side)
		if not failed.is_empty():return
	if g.page!="saga":await menu_action("guide_saga")
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no arithmetic after rescue"):return
	var feet:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(203)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==204 and g.town.data.silver==due and l._pos().distance_to(feet)<.2,"pay once in Frontier"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==204 and g.saga.traces.get(203)==1-side and Tail203.result(g.saga,812)==side and Tail203.result(g.saga,813)==side,"save catches and measure"):return
	await station151(Tail203.SITES[0])
	if not ok(g.notice==Tail203.SIGNS[side] and g.town.data.silver==due and not g.saga.ready(),"return to stone "+g.notice):return
	print("TAIL203 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
