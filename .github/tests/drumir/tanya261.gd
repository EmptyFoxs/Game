extends "letter260.gd"

const Tanya261=preload("res://saga/tanya261.gd")

func resume261(i:int,n:int,p:Vector2):
	var k:=1044+i
	var key:String=Tanya261.SITES[i]
	var feet:Vector2=l._pos()
	await portable67()
	if not failed.is_empty():return
	if not ok(Tanya261.square(l) and g.saga.current()==261 and l.saga_site()==key and l.sites.has(key) and Tanya261.stage(g.saga,k)==n and not g.saga.ready(),"resume the same instrument "+str([k,n,l.kind,l.saga_site()])):return
	ok(p.distance_to(l.sites[key].pos)<.01 and l._pos().distance_to(feet)<.2 and not g.saga.witness.history.has(k),"station and feet stable, no credit")

func approach261(i:int,side:int):
	var key:String=Tanya261.SITES[i]
	var origin:="landmark" if i else "companion"
	var feet:Vector2=l._pos()
	if i:
		if g.page!="saga":await menu_action("guide_saga")
		for cmd in ["saga_trace","saga_close"]:await press(cmd)
		if not ok(g.saga.tracing and feet.distance_to(l._pos())<.2 and not w.travel_target,"choose the trace on foot"):return
	elif not ok(l.visitor=="Таня" and not g.saga.accounts.live(g.saga),"Tanya is here "+str([l.visitor,l.saga_site(),g.saga.speaker()])):return
	if not ok(l.saga_site()==origin and not l.sites.has(key),"first visit "+origin+" "+l.saga_site()):return
	await station151(origin)
	if not failed.is_empty():return
	if not ok(Tanya261.stage(g.saga,1044+i)==1 and not g.saga.ready() and l.saga_site()==key and not g.saga.accounts.told.has(261),"touch the glass without solving it "+str([g.notice,g.page,l.saga_site()])):return
	if not space185([key]):return
	await station151(key)
	if not failed.is_empty():return
	var p:Vector2=l.sites[key].pos
	steer180(p)
	await press("nearby")
	if not ok(Tanya261.stage(g.saga,1044+i)==1,"the middle cannot choose a route"):return
	steer180(p+Vector2.RIGHT*(.58 if side else -.58))
	await press("nearby")
	await resume261(i,2+side,p)

func voice261(side:int):
	await approach261(0,side)
	if not failed.is_empty():return
	var key:String=Tanya261.SITES[0]
	var a:Dictionary=l.sites[key]
	var p:Vector2=a.pos
	if side:
		steer180(p+Vector2.RIGHT*.6)
		for j in 70:frame_inside()
		await press("nearby")
		if not ok(not a.ready and a.step==1 and Tanya261.stage(g.saga)==3,"tightening the reel alone does not record speech"):return
		steer180(p)
		for j in 90:frame_inside()
	else:
		steer180(p+Vector2.DOWN*.57)
		await press("nearby")
		if not ok(not a.ready and Tanya261.stage(g.saga)==2,"the brake must start at the top"):return
		for d:Vector2 in [Vector2.UP,Vector2.ZERO,Vector2.DOWN]:steer180(p+d*.57)
		for j in 45:frame_inside()
	if not ok(a.ready,"finish the brake or recording "+str([a.step,a.age,a.title,p,l._pos()])):return
	await view159("tanya261-voice-"+str(side))
	await press("nearby")
	await resume261(0,4+side,p)
	if not failed.is_empty():return
	a=l.sites[key]
	if side:
		steer180(p+Vector2.UP*.58)
		for j in 155:
			if a.tool.visible:break
			frame_inside()
		await press("nearby")
		if not ok(not a.ready and Tanya261.stage(g.saga)==5,"cannot seal a recording mid-word"):return
		for j in 155:
			if a.ready:break
			frame_inside()
	else:
		steer180(p+Vector2.DOWN*1.05)
		for j in 49:frame_inside()
		await press("nearby")
		if not ok(a.marks[0].visible and not a.marks[2].visible and not a.ready,"wait until she finishes"):return
		steer180(p)
		if not ok(not a.marks[0].visible,"approaching the lever interrupts Tanya"):return
		steer180(p+Vector2.DOWN*1.05)
		for j in 135:frame_inside()
	if not ok(a.ready,"listen or seal the recording "+str([a.step,a.age,a.title,p,l._pos()])):return
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(1044)==[0,"city",side],"finish Tanya's promise "+str([g.page,g.notice])):return
	if g.saga.decision<0:await press("saga_close")

