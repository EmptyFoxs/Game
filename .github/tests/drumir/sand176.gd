extends "crew175.gd"

const Dune176=preload("res://saga/sand176.gd")

func crew175(side:int):
	await super.crew175(side)
	if failed.is_empty():await sand176(side)

func approach176(index:int,offset:=Vector2.ZERO):
	if not failed.is_empty():return
	var goal:Vector2=Dune176.PLACES[index]+offset
	await along169(goal)
	if not ok(w.focus==Dune176.SITES[index],"beach focus "+str([w.focus,w.pos(),goal])):return
	await press("world_use")

func groove176(side:int):
	var start:Vector2=w.pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(w.active and w.pos().distance_to(start)<.25 and g.saga.tracing and not g.saga.ready(),"switch on site"):return
	g.saga.signal_event("gather",21,"")
	if not ok(not g.saga.trace_count,"ordinary gathering cannot move a raft"):return
	await approach176(0)
	if not ok(Dune176.stage(g.saga,705)==1,"bear claw"):return
	await along169(Dune176.PLACES[2])
	if not ok(not Dune176.stage(g.saga,705) and not g.saga.ready(),"wrong direction breaks groove"):return
	await approach176(0)
	var index:=1 if side else 3
	await along169(Dune176.PLACES[index])
	if not ok(Dune176.stage(g.saga,705)==2+side and not g.saga.ready(),"cut the channel by walking"):return
	await transfer169()
	if not ok(Dune176.stage(g.saga,705)==2+side,"groove survives DR34"):return
	await view159("sand176-groove"+str(side))
	await approach176(index)
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(705)==[21,"city",side],"fill the furrow "+str([g.page,g.notice])):return
	for cmd in ["saga_care" if side else "saga_watch","saga_close"]:await press(cmd)
	if not ok(g.saga.decision==1-side and not g.saga.tracing and not g.saga.ready(),"testimony remains independent"):return
	await along169(Dune176.PLACES[0])

func repel176():
	await approach176(0)
	if not ok(Dune176.stage(g.saga)==4 and g.saga.witness.history.get(705)==[21,"city",1] and Dune176.span(g.saga)>1.2,"channel slows the charge"):return
	await press("world_use")
	if not ok(Dune176.stage(g.saga)==4,"early shield misses"):return
	for i in 2:
		for frame in 148:
			if w.objs[Dune176.SITES[0]].strike:break
			advance()
		if not ok(w.objs[Dune176.SITES[0]].strike and g.notice=="Варан бросился! Бей по щиту!","moving lizard closes in"):return
		if not i:await view159("sand176-strike")
		await press("world_use")
		if not ok(Dune176.stage(g.saga)==5+i and not g.saga.ready(),"one blow per charge"):return
		if not i:
			await transfer169()
			if not ok(Dune176.stage(g.saga)==5,"one creature left"):return

func net176():
	await approach176(2)
	if not ok(not Dune176.stage(g.saga) and Dune176.slack(g.saga)<.7,"must walk around the stake"):return
	await approach176(2,Vector2(.89,0))
	if not ok(Dune176.stage(g.saga)==2,"water under raft leaves more slack"):return
	await transfer169()
	if not ok(Dune176.stage(g.saga)==2 and l.saga_world_point()==Dune176.target(w),"first loop and next knot"):return
	await approach176(1,Vector2(0,-1.47))
	if not ok(Dune176.stage(g.saga)==3 and not g.saga.ready(),"stretch a net across the approach"):return
	await view159("sand176-net")

func sand176(side:int):
	if not ok(l.active and l.kind=="city" and l.region==21 and Dune176.live(g.saga),"start 176 at the quay "+str([l.active,l.kind,g.page,g.saga.current()])):return
	await venue("exit")
	await road(Vector2(-449,240),"Beach road")
	await road(Vector2(-463,240),"Western landing")
	if not failed.is_empty():return
	if not ok(w.objs.has_all(Dune176.SITES) and w.travel_target==null and not g.saga.main_count,"arrive west of the port"):return
	for key in Dune176.SITES:
		var obj:Dictionary=w.objs[key]
		if not ok(w.valid(obj.pos,.46) and obj.node.is_visible_in_tree(),"reachable "+key):return
	g.saga.signal_event("kill",21,"")
	if not ok(not g.saga.main_count,"kills do not signal Andrey"):return
	await along169(Dune176.PLACES[0])
	await approach176(3)
	if not ok(not g.saga.ready() and not Dune176.stage(g.saga),"no signal before rescue"):return
	await groove176(1-side)
	if not failed.is_empty():return
	if side:await net176()
	else:await repel176()
	if not failed.is_empty():return
	await along169(Dune176.PLACES[0])
	await approach176(3)
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.encounter()[0]=="read" and g.saga.witness.history.get(704)==[21,"city",side],"signal replaces lights "+str([g.page,g.notice,g.saga.main_count])):return
	var where:Vector2=w.pos()
	var due:int=g.town.data.silver+g.saga.silver(176)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==177 and g.town.data.silver==due and where.distance_to(w.pos())<.1,"one payment at the landing"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await transfer169()
	if not failed.is_empty():return
	await approach176(0)
	if not ok(g.notice==Dune176.SIGNS[1-side],"visible channel on return "+g.notice):return
	await approach176(3)
	await view159("sand176-return"+str(side))
	if not ok(g.notice==Dune176.AFTER[side] and g.saga.current()==177 and g.town.data.silver==due and w.travel_target==null and w.pos().distance_to(where)<.6,"return on foot, no payment or relocation "+g.notice):return
	print("SAND176 ",side," ",taps," taps ",reloads," DR34 ",snappedf(length_m,.01)," m")
