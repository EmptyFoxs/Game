extends "road251.gd"

const Collection251=preload("res://saga/collection251.gd")

func till251(side:int):
	var key:String=Collection251.SITES[0]
	if not ok(l.kind=="city" and l.saga_site()=="market" and not g.saga.tracing,"follow the merchants"):return
	await venue("market")
	if not failed.is_empty() or not space185([key]):return
	if not ok(l.saga_site()==key and not g.saga.main_count and not Collection251.stage(g.saga),"no donation at the door"):return
	await station151(key)
	if not failed.is_empty():return
	var p:Vector2=l.sites[key].pos
	steer180(p)
	await press("nearby")
	if not ok(Collection251.stage(g.saga)==1 and not g.saga.ready(),"inspect the cup before choosing"):return
	steer180(p+Collection251.PANS[2*side])
	await press("nearby")
	if side:
		if not ok(Collection251.stage(g.saga)==10,"choose timber"):return
		await press("nearby")
		if not ok(Collection251.stage(g.saga)==10,"ratchet cannot latch from the side"):return
		steer180(p+Collection251.PANS[1])
		for j in 98:frame_inside()
		if not ok(l.sites[key].ready,"hoist the beam"):return
		await press("nearby")
		await portable67()
		if not failed.is_empty():return
		if not ok(Collection251.stage(g.saga)==11 and l.sites[key].pos.distance_to(p)<.01,"beam remains raised after transfer"):return
		steer180(p+Collection251.PANS[2])
		await press("nearby")
		if not ok(not g.saga.ready(),"bring the brace first"):return
		steer180(p+Collection251.PANS[0])
		steer180(p+Collection251.PANS[2])
		if not ok(l.sites[key].ready,"slide the brace under the beam"):return
	else:
		if not ok(Collection251.stage(g.saga)==2,"choose merchant contributions"):return
		for i in [2,0,1]:
			steer180(p+Collection251.PANS[i])
			await press("nearby")
			var n:=Collection251.stage(g.saga)
			if not ok(n==[7,9,6][i] and not g.saga.ready(),"three separate merchant marks "+str([n,i])):return
			await press("nearby")
			if not ok(n==Collection251.stage(g.saga) and not g.saga.ready(),"cannot collect the same donation twice or seal at a pan"):return
			if i==2:
				await portable67()
				if not failed.is_empty():return
				if not ok(Collection251.stage(g.saga)==6 and Collection251.hint(g.saga).contains("20") and l.sites[key].pos.distance_to(p)<.01,"retain the right pan across transfer"):return
		steer180(p)
	await view159("collection251-till"+str(side))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and Collection251.result(g.saga,1004)==side,"one paid or salvaged support"):return
	if g.saga.decision<0:await press("saga_close")

func roll251(clue:int):
	var key:String=Collection251.SITES[1]
	var feet:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and feet.distance_to(l._pos())<.2 and not w.travel_target,"choose the house without teleporting"):return
	if l.kind=="market":
		if not ok(l.saga_site()=="exit","walk out of the market"):return
		await venue("exit")
	if not ok(l.kind=="city" and l.saga_site()=="house","find the register in the house"):return
	await venue("house")
	if not failed.is_empty() or not space185([key]):return
	if not ok(l.saga_site()==key and not g.saga.trace_count,"door is not the witness"):return
	await station151(key)
	if not failed.is_empty():return
	var p:Vector2=l.sites[key].pos
	steer180(p+Collection251.PANS[clue*2])
	await press("nearby")
	await portable67()
	if not failed.is_empty():return
	var a:Dictionary=l.sites[key]
	if not ok(Collection251.stage(g.saga,1005)==2+clue and a.pos.distance_to(p)<.01 and not g.saga.ready(),"retain the chosen evidence"):return
	await press("nearby")
	if not ok(not g.saga.ready(),"no blank rubbing or molten proof"):return
	if clue:
		steer180(p+Collection251.PANS[0])
		for j in 74:frame_inside()
		steer180(p+Collection251.PANS[2])
		for j in 150:
			if a.ready:break
			frame_inside()
	else:
		for v in Collection251.RUB:steer180(p+v)
		steer180(p)
	if not ok(a.ready,"reveal the register or mint mark "+str([a.title,l._pos(),p])):return
	await view159("collection251-roll"+str(clue))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and Collection251.result(g.saga,1005)==clue,"retain the record"):return
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing,"support independent of the evidence"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func pair251(side:int,clue:int):
	if not ok(l.kind=="city" and l.region==34 and Collection251.live(g.saga),"begin on the Citadel square"):return
	var wallet:int=g.town.data.silver
	for trace in [bool(side),not bool(side)]:
		if trace:await roll251(clue)
		else:await till251(side)
		if not failed.is_empty():return
		if not ok(g.town.data.silver==wallet,"only the merchants contribute"):return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","retire the arithmetic panel"):return
	var due:int=wallet+g.saga.silver(251)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==252 and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"report without returning to the square"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.active and s.current()==252 and s.answers[251]==-1 and s.traces.get(251)==1-clue and Collection251.result(s,1004)==side and Collection251.result(s,1005)==clue,"keep both outcomes"):return
	if not ok(s.echo(252).contains(Collection251.AFTER[side]) and s.echo(252).contains(Collection251.SIGNS[clue]),"carry proof to the storeroom"):return
	await venue("exit")
	for i in 2:
		await venue("house" if i else "market")
		if not failed.is_empty():return
		var key:String=Collection251.SITES[i]
		if not ok(l.sites.has(key) and not l.sites[key].has("tool"),"keep permanent evidence"):return
		await station151(key)
		if not ok(g.notice==(Collection251.SIGNS[clue] if i else Collection251.AFTER[side]) and s.paid==252 and g.town.data.silver==due and not s.ready(),"no second payment "+str([key,g.notice])):return
		await view159("collection251-return"+str(i)+"-"+str(side))
		await venue("exit")
	if not ok(l.region==34 and l.kind=="city" and not w.travel_target,"return to the square on foot"):return
	print("COLLECTION251 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