func loop261(clue:int):
	await approach261(1,clue)
	if not failed.is_empty():return
	var key:String=Tanya261.SITES[1]
	var a:Dictionary=l.sites[key]
	var p:Vector2=a.pos
	if clue:
		for i in 4:
			steer180(p+Tanya261.SIGN[i]*.58)
			if not ok(a.marks[i].visible,"record gesture "+str(i)):return
			if i==2:
				await press("nearby")
				if not ok(a.step==3 and not a.ready,"cannot miss the last stroke"):return
	else:
		steer180(p+Vector2.RIGHT*.59)
		await press("nearby")
		if not ok(not a.ready and Tanya261.stage(g.saga,1045)==2,"stop on the left"):return
		steer180(p+Vector2.LEFT*.59)
		for j in 225:
			if a.ready:break
			frame_inside()
	if not ok(a.ready,"record a sign or stop the loop"):return
	await view159("tanya261-loop-"+str(clue))
	await press("nearby")
	await resume261(1,4+clue,p)
	if not failed.is_empty():return
	a=l.sites[key]
	if clue:
		steer180(p+Vector2.RIGHT*.59)
		for j in 225:
			if a.ready:break
			frame_inside()
		if not ok(a.tool.position.x<-.36,"the reflected pendulum swings the other way"):return
	else:
		for i in 5:
			steer180(p+Tanya261.BACK[i]*.58)
			if not ok(a.step==i+1,"wind the loop backwards "+str([a.step,i,p,l._pos()])):return
			if i==3:
				await press("nearby")
				if not ok(not a.ready,"complete the circle"):return
	if not ok(a.ready,"interrupt the loop or lift the wax "+str([p,l._pos(),a.title])):return
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(1045)==[0,"city",clue],"report the loop"):return
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing,"the report is independent of the gesture"):return
	if not g.saga.ready():await press("saga_close")

func pair261(side:int,clue:int):
	if not ok(Tanya261.square(l) and Tanya261.live(g.saga),"start in the Bright City"):return
	for trace in [bool(side),not bool(side)]:
		if trace:await loop261(clue)
		else:await voice261(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no second vote"):return
	var due:int=g.town.data.silver+g.saga.silver(261)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==262 and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"one payment in place"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==262 and s.answers[261]==side and s.traces.get(261)==1-clue and not w.travel_target and not s.ready(),"Tanya leaves the window to Lait"):return
	if not ok(s.echo(262).contains(Tanya261.AFTER[side]) and s.echo(262).contains(Tanya261.SIGNS[clue]),"both choices remembered"):return
	await venue("house")
	await venue("exit")
	if not failed.is_empty() or not space185(Tanya261.SITES):return
	for i in [1,0]:
		var key:String=Tanya261.SITES[i]
		if not ok(l.sites.has(key) and not l.sites[key].has("tool"),"permanent result "+key):return
		await station151(key)
		if not ok(g.notice==(Tanya261.SIGNS[clue] if i else Tanya261.AFTER[side]) and g.town.data.silver==due and not s.ready(),"remember Tanya "+str([g.notice,key])):return
		await view159("tanya261-return"+str(i)+"-"+str(side))
	if not ok(Tanya261.square(l) and not w.travel_target,"return to the square"):return
	print("TANYA261 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
