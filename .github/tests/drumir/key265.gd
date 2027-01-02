extends "gear264.gd"

const Key265=preload("res://saga/key265.gd")

func resume265(i:int,p:Vector2,n:int):
	var key:String=Key265.SITES[i]
	var feet:Vector2=l._pos()
	var route:String=l.saga_site()
	await portable67()
	if not failed.is_empty():return
	if not ok(l.region==0 and l.sites.has(key) and l.saga_site()==route and l._pos().distance_to(feet)<.21 and not w.travel_target,"resume in place "+str([l.kind,l.saga_site(),route,n])):return
	ok(l.sites[key].pos.distance_to(p)<.01 and Key265.stage(g.saga,1060+i)==n and not g.saga.ready() and not g.saga.witness.history.has(1060+i),"restore work without credit "+str([key,n,p,l.sites[key].pos]))

func approach265(i:int,side:int):
	var key:String=Key265.SITES[i]
	var feet:Vector2=l._pos()
	if i:
		if g.page!="saga":await menu_action("guide_saga")
		for cmd in ["saga_trace","saga_close"]:await press(cmd)
		if not ok(g.saga.tracing and feet.distance_to(l._pos())<.2 and not w.travel_target and l.saga_site()=="inn","walk to the back door"):return
		await venue("inn")
	else:
		if not ok(l.saga_site()=="companion" and l.visitor=="Элкил" and not l.sites.has(key) and not g.saga.accounts.live(g.saga),"ask Elkil in person "+str([l.visitor,l.saga_site(),g.saga.speaker()])):return
		await station151("companion")
	if not failed.is_empty() or not space185([key]):return
	if not ok(l.saga_site()==key and Key265.stage(g.saga,1060+i)==1-i and not g.saga.ready(),"arrival does not solve either task"):return
	await station151(key)
	if not failed.is_empty():return
	var p:Vector2=l.sites[key].pos
	steer180(p)
	await press("nearby")
	if not ok(Key265.stage(g.saga,1060+i)==1,"the middle leaves the choice open"):return
	steer180(p+Vector2.RIGHT*(.57 if side else -.57))
	await press("nearby")
	await resume265(i,p,2+side)

func gate265(side:int):
	await approach265(0,side)
	if not failed.is_empty():return
	var key:String=Key265.SITES[0]
	var a:Dictionary=l.sites[key]
	var p:Vector2=a.pos
	if side:
		steer180(p+Vector2.LEFT*.58)
		for j in 72:frame_inside()
		await press("nearby")
		if not ok(not a.ready and Key265.stage(g.saga)==3,"one person cannot lift the beam"):return
		steer180(p+Vector2.RIGHT*.58)
		for j in 72:frame_inside()
		if not ok(a.person.position.x<-.51 and a.tool.position.y>1.58,"the guest lifts the other end"):return
	else:
		steer180(p)
		for j in 88:frame_inside()
		await press("nearby")
		if not ok(a.step and not a.ready and Key265.stage(g.saga)==2,"give the guest room"):return
		steer180(p+Vector2.DOWN*1.04)
		for j in 92:frame_inside()
	if not ok(a.ready,"guest reaches the key or lifts the gate "+str([a.title,l._pos(),p])):return
	await view159("key265-gate-"+str(side))
	await press("nearby")
	var goal:="landmark" if side else "companion"
	if not ok(l.saga_site()==goal and Key265.stage(g.saga)==4+side and not g.saga.ready(),"a second walk is required"):return
	await resume265(0,p,4+side)
	if not failed.is_empty():return
	a=l.sites[key]
	var start:Vector2=g.xz(a.person.global_position)
	await station151(goal)
	if not failed.is_empty():return
	if not g.saga.ready():
		for j in 840:
			if g.xz(a.person.global_position).distance_to(l.sites[goal].pos)<2.18:break
			frame_inside()
		var end:Vector2=g.xz(a.person.global_position)
		if not ok(start.distance_to(end)>.7 and end.distance_to(l.sites[goal].pos)<2.25,"messenger crosses the square "+str([start,end,l._pos(),l.sites[goal].pos])):return
		await station151(goal)
	if not ok(g.page=="saga" and g.saga.ready() and Key265.result(g.saga,1060)==side,"guest reaches destination "+str([g.page,g.notice,l.saga_site()])):return
	if g.saga.decision<0:await press("saga_close")

