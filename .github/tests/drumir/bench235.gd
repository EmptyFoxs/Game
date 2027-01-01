extends "cross234.gd"

const Bench235=preload("res://saga/bench235.gd")

func debt235(clue:int):
	var keys:=Bench235.SITES
	var feet:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l.saga_site()=="market" and feet.distance_to(l._pos())<.2 and not g.saga.ready(),"follow the debt without jumping"):return
	await venue("market")
	if not failed.is_empty() or not space185(keys.slice(2)):return
	var k:String=keys[3+clue]
	if not ok(l.saga_site()==keys[2] and l.sites[keys[2]].person.who=="Разносчик","the snack seller is here"):return
	await station151(k)
	if not ok(not Bench235.stage(g.saga,941) and not g.saga.ready(),"no old account without the seller"):return
	await station151(keys[2])
	if not ok(Bench235.stage(g.saga,941)==1 and not g.saga.ready(),"listen before choosing the task"):return
	await station151(k)
	await portable67()
	if not failed.is_empty():return
	if not ok(Bench235.stage(g.saga,941)==2+clue and l.saga_site()==k and not g.saga.ready(),"restore the old account"):return
	var a:Dictionary=l.sites[k]
	var p:Vector2=a.pos
	if clue:
		steer180(p+Vector2.RIGHT*.62)
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"do not count the short marks first"):return
		steer180(p+Vector2.LEFT*.62)
		steer180(p+Vector2.DOWN*.62)
		if not ok(not a.first,"a broken alignment does not match the ledger"):return
		steer180(p+Vector2.LEFT*.62)
		steer180(p+Vector2.RIGHT*.62)
		if not ok(a.ready and a.part.position.x>.31,"match the two tally sticks "+str([p,l._pos(),a.title])):return
	else:
		steer180(p)
		for j in 260:
			if a.age>=3.18:break
			frame_inside()
		await press("nearby")
		if not ok(not a.ready and not a.first and a.part.mesh==a.crusts[2] and not g.saga.ready(),"a burnt slice won't settle the debt"):return
		for j in 260:
			if a.ready:break
			frame_inside()
		await press("nearby")
		if not ok(a.first and not a.ready and not g.saga.ready(),"the second side still needs cooking"):return
		for j in 210:
			if a.ready:break
			frame_inside()
		if not ok(a.ready and a.part.mesh==a.crusts[1] and absf(a.part.rotation.z)>2.9,"both sides are golden"):return
	await view159("bench235-market"+str(clue))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(941)==[34,"market",clue],"the vendor remembers "+str([g.page,g.notice,l.nearest()])):return
	feet=l._pos()
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing and feet.distance_to(l._pos())<.2,"separate backing from the evidence"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func wall235(side:int):
	var keys:=Bench235.SITES
	if not ok(l.kind=="city" and l.saga_site()=="companion" and l.visitor=="Ноль Пятый","return to Zero Five"):return
	if not space185(keys.slice(0,2)):return
	await station151(keys[side])
	if not ok(not Bench235.stage(g.saga) and not g.saga.ready(),"ask about the bite marks first"):return
	await station151("companion")
	if not ok(Bench235.stage(g.saga)==1 and not g.saga.ready() and g.page=="","a meeting does not solve the wall"):return
	await station151(keys[1-side])
	if not ok(Bench235.stage(g.saga)==3-side and not g.saga.ready(),"both methods available"):return
	await station151(keys[side])
	await portable67()
	if not failed.is_empty():return
	if not ok(Bench235.stage(g.saga)==2+side and l.saga_site()==keys[side] and not g.saga.ready(),"change the tool and restore the choice"):return
	var a:Dictionary=l.sites[keys[side]]
	var p:Vector2=a.pos
	if side:
		steer180(p+Vector2.LEFT*.62)
		await press("nearby")
		if not ok(not a.first and not g.saga.ready(),"no reference sound yet"):return
		steer180(p+Vector2.RIGHT*.62)
		await press("nearby")
		if not ok(a.first and not a.ready and not g.saga.ready(),"solid stone is not the hiding place"):return
		steer180(p+Vector2.LEFT*.62)
		if not ok(a.ready and a.part.position.x<-.3,"sound the hollow stone"):return
		await view159("bench235-wall")
		await press("nearby")
		if not ok(Bench235.stage(g.saga)==4 and not g.saga.ready() and l.saga_site()==keys[0],"take the rubbing back on foot"):return
		await portable67()
		if not failed.is_empty():return
		await station151(keys[0])
	else:
		steer180(p+Vector2.RIGHT*.62)
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"the right plate is empty"):return
		steer180(p+Vector2.LEFT*.62)
		steer180(p+Vector2.RIGHT*.62)
		if not ok(a.ready and a.part.position.x>.31,"carry the crust to the guard "+str([p,l._pos(),a.title])):return
		await view159("bench235-bread")
		await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(940)==[34,"city",side],"food or charcoal plan "+str([g.page,g.notice,l.nearest()])):return

func bench235(side:int):
	await pair235(side,side)

func pair235(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==34 and Bench235.live(g.saga),"start at the foot of the dome"):return
	for trace in [bool(side),not bool(side)]:
		if trace:await debt235(clue)
		else:await wall235(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","the actual deed decides the vow"):return
	var due:int=g.town.data.silver+g.saga.silver(235)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==236 and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"single payment in place"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==236 and s.answers[235]==side and s.traces.get(235)==1-clue and Bench235.result(s,940)==side and Bench235.result(s,941)==clue,"keep promise, evidence and backing separately"):return
	if not ok(s.echo(236).contains(Bench235.AFTER[side]) and s.echo(236).contains(Bench235.SIGNS[clue]),"both memories in journal"):return
	if l.kind=="market":await venue("exit")
	await venue("market")
	await station151(Bench235.SITES[2])
	if not ok(g.notice==Bench235.SIGNS[clue] and g.town.data.silver==due and not l.sites.has(Bench235.SITES[3]),"remember the debt "+g.notice):return
	steer180(l.sites[Bench235.SITES[2]].pos+Vector2(-.84,1.29))
	await view159("bench235-vendor"+str(clue))
	await venue("exit")
	await station151(Bench235.SITES[0])
	if not ok(g.notice==Bench235.AFTER[side] and l.sites.has(Bench235.SITES[1])==bool(side) and g.town.data.silver==due and s.paid==236 and not s.ready() and w.travel_target==null,"the shelter or plan remains with no duplicate reward "+g.notice):return
	steer180(l.sites[Bench235.SITES[0]].pos+Vector2(-.51,.72))
	await view159("bench235-return"+str(side))
	print("BENCH235 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
