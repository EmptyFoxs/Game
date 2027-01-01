extends "cross239.gd"

const Cage240=preload("res://saga/cage240.gd")

func trade240(side:int):
	var keys:=Cage240.SITES
	if l.kind=="dungeon":await venue("exit")
	if not ok(l.kind=="city" and l.saga_site()=="market" and not g.saga.ready(),"walk to the market"):return
	await venue("market")
	if not failed.is_empty() or not space185(keys.slice(0,2)):return
	if not ok(l.saga_site()==keys[0] and not g.saga.main_count and l.sites[keys[1]].person.who=="Торговец","meet the bear before making an offer"):return
	await station151(keys[1])
	if not ok(not Cage240.stage(g.saga) and not g.saga.ready(),"no deal without seeing the lot"):return
	await station151(keys[0])
	if not ok(Cage240.stage(g.saga)==1 and not g.saga.ready() and l.saga_site()==keys[1] and "17" in g.notice,"read the number on the collar "+g.notice):return
	await view159("cage240-bear"+str(side))
	await station151(keys[1])
	var desk:Vector2=l.sites[keys[1]].pos
	steer180(desk)
	await press("nearby")
	if not ok(Cage240.stage(g.saga)==1,"the dealer cannot choose for you"):return
	steer180(desk+Vector2.RIGHT*(.6 if side else -.6))
	await press("nearby")
	if not ok(Cage240.stage(g.saga)==2+side and not g.saga.ready(),"take the key or demand receipts "+str([desk,l._pos(),l.nearest(),g.notice])):return
	if side:
		steer180(desk)
		await press("nearby")
		if not ok(Cage240.stage(g.saga)==3 and l.sites[keys[1]].title=="№71","the transposed number is a different lot"):return
		var first:=1 if g.saga.decision==1 else -1
		steer180(desk+Vector2.RIGHT*.6*first)
		await press("nearby")
		await press("nearby")
		var half:=6 if first==1 else 4
		if not ok(Cage240.stage(g.saga)==half and not g.saga.ready(),"one slip cannot be counted twice"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Cage240.stage(g.saga)==half and l.saga_site()==keys[1],"restore the first slip on DR34"):return
		steer180(desk-Vector2.RIGHT*.6*first)
		await view159("cage240-invoices")
		await press("nearby")
		if not ok(Cage240.stage(g.saga)==5 and l.saga_site()==keys[0] and not g.saga.ready(),"the matching pair only cancels the debt"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.saga_site()==keys[0] and not g.saga.main_count and Cage240.stage(g.saga)==(5 if side else 2),"bring the token key or proof back in person"):return
	await station151(keys[0])
	if not side:
		var a:Dictionary=l.sites[keys[0]]
		var p:Vector2=a.pos
		steer180(p+Cage240.TURN[0])
		steer180(p)
		steer180(p+Cage240.TURN[-1])
		await press("nearby")
		if not ok(not a.ready and not a.stroke and not g.saga.ready(),"the key does not turn straight through the lock"):return
		for d:Vector2 in Cage240.TURN:steer180(p+d)
		if not ok(a.ready and a.stroke==3 and absf(a.tool.rotation.z)<.01,"rotate the key in an arc "+str([p,l._pos(),a.stroke,a.title])):return
		await view159("cage240-turn")
		await press("nearby")
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(960)==[34,"market",side],"free the bear in person "+str([g.page,g.notice,l.nearest()])):return

