extends "last239.gd"

const Vow239=preload("res://saga/vow239.gd")

func go():
	await start_eight(239,vow239)

func bells239(key:String):
	for j in 2:
		var a:Dictionary=l.sites[key]
		steer180(a.pos+(Vow239.LEFT if j else Vow239.RIGHT))
		await press("nearby")
		if not ok(not a.open and Vow239.stage(g.saga)==j+1,"wrong bell leaves the signal incomplete"):return
		steer180(a.pos+(Vow239.RIGHT if j else Vow239.LEFT))
		for step in 260:
			if a.open:break
			frame_inside()
		if not ok(a.open and a.part.visible and l.nearest()==key and (a.part.rotation.z>.6 if j else a.part.rotation.z<-.6),"pendulum reaches the right bell "+str([a.title,l._pos(),a.pos,a.part.rotation.z])):return
		await view159("vow239-bell"+str(j))
		await press("nearby")
		if not ok(Vow239.stage(g.saga)==2+j and not g.saga.ready(),"one distinct stroke at a time"):return
		if not j:
			await portable67()
			if not failed.is_empty() or not ok(Vow239.stage(g.saga)==2 and l.saga_site()==key,"first stroke survives DR34"):return

func hatch239(key:String):
	var a:Dictionary=l.sites[key]
	steer180(a.pos+Vow239.LEFT)
	for j in 170:frame_inside()
	await press("nearby")
	if not ok(not a.open and Vow239.stage(g.saga)==4,"closed shutter blocks the letter"):return
	for attempt in 2:
		steer180(a.pos+Vow239.RIGHT)
		if not ok(a.part.position.y>1.53,"shutter up "+str([l._pos(),a.pos,a.part.position])):return
		steer180(a.pos+Vow239.LEFT)
		if not ok(a.open and l.nearest()==key,"reach the letter slot "+str([l._pos(),a.age,a.pos])):return
		if not attempt:
			for j in 170:frame_inside()
			await press("nearby")
			if not ok(not a.open and Vow239.stage(g.saga)==4,"the shutter fell, try again"):return
	await view159("vow239-shutter")
	await press("nearby")
	await portable67()
	if not failed.is_empty() or not ok(Vow239.stage(g.saga)==5 and l.saga_site()==key,"the copy reached the other side"):return
	a=l.sites[key]
	steer180(a.pos+Vow239.KNOT)
	steer180(a.pos+Vow239.RIGHT)
	steer180(a.pos+Vow239.PULL)
	await press("nearby")
	if not ok(not a.held and Vow239.stage(g.saga)==5,"a sideways pull drops the cord"):return
	steer180(a.pos+Vow239.KNOT)
	if not ok(a.held and not a.open,"take the cord before stepping back"):return
	steer180(a.pos+Vow239.PULL)
	if not ok(a.open and a.part.rotation.x<-.9 and l.nearest()==key,"pull straight back"):return
	await view159("vow239-cord")
	await press("nearby")