func yard265(side:int):
	await approach265(1,side)
	if not failed.is_empty():return
	var key:String=Key265.SITES[1]
	var a:Dictionary=l.sites[key]
	var p:Vector2=a.pos
	var anchor:Vector2=Vector2.RIGHT*Key265.anchor(g.saga)*.58
	if side:
		steer180(p)
		await press("nearby")
		if not ok(not a.ready and Key265.stage(g.saga,1061)==3,"the hat needs cover"):return
		steer180(p+Vector2.DOWN*.6)
		for j in 130:
			if a.ready and absf(a.tool.position.x)<.12:break
			frame_inside()
	else:
		steer180(p-anchor)
		await press("nearby")
		if not ok(not a.ready and Key265.stage(g.saga,1061)==2,"wrong end of the tripwire"):return
		steer180(p+anchor)
	if not ok(a.ready,"clamp or raise decoy "+str([l._pos(),p,anchor,a.title])):return
	await press("nearby")
	await resume265(1,p,4+side)
	if not failed.is_empty():return
	a=l.sites[key]
	if side:
		steer180(p)
		for j in 85:frame_inside()
		await press("nearby")
		if not ok(not a.step and not a.ready and not g.saga.ready(),"the archer waits until you hide"):return
		steer180(p+Vector2.LEFT*.58)
		for j in 83:frame_inside()
		if not ok(a.step and not a.ready,"the arrow lands in the hat"):return
		steer180(p)
	else:
		steer180(p)
		steer180(p+anchor)
		await press("nearby")
		if not ok(not a.ready and not a.step and not g.saga.ready(),"pulling the taut end re-arms the trap"):return
		steer180(p)
		steer180(p-anchor)
	if not ok(a.ready,"inspect arrow or release the string "+str([a.title,a.step,p,l._pos()])):return
	await view159("key265-yard-"+str(side))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and Key265.result(g.saga,1061)==side,"secure the yard "+str([g.page,g.notice])):return
	await press("saga_care" if side else "saga_watch")
	if not ok(g.saga.decision==1-side and not g.saga.tracing,"report independent of the means"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func pair265(side:int,clue:int):
	if not ok(l.kind=="city" and l.region==0 and Key265.live(g.saga),"begin at the square in Bright City"):return
	var wallet:int=g.town.data.silver
	for trace in [bool(side),not bool(side)]:
		if trace:await yard265(clue)
		else:await gate265(side)
		if not failed.is_empty():return
		if not ok(wallet==g.town.data.silver and g.saga.paid==265,"neither half pays early"):return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","only the physical decision counts"):return
	var feet:Vector2=l._pos()
	var due:int=wallet+g.saga.silver(265)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==266 and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"one payment in place"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.active and s.current()==266 and s.answers[265]==side and s.traces.get(265)==1-clue and Key265.result(s,1060)==side and Key265.result(s,1061)==clue,"choices remembered after leaving"):return
	if not ok(s.echo(266).contains(Key265.AFTER[side]) and s.echo(266).contains(Key265.SIGNS[clue]),"both consequences reach Durin"):return
	if l.kind=="city":await venue("inn")
	for i in [1,0]:
		if not failed.is_empty():return
		var key:String=Key265.SITES[i]
		if not ok(l.sites.has(key) and not l.sites[key].has("tool"),"changed gate and disarmed trap"):return
		await station151(key)
		if not ok(g.notice==(Key265.SIGNS[clue] if i else Key265.AFTER[side]) and s.paid==266 and g.town.data.silver==due and not s.ready(),"return to the scene "+g.notice):return
		await view159("key265-return-"+str(i)+"-"+str(side))
		if i:await venue("exit")
	if not ok(l.kind=="city" and l.region==0 and not w.travel_target,"leave on foot for the road"):return
	print("KEY265 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
