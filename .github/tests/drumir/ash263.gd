extends "palm262.gd"

const Ash263=preload("res://saga/ash263.gd")

func resume263(i:int,p:Vector2,n:int):
	var feet:Vector2=l._pos()
	await portable67()
	if not failed.is_empty():return
	var key:String=Ash263.SITES[i]
	if not ok(l.region==0 and l.kind==Ash263.ROOMS[i] and l.sites.has(key) and l.saga_site()==key and l._pos().distance_to(feet)<.2,"same hearth after transfer"):return
	ok(l.sites[key].pos.distance_to(p)<.01 and Ash263.stage(g.saga,1052+i)==n and not g.saga.ready() and not g.saga.witness.history.has(1052+i),"only the worked layer survives")

func plate263(i:int,side:int,p:Vector2):
	var key:String=Ash263.SITES[i]
	var a:Dictionary=l.sites[key]
	steer180(p)
	await press("nearby")
	if not ok(not a.ready and Ash263.stage(g.saga,1052+i)==2+side,"still needs a tool"):return
	if i:
		if side:
			steer180(p+Vector2.LEFT*.56)
			await press("nearby")
			await press("nearby")
			steer180(p)
			for j in 84:frame_inside()
			await press("nearby")
			if not ok(a.step==1 and not a.ready,"one shard cannot hold milk"):return
			steer180(p+Vector2.RIGHT*.56)
			await press("nearby")
			steer180(p)
			for j in 84:frame_inside()
		else:
			for j in 5:
				steer180(p+Vector2.LEFT*(.56 if j%2==0 else -.56))
				if j==2:
					await press("nearby")
					if not ok(not a.ready and a.step==3,"ash still hides the ring"):return
	elif side:
		steer180(p+Vector2.DOWN*.56)
		await press("nearby")
		if not ok(not a.ready,"cold wax stays on the plate"):return
		steer180(p+Vector2.UP*.56)
		for j in 104:frame_inside()
		steer180(p+Vector2.DOWN*.56)
	else:
		steer180(p+Vector2.UP*.56)
		steer180(p+Vector2.DOWN*.56)
		await press("nearby")
		if not ok(not a.ready and a.step==2,"second strip left"):return
		steer180(p+Vector2.UP*.56)
	if not ok(a.ready,"first layer "+str([i,side,p,l._pos(),a.title,a.age,a.step])):return
	await view159("ash263-layer-"+str(i)+"-"+str(side))
	await press("nearby")
	await resume263(i,p,4+side)
	if not failed.is_empty():return
	a=l.sites[key]
	if i:
		if side:
			steer180(p+Vector2.LEFT*.56)
			await press("nearby")
			if not ok(not a.ready and not a.step,"start the seam at the rim"):return
			for dir:Vector2 in [Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP]:
				steer180(p+dir*.56)
		else:
			steer180(p+Vector2.DOWN*.56)
			for j in 220:
				if absf(a.tool.position.x)>.39:break
				frame_inside()
			await press("nearby")
			if not ok(not a.ready and not g.saga.ready(),"the ring is not centered"):return
			for j in 220:
				if absf(a.tool.position.x)<.08:break
				frame_inside()
	else:
		var mark:=Vector2.RIGHT if Palm262.result(g.saga,1049)==1 else Vector2.LEFT
		steer180(p-mark*.56)
		if side:
			for j in 90:frame_inside()
		else:steer180(p)
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"honor the trace on Tanya's glass"):return
		steer180(p+mark*.56)
		if side:
			for j in 90:frame_inside()
		else:steer180(p)
	if not ok(a.ready,"the proof emerges "+str([i,side,p,l._pos(),a.title,a.age,a.step])):return
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and Ash263.result(g.saga,1052+i)==side,"exact evidence recorded"):return
	if i:await press("saga_care" if side else "saga_watch")
	if not g.saga.ready() or g.saga.decision<0:
		await press("saga_close")
		await venue("exit")

func choose263(i:int,side:int):
	var key:String=Ash263.SITES[i]
	var feet:Vector2=l._pos()
	if i:
		await menu_action("guide_saga")
		for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(l.kind=="city" and feet.distance_to(l._pos())<.2 and l.saga_site()==Ash263.ROOMS[i] and not w.travel_target,"choose the next venue on foot "+str([l.kind,l.saga_site()])):return
	await venue(Ash263.ROOMS[i])
	if not failed.is_empty() or not space185([key]):return
	if not ok(l.saga_site()==key and not g.saga.ready() and not Ash263.stage(g.saga,1052+i),"entering the building gives no credit"):return
	await station151(key)
	if not failed.is_empty():return
	var p:Vector2=l.sites[key].pos
	steer180(p)
	await press("nearby")
	if not ok(Ash263.stage(g.saga,1052+i)==1,"the center does not choose a tool"):return
	steer180(p+Vector2.RIGHT*(.56 if side else -.56))
	await press("nearby")
	await resume263(i,p,2+side)
	if not failed.is_empty():return
	await plate263(i,side,p)

func pair263(side:int,clue:int):
	if not ok(l.kind=="city" and l.region==0 and Ash263.live(g.saga),"walk to the temple or tavern"):return
	var wallet:int=g.town.data.silver
	var glass:int=Palm262.result(g.saga,1049)
	for i in [side,1-side]:
		await choose263(i,clue if i else side)
		if not failed.is_empty():return
		if not ok(wallet==g.town.data.silver and g.saga.paid==263,"neither half pays early"):return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no second confession"):return
	var feet:Vector2=l._pos()
	var due:int=wallet+g.saga.silver(263)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==264 and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"one payment on the spot"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.active and s.current()==264 and Palm262.result(s,1049)==glass and s.answers[263]==-1 and s.traces.get(263)==1-clue and Ash263.result(s,1052)==side and Ash263.result(s,1053)==clue,"retain both results and signature"):return
	if not ok(s.echo(264).contains(Ash263.AFTER[side]) and s.echo(264).contains(Ash263.SIGNS[clue]),"both hearths remembered"):return
	await venue("exit")
	for i in [1,0]:
		await venue(Ash263.ROOMS[i])
		if not failed.is_empty():return
		var key:String=Ash263.SITES[i]
		if not ok(l.sites.has(key) and not l.sites[key].has("tool"),"permanent change in "+l.kind):return
		await station151(key)
		if not ok(g.notice==(Ash263.SIGNS[clue] if i else Ash263.AFTER[side]) and s.paid==264 and g.town.data.silver==due and not s.ready(),"no repeat payment "+g.notice):return
		await view159("ash263-return-"+str(i)+"-"+str(side))
		await venue("exit")
	if not ok(l.kind=="city" and l.region==0 and not w.travel_target,"walk to the music box"):return
	print("ASH263 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