func spare240(clue:int):
	var key:String=Cage240.SITES[2]
	var feet:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and feet.distance_to(l._pos())<.2 and not g.saga.ready() and not w.travel_target,"follow the key with no teleport"):return
	if l.kind=="market":await venue("exit")
	if not ok(l.kind=="city" and l.saga_site()=="dungeon","descend on foot"):return
	await venue("dungeon")
	if not failed.is_empty() or not old_nef237() or not space185([key]):return
	if Reserve237.result(g.saga,948)>=0 and not ok(l.sites.has_all(Reserve237.SITES),"the reserve remains in the nave"):return
	if Last239.result(g.saga,957)>=0 and not ok(l.sites.has(Last239.SITES[1]),"the hood remains at the gate"):return
	if not l.done("chest"):
		if not ok(l.saga_site()=="chest","find a real key"):return
		await use130(key)
		if not ok(not Cage240.stage(g.saga,961),"no key before opening the chest"):return
		await use130("chest")
	if not ok(l.done("chest") and l.saga_site()==key and not g.saga.ready() and not g.saga.trace_count,"the chest alone cannot decide the evidence "+str([l.saga_site(),g.notice])):return
	await use130(key)
	if not ok(Cage240.stage(g.saga,961)==1 and not g.saga.ready(),"test the extra key"):return
	var p:Vector2=l.sites[key].pos
	steer180(p+Vector2.RIGHT*(.6 if clue else -.6))
	await press("nearby")
	if not ok(Cage240.stage(g.saga,961)==2+clue and not g.saga.ready(),"choose the lever or wax "+str([p,l._pos(),g.notice])):return
	await portable67()
	if not failed.is_empty() or not old_nef237():return
	if not ok(Cage240.stage(g.saga,961)==2+clue and l.saga_site()==key and l.sites[key].pos.is_equal_approx(p),"resume at the same lock on DR34"):return
	var a:Dictionary=l.sites[key]
	steer180(p)
	for j in 100:frame_inside()
	await press("nearby")
	if not ok(not a.ready and not g.saga.ready() and is_zero_approx(a.age),"the centre neither lifts nor melts"):return
	steer180(p+Vector2.RIGHT*(.6 if clue else -.6))
	for j in 90:frame_inside()
	if not ok(a.ready and not g.saga.ready() and (a.tool.scale.y<.35 if clue else a.tool.position.y>1.15),"wait for the wax or lift the gate "+str([a.age,l._pos(),p])):return
	await press("nearby")
	if not ok(Cage240.stage(g.saga,961)==(4 if clue else 5) and not g.saga.ready(),"a second action is still needed"):return
	if clue:
		steer180(p)
		await press("nearby")
		if not ok(Cage240.stage(g.saga,961)==6 and not g.saga.ready(),"the imprint is soft"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Cage240.stage(g.saga,961)==5+clue and l.done("chest") and not g.saga.ready(),"the hooked gate or fresh impression survives"):return
	steer180(p)
	await press("nearby")
	if not ok(not g.saga.ready(),"give the animal room or let the impression cool"):return
	steer180(p+(Vector2.LEFT if clue else Vector2.DOWN)*.61)
	if clue:
		for j in 90:frame_inside()
	if not ok(l.sites[key].ready and not g.saga.ready(),"ready but not auto-finished"):return
	await view159("cage240-neighbour"+str(clue))
	await press("nearby")
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(961)==[34,"dungeon",clue],"resolve the second cage "+str([g.page,l.nearest(),g.notice])):return
	feet=l._pos()
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing and feet.distance_to(l._pos())<.2,"support independent of evidence"):return
	if not g.saga.ready():await press("saga_close")

func pair240(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==34 and Cage240.live(g.saga),"start in the Citadel "+str([l.kind,l.region,g.saga.current(),g.page])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await spare240(clue)
		else:await trade240(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","the deed determines the vow"):return
	var due:int=g.town.data.silver+g.saga.silver(240)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==241 and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"single payment on site"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==241 and s.answers[240]==side and s.traces.get(240)==1-clue and Cage240.result(s,960)==side and Cage240.result(s,961)==clue,"independent evidence, bargain and support"):return
	if not ok(s.echo(241).contains(Cage240.AFTER[side]) and s.echo(241).contains(Cage240.SIGNS[clue]),"keep both consequences "+s.echo(241)):return
	await venue("exit")
	await venue("dungeon")
	if not failed.is_empty() or not old_nef237():return
	await use130(Cage240.SITES[2])
	if not ok(g.notice==Cage240.SIGNS[clue] and l.done("chest") and g.town.data.silver==due,"the nave remembers the key "+g.notice):return
	await view159("cage240-lock"+str(clue))
	await venue("exit")
	await venue("market")
	await station151(Cage240.SITES[0])
	if not ok(g.notice==Cage240.AFTER[side] and not l.sites.has(Cage240.SITES[1]) and g.town.data.silver==due and s.paid==241 and not s.ready() and not w.travel_target,"empty cage, no duplicate payment "+g.notice):return
	await view159("cage240-return"+str(side))
	await venue("exit")
	print("CAGE240 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
