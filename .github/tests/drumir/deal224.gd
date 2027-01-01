extends "lana223.gd"

const Deal224=preload("res://saga/deal224.gd")

func ransom224(clue:int):
	var keys:=Deal224.SITES
	var here:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(here)<.2 and not g.saga.ready() and l.saga_site()=="dungeon","no jump to the payouts"):return
	await venue("dungeon")
	if not ok(l.under_city and Deal224.room(l) and l.sites.has_all(keys.slice(3)) and not l.sites.has("fit34_work"),"pay chest in the nave "+str(l.sites.keys())):return
	if Door222.result(g.saga,888)>=0 and not ok(l.sites.has_all(Door222.SITES.slice(0,3)),"earlier service stairs still present"):return
	if not l.done("chest"):
		if not ok(l.saga_site()=="chest","loot before comparing sacks"):return
		await use130(keys[3])
		if not ok(not Deal224.stage(g.saga,897),"no sacks through the lid"):return
		await use130("chest")
	if not ok(l.done("chest") and not g.saga.ready() and l.saga_site()==keys[3],"loot alone gives no evidence"):return
	await use130(keys[4])
	if not ok(not Deal224.stage(g.saga,897),"cannot lock an empty safe"):return
	await use130(keys[3])
	if not ok(Deal224.stage(g.saga,897)==1,"compare both payments"):return
	await use130(keys[4+clue])
	if not ok(Deal224.stage(g.saga,897)==2+2*clue and not g.saga.ready(),"first key or threaded spool"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Deal224.stage(g.saga,897)==2+2*clue and l.done("chest") and l.saga_site()==keys[3+2*clue],"preserve the two payouts"):return
	if clue:
		var spool:Dictionary=l.sites[keys[5]]
		for j in 260:
			if spool.age<.8:break
			frame_inside()
		await press("nearby")
		if not ok(Deal224.stage(g.saga,897)==1 and not g.saga.ready(),"thread snaps under tension "+str([spool.age,l.nearest()])):return
		await use130(keys[5])
		for j in 260:
			if spool.ready:break
			frame_inside()
		if not ok(spool.ready and spool.part.position.y<.85,"wait for the thread to drop"):return
		await view159("deal224-seam")
		await press("nearby")
	else:
		await use130(keys[4])
		if not ok(Deal224.stage(g.saga,897)==2 and not g.saga.ready(),"one lock cannot secure the ransom"):return
		await use130(keys[3])
		if not ok(Deal224.stage(g.saga,897)==3 and l.saga_site()==keys[4],"key in the empty bag"):return
		await view159("deal224-key")
		await use130(keys[4])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(897)==[34,"dungeon",clue],"payout outcome "+str([g.page,g.notice,l.nearest()])):return
	here=l._pos()
	await press("saga_care" if clue else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-clue and l._pos().distance_to(here)<.2,"separate support"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func orders224(side:int):
	var keys:=Deal224.SITES
	if not ok(l.kind=="city" and l.saga_site()==keys[0] and l.visitor!="Авось","find the board and only one Av"):return
	if not space185(keys.slice(0,3)):return
	await station151(keys[1+side])
	if not ok(not Deal224.stage(g.saga),"no order without the papers"):return
	await station151(keys[0])
	if not ok(Deal224.stage(g.saga)==1 and not g.saga.ready(),"reading is only preparation"):return
	await station151(keys[1+side])
	if not ok(Deal224.stage(g.saga)==2+2*side and not g.saga.ready(),"set a trap or lay the sheets on glass"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.kind=="city" and Deal224.stage(g.saga)==2+2*side,"persist the choice"):return
	if side:
		var bait:Dictionary=l.sites[keys[2]]
		steer180(bait.pos)
		for j in 140:frame_inside()
		if not ok(Deal224.stage(g.saga)==4 and bait.at==bait.pos and not bait.path.is_empty(),"collector waits when observed"):return
		await station151(keys[1])
		if not ok(Deal224.stage(g.saga)==2,"can abandon the watch to try the glass"):return
		await station151(keys[2])
		var dest:Vector2=l.sites[keys[0]].pos
		var side_step:Vector2=bait.pos+Vector2.LEFT*2.76
		# Hide in a reachable side street clear of the collector's entire route.
		for j in 24:
			var spot:Vector2=bait.pos+Vector2.from_angle(j*TAU/24.)*2.95
			if not l.valid(spot,.42) or not l.clear_path(bait.pos,spot,.4):continue
			var away:=true
			var last:Vector2=bait.pos
			for p:Vector2 in bait.path:
				if Geometry2D.get_closest_point_to_segment(spot,last,p).distance_to(spot)<2.43:away=false
				last=p
			if away:
				side_step=spot
				break
		steer180(bait.pos)
		steer180(side_step)
		for j in 30:frame_inside()
		if not ok(bait.at.distance_to(bait.pos)>.6,"both purses leave the bench "+str([bait.pos,side_step,l._pos(),bait.at])):return
		await view159("deal224-collector")
		for j in 1100:
			if Deal224.stage(g.saga)==5:break
			frame_inside()
		if not ok(Deal224.stage(g.saga)==5 and bait.at==dest and not g.saga.ready(),"wait for the collector at Av "+str([bait.at,dest,bait.path,l._pos()])):return
	else:
		var glass:Dictionary=l.sites[keys[1]]
		steer180(glass.pos+Vector2.UP*.57)
		await press("nearby")
		if not ok(Deal224.stage(g.saga)==2 and not glass.ready,"out of register"):return
		steer180(glass.pos+Vector2.DOWN*.58)
		if not ok(glass.ready and glass.part.position.x<.16,"hold both marks against the light"):return
		await view159("deal224-glass")
		await press("nearby")
		if not ok(Deal224.stage(g.saga)==3 and l.saga_site()==keys[0],"return the evidence to Av"):return
	await station151(keys[0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(896)==[34,"city",side],"identify the client "+str([g.page,g.notice,l.nearest()])):return

func deal224(side:int):
	await pair224(side,side)

func pair224(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==34 and Deal224.live(g.saga),"start with Av "+str([l.kind,l.region,g.saga.current(),g.page])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await ransom224(clue)
		else:await orders224(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","evidence replaces the quiz"):return
	var due:int=g.town.data.silver+g.saga.silver(224)
	var here:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==225 and g.town.data.silver==due and l._pos().distance_to(here)<.2,"one payment on site"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==225 and g.saga.answers[224]==-1 and g.saga.traces.get(224)==1-clue and Deal224.result(g.saga,896)==side and Deal224.result(g.saga,897)==clue,"both outcomes and independent support survive DR34"):return
	if not ok(g.saga.echo(225).contains(Deal224.AFTER[side]) and g.saga.echo(225).contains(Deal224.SIGNS[clue]),"both outcomes reach the journal"):return
	if l.kind=="dungeon":await venue("exit")
	await venue("dungeon")
	if not ok(l.done("chest") and Deal224.room(l),"chest stays open after returning"):return
	await use130(Deal224.SITES[3])
	var balance:int=g.town.data.silver
	await use130(Deal224.SITES[3])
	if not ok(g.notice==Deal224.SIGNS[clue] and g.town.data.silver==balance and g.saga.paid==225,"no second ransom "+g.notice):return
	await view159("deal224-after"+str(clue))
	await venue("exit")
	balance=g.town.data.silver
	await station151(Deal224.SITES[0])
	if not ok(g.notice==Deal224.AFTER[side] and l.visitor!="Авось" and not l.sites.has(Deal224.SITES[1]) and g.town.data.silver==balance and g.saga.paid==225,"board remembers "+g.notice):return
	steer180(l.sites[Deal224.SITES[0]].pos+Vector2(-.82,1.45))
	await view159("deal224-board"+str(side))
	if not ok(l.active and l.kind=="city" and l.region==34 and g.saga.current()==225 and not g.saga.ready(),"walk to the petition"):return
	print("DEAL224 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