func miners239(side:int):
	var keys:=Vow239.SITES
	var room:String=Vow239.ROOMS[side]
	var key:String=keys[1+side]
	var feet:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_oath","saga_close"]:await press(cmd)
	if not ok(Vow239.live(g.saga) and g.saga.promise(239)==side and l._pos().distance_to(feet)<.2 and l.saga_site()==room,"honour the answer to Av in place "+str([l.saga_site(),g.saga.promise(239)])):return
	if not space185(keys.slice(0,1)):return
	await station151(keys[0])
	if not ok(not Vow239.stage(g.saga) and not g.saga.ready(),"no shortcut at the stairs"):return
	await venue(Vow239.ROOMS[1-side])
	if not ok(not l.sites.has(keys[2-side]) and l.saga_site()=="exit" and not g.saga.ready(),"the other promise is unavailable"):return
	await venue("exit")
	await venue(room)
	if not ok(l.kind==room and l.saga_site()==key and not Vow239.stage(g.saga) and not g.saga.ready(),"no reward on entry "+str([l.kind,l.saga_site(),g.saga.ready()])):return
	if not space185([key]):return
	await station151(key)
	if not ok(Vow239.stage(g.saga)==1+3*side and l.saga_site()==key and not g.saga.ready(),"start at the forge or back door"):return
	await menu_action("guide_saga")
	for cmd in ["saga_fight","saga_close"]:await press(cmd)
	if not ok(not l.sites.has(key) and not g.saga.oath and not g.saga.ready(),"unfinished promise goes off the map"):return
	await portable67()
	if not failed.is_empty():return
	await menu_action("guide_saga")
	for cmd in ["saga_oath","saga_close"]:await press(cmd)
	if not ok(l.kind==room and l.saga_site()==key and Vow239.stage(g.saga)==1+3*side,"resume in place after DR34"):return
	if side:await hatch239(key)
	else:await bells239(key)
	if not failed.is_empty():return
	if not ok(Vow239.stage(g.saga)==3+3*side and l.saga_site()=="exit" and not g.saga.ready(),"take the miners or reply outside"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Vow239.stage(g.saga)==3+3*side and l.kind==room and not g.saga.ready(),"unfinished delivery survives DR34"):return
	await venue("exit")
	if not ok(l.kind=="city" and l.saga_site()==keys[0] and not g.saga.ready(),"back at the square on foot"):return
	await station151(keys[0])
	ok(g.page=="saga" and g.saga.ready() and g.saga.encounter()[0]=="read" and g.saga.witness.history.get(958)==[34,"city",side] and not g.saga.witness.history.has(956),"resolve the promise alone "+str([g.page,g.notice,g.saga.ready()]))

func vow239(side:int):
	var clue:=1-side
	for trace in [bool(side),not bool(side)]:
		if trace:await trace239(clue)
		else:await miners239(side)
		if not failed.is_empty():return
	if not ok(g.saga.oath and not g.saga.tracing and g.saga.ready() and g.saga.encounter()[0]=="read","the trace preserves the chosen promise"):return
	var keys:=Vow239.SITES
	var feet:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(239)
	await press("saga_pick0")
	if not ok(g.saga.passed and not g.saga.receipt and g.saga.encounter()[0]=="deed" and g.town.data.silver<due,"helmet choice is still open"):return
	await press("saga_pick"+str(1-side))
	if not ok(g.saga.receipt and g.saga.paid==240 and g.saga.used_paths.get(239)==side and g.saga.deeds.get(239)==1-side and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"record the voice and pay once"):return
	await press("saga_next")
	if not ok(g.saga.view=="shelf" and not g.saga.active and g.saga.selected==8 and feet.distance_to(l._pos())<.2,"book IX waits on the shelf"):return
	for cmd in ["saga_play","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==240 and g.saga.paid==240 and g.saga.used_paths.get(239)==side and g.saga.deeds.get(239)==1-side and Vow239.result(g.saga)==side and not g.saga.witness.history.has(956),"only the chosen route survives DR34"):return
	if not ok(g.saga.traces.get(239)==1-clue and Last239.result(g.saga,957)==clue and not g.saga.witness.progress.has(958),"separate record of the gate and support"):return
	if not ok(g.saga.echo(240).contains(Vow239.AFTER[side]) and g.saga.echo(240).contains(Last239.SIGNS[clue]),"entry in book IX "+g.saga.echo(240)):return
	if l.kind=="dungeon":await venue("exit")
	var balance:int=g.town.data.silver
	await venue(Vow239.ROOMS[side])
	await station151(keys[1+side])
	if not ok(g.notice==Vow239.AFTER[side] and not g.saga.ready() and g.town.data.silver==balance,"no second passage or reward"):return
	await view159("vow239-return"+str(side))
	await venue("exit")
	await station151(keys[0])
	if not ok(l.region==34 and l.kind=="city" and g.saga.current()==240 and g.saga.paid==240 and not g.saga.ready() and g.town.data.silver==balance and g.notice==Vow239.AFTER[side] and l.sites[keys[0]].miner.visible==not bool(side),"the stair guard remembers "+g.notice):return
	steer180(l.sites[keys[0]].pos+Vector2(-1.1,1.42))
	await view159("vow239-after"+str(side))
	print("VOW239 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
