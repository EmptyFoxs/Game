extends "map256.gd"

const Shard257=preload("res://saga/shard257.gd")

func resume257(k:int,n:int,p:Vector2):
	var key:String=Shard257.SITES[int(k==1029)]
	var feet:Vector2=l._pos()
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==257 and l.region==19 and Shard257.room(l)==k and l.saga_site()==key and l.sites.has(key) and Shard257.stage(g.saga,k)==n and not g.saga.ready(),"keep the work after transfer "+str([k,n,l.kind,l.saga_site()])):return
	ok(p.distance_to(l.sites[key].pos)<.01 and l._pos().distance_to(feet)<.2 and not g.saga.witness.history.has(k),"same station without credit")

func listen257(side:int):
	var key:String=Shard257.SITES[0]
	if not ok(l.visitor=="Лаит" and l.saga_site()=="companion" and not g.saga.accounts.live(g.saga),"Lait holds the shard "+str([l.visitor,l.saga_site(),g.saga.speaker()])):return
	if not space185([key]):return
	await station151(key)
	if not ok(not Shard257.stage(g.saga) and not g.saga.ready(),"cannot use the empty frame"):return
	await station151("companion")
	if not ok(Shard257.stage(g.saga)==1 and not g.saga.ready() and l.saga_site()==key and not g.saga.accounts.told.has(257),"Lait hands over the shard "+str([g.notice,g.page,l.saga_site()])):return
	await station151(key)
	if not failed.is_empty():return
	var p:Vector2=l.sites[key].pos
	steer180(p)
	await press("nearby")
	if not ok(Shard257.stage(g.saga)==1,"choose a way to read the glass"):return
	steer180(p+Vector2.RIGHT*(.56 if side else -.56))
	await press("nearby")
	await resume257(1028,2+side,p)
	if not failed.is_empty():return
	var a:Dictionary=l.sites[key]
	if side:
		steer180(p+Vector2.LEFT*.56)
		steer180(p+Vector2.RIGHT*.56)
		await press("nearby")
		if not ok(not a.ready and a.step==2 and Shard257.stage(g.saga)==3,"two shutters do not reveal the room"):return
		steer180(p+Vector2.LEFT*.56)
		steer180(p+Vector2.RIGHT*.56)
	else:
		steer180(p)
		for j in 31:frame_inside()
		await press("nearby")
		if not ok(a.marks[0].visible and not a.marks[2].visible and not a.ready,"a single note does not make a name"):return
		steer180(p+Vector2.LEFT*.56)
		if not ok(not a.marks[0].visible,"lose the voice when walking away"):return
		steer180(p)
		for j in 90:frame_inside()
	if not ok(a.ready,"all the strings or all the shutters "+str([p,l._pos(),a.title])):return
	await view159("shard257-glass"+str(side))
	await press("nearby")
	await resume257(1028,4+side,p)
	if not failed.is_empty():return
	a=l.sites[key]
	if side:
		steer180(p+Vector2.UP*.56)
		for j in 90:frame_inside()
		await press("nearby")
		if not ok(a.step==1 and not a.ready and Shard257.stage(g.saga)==5,"shutters are still open"):return
		steer180(p)
	else:
		steer180(p+Vector2.DOWN*.56)
		for j in 140:
			if a.tool.visible:break
			frame_inside()
		await press("nearby")
		if not ok(Shard257.stage(g.saga)==4 and not a.ready,"wait for the silence"):return
		for j in 140:
			if a.ready:break
			frame_inside()
	if not ok(a.ready,"call Branka or lock the fifth layer"):return
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(1028)==[19,"city",side],"ask about the missing or hidden "+str([g.page,g.notice])):return
	if g.saga.decision<0:await press("saga_close")

func shadow257(clue:int):
	var key:String=Shard257.SITES[1]
	var feet:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l.saga_site()=="temple" and l._pos().distance_to(feet)<.2 and not w.travel_target,"choose the temple in place"):return
	await venue("temple")
	if not failed.is_empty() or not space185([key]):return
	if not ok(l.saga_site()==key and not g.saga.trace_count and not g.saga.ready(),"temple entry does not solve the fifth shadow"):return
	await station151(key)
	var p:Vector2=l.sites[key].pos
	if not ok(Shard257.stage(g.saga,1029)==1,"inspect four candles"):return
	steer180(p+Vector2.RIGHT*(.56 if clue else -.56))
	await press("nearby")
	await resume257(1029,2+clue,p)
	if not failed.is_empty():return
	var a:Dictionary=l.sites[key]
	if clue:
		for i in [3,0,2,1]:
			steer180(p+Shard257.CORNERS[i])
			for j in 31:frame_inside()
			if not ok(a.marks[i].visible,"record corner "+str(i)):return
			if i==2:
				await press("nearby")
				if not ok(a.step==13 and not a.ready,"do not skip the last impression"):return
	else:
		steer180(p+Vector2.UP*.56)
		await press("nearby")
		if not ok(not a.ready and Shard257.stage(g.saga,1029)==2,"the threshold is at the bottom"):return
		steer180(p+Vector2.DOWN*.56)
		for j in 245:
			if a.ready:break
			frame_inside()
	if not ok(a.ready,"only the fifth shadow moves by itself"):return
	await view159("shard257-candles"+str(clue))
	await press("nearby")
	await resume257(1029,4+clue,p)
	if not failed.is_empty():return
	a=l.sites[key]
	if clue:
		steer180(p)
		for j in 242:
			if a.ready:break
			frame_inside()
		if not ok(a.tool.position.x<.0 and a.tool.position.z<.0,"identify the upper left mark"):return
	else:
		steer180(p+Vector2.RIGHT*.56)
		await press("nearby")
		if not ok(not a.ready and Shard257.stage(g.saga,1029)==4,"the shadow follows at its own pace"):return
		for j in 148:
			if a.ready:break
			frame_inside()
	if not ok(a.ready,"release or seal the moving shadow "+str([p,l._pos(),a.title,a.tool.position])):return
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(1029)==[19,"temple",clue],"report the fifth shadow"):return
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing,"independent testimony"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func pair257(side:int,clue:int):
	if not ok(l.kind=="city" and l.region==19 and Shard257.live(g.saga),"start in the Dead Lands"):return
	for trace in [bool(side),not bool(side)]:
		if trace:await shadow257(clue)
		else:await listen257(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","do not ask for the same choice again"):return
	var due:int=g.town.data.silver+g.saga.silver(257)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==258 and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"one payment in place"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==258 and s.answers[257]==side and s.traces.get(257)==1-clue and not w.travel_target and not s.ready(),"Branka waits at home"):return
	if not ok(s.echo(258).contains(Shard257.AFTER[side]) and s.echo(258).contains(Shard257.SIGNS[clue]),"both results reach Branka"):return
	if l.kind=="city":await venue("temple")
	for i in [1,0]:
		var key:String=Shard257.SITES[i]
		if not ok(l.sites.has(key) and not l.sites[key].has("tool"),"permanent result "+key):return
		await station151(key)
		if not ok(g.notice==(Shard257.SIGNS[clue] if i else Shard257.AFTER[side]) and g.town.data.silver==due and not s.ready(),"remember the fifth layer "+str([g.notice,key])):return
		await view159("shard257-return"+str(i)+"-"+str(side))
		if i:await venue("exit")
	if not ok(l.kind=="city" and l.region==19 and not w.travel_target,"walk back into town"):return
	print("SHARD257 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
