extends "bell169.gd"

const Tide=preload("res://saga/tide170.gd")

func play169(side:int):
	await super.play169(side)
	if failed.is_empty():await sea170(side)

func strand170(_side:int):pass

func act170(j:int,label:String):
	await road(w.center(7)+Tide.OFFSETS[j],"tide170-"+label,Tide.SITES[j])

func preserve170():
	if not failed.is_empty():return
	var n:=Tide.stage(g.saga)
	var before=g.saga.witness.progress.get(680)
	var old=g.saga.witness.history.get(680)
	var sign=g.saga.witness.history.get(681)
	await transfer169()
	if not failed.is_empty():return
	ok(Tide.stage(g.saga)==n and g.saga.witness.progress.get(680)==before and g.saga.witness.history.get(680)==old and g.saga.witness.history.get(681)==sign,"barge and pennants saved in place "+str([n,Tide.stage(g.saga),old,sign]))

func aim170(aligned:bool):
	if not failed.is_empty():return
	for i in 415:
		if w.objs[Tide.SITES[2]].aim==aligned:return
		advance()
		if not failed.is_empty():return
	ok(false,"moving barge should pass between posts")

func sea170(side:int):
	if not ok(w.active and not l.active and g.saga.current()==170 and Tide.live(g.saga) and w.travel_target==null,"stay on the same shore for the sea"):return
	await strand170(1-side)
	for i in 7:advance()
	if not failed.is_empty():return
	if not ok(Tide.live(g.saga) and w.objs.has_all(Tide.SITES),"real coastal sites"):return
	for key in Tide.SITES:
		var obj:Dictionary=w.objs[key]
		if not ok(obj.node.visible and w.valid(obj.pos,.46),"free site "+key+str([obj.node.visible,w.valid(obj.pos,.46),obj.pos])):return
	g.saga.signal_event("gather",7,"0")
	if not ok(not g.saga.main_count and not g.saga.ready(),"random salvage does not answer Orcus"):return
	await act170(3,"empty-"+str(side))
	if not ok(not Tide.stage(g.saga) and not g.saga.ready(),"an empty tower cannot signal"):return
	if not side:
		await act170(0,"west")
		await act170(2,"arm")
		if not ok(Tide.stage(g.saga)==Tide.LOAD+Tide.WEST,"winch is loaded"):return
		aim170(false)
		await press("world_use")
		if not ok(Tide.stage(g.saga)==Tide.WEST and not g.saga.ready(),"miss keeps the flag"):return
		await press("world_use")
		aim170(true)
		await view159("tide170-aim")
		await press("world_use")
		if not ok(Tide.stage(g.saga)==Tide.HOOK and not g.saga.ready(),"line attached to barge"):return
		for i in 21:advance()
		if not ok(Tide.stage(g.saga)>Tide.HOOK and Tide.stage(g.saga)<Tide.MOORED,"winch working"):return
		await preserve170()
		if not failed.is_empty():return
		await act170(3,"discard")
		if not ok(Tide.stage(g.saga)==Tide.WEST and not g.saga.ready(),"leaving the winch after transfer keeps pennants"):return
		await act170(2,"retry")
		aim170(true)
		await press("world_use")
		for i in 80:advance()
		if not ok(Tide.stage(g.saga)==Tide.MOORED and not g.saga.ready() and w.focus==Tide.SITES[2],"finish mooring by hand"):return
		await press("world_use")
	else:
		var first:=0 if Tide.names(g.saga) else 1
		await act170(first,"first")
		if not ok(Tide.stage(g.saga)==1<<first,"one pennant"):return
		await preserve170()
		await act170(1-first,"second")
		if not ok(Tide.stage(g.saga)==Tide.FLAGS and not g.saga.ready(),"both recovered flags"):return
		var pole:Vector2=w.center(7)+Tide.OFFSETS[3]
		var correct:Vector2=Tide.target(w)
		await along169(2.*pole-correct)
		if not ok(w.focus==Tide.SITES[3],"tower below the wrecks "+str([w.focus,w.pos()])):return
		await view159("tide170-flags")
		await press("world_use")
		if not Tide.names(g.saga):
			if not ok(not g.saga.ready() and Tide.stage(g.saga)==Tide.FLAGS,"wrong bank cannot signal without the register"):return
			await along169(correct)
			await press("world_use")
	if not failed.is_empty():return
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.encounter()[0]=="read" and g.saga.witness.history.get(680)==[7,"city",side] and not Tide.stage(g.saga),"resolve the sea on site "+str([g.page,g.notice,Tide.stage(g.saga)])):return
	var place:Vector2=w.pos()
	var due:int=g.town.data.silver+g.saga.silver(170)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==171 and g.town.data.silver==due and place.distance_to(w.pos())<.1,"single payment on the shore"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await preserve170()
	await act170(2 if side else 3,"return-"+str(side))
	if not failed.is_empty():return
	await view159("tide170-return"+str(side))
	if not ok(w.objs[Tide.SITES[2]].line.visible==not bool(side) and g.notice==Tide.AFTER[side],"distinct shore on return "+g.notice):return
	ok(g.saga.current()==171 and g.town.data.silver==due and g.page=="" and w.travel_target==null,"follow Akimov from Frontier on foot")
	print("TIDE170 ",side," ",taps," taps ",reloads," DR34")
