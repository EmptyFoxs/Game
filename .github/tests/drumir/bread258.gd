extends "shard257.gd"

const Bread258=preload("res://saga/bread258.gd")

func restore258(i:int,p:Vector2,n:int):
	var key:String=Bread258.SITES[i]
	var feet:Vector2=l._pos()
	await portable67()
	if not failed.is_empty():return
	if not ok(l.region==19 and l.kind==Bread258.ROOMS[i] and l.sites.has(key) and l.saga_site()==key and l._pos().distance_to(feet)<.2,"stay in the same room"):return
	ok(Bread258.stage(g.saga,1032+i)==n and l.sites[key].pos.distance_to(p)<.01 and not g.saga.ready() and not l.sites[key].ready,"restore the choice, not an unfinished gesture")

func bowl258(side:int,p:Vector2):
	var key:String=Bread258.SITES[0]
	var a:Dictionary=l.sites[key]
	var right:=p+Vector2.RIGHT*.56
	var left:=p+Vector2.LEFT*.56
	if side:
		steer180(right)
		await press("nearby")
		if not ok(not a.step and Bread258.stage(g.saga)==3,"grind from the left first"):return
		for v in Bread258.GRIND:steer180(p+v*.56)
	else:
		steer180(right)
		for j in 106:frame_inside()
		steer180(p)
		await press("nearby")
		if not ok(a.age>.66 and Bread258.stage(g.saga)==2,"boiling water must cool first"):return
		steer180(left)
		for j in 75:
			if a.age<=.56:break
			frame_inside()
		steer180(p)
	if not ok(a.ready,"set down the pestle or remove the warm bowl "+str([a.age,a.title,a.step])):return
	await view159("bread258-bowl-"+str(side))
	await press("nearby")
	await restore258(0,p,4+side)
	if not failed.is_empty():return
	a=l.sites[key]
	steer180(p)
	await press("nearby")
	if not ok(not a.ready and not g.saga.ready(),"the crust is not ready yet"):return
	if side:
		for v in Bread258.SCOOP:steer180(p+v)
	else:
		steer180(p+Vector2.UP*.56)
		for j in 75:frame_inside()
		await press("nearby")
		if not ok(not g.saga.ready(),"lift the bread out of the water"):return
		steer180(p)
	if not ok(a.ready,"offer the spoon or soft crust "+str([a.title,a.step,l._pos(),p])):return
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and Bread258.result(g.saga,1032)==side,"the taste returns to Branka"):return
	if g.saga.decision<0:await press("saga_close")

func market258(side:int,p:Vector2):
	var key:String=Bread258.SITES[1]
	var a:Dictionary=l.sites[key]
	if side:
		steer180(p+Vector2.DOWN*.56)
		for j in 170:
			if absf(a.age-1.2)<.05:break
			frame_inside()
		await press("nearby")
		if not ok(not a.ready and Bread258.stage(g.saga,1033)==3,"alignment from the opposite rim cannot match"):return
		steer180(p+Vector2.UP*.56)
		for j in 170:
			if a.ready and a.age>=1.1:break
			frame_inside()
	else:
		steer180(p+Vector2.RIGHT*.56)
		for j in 3:await press("nearby")
		steer180(p)
		await press("nearby")
		if not ok(not a.ready and a.step==3 and Bread258.stage(g.saga,1033)==2,"remove an extra slice before taking the bread"):return
		steer180(p+Vector2.LEFT*.56)
		await press("nearby")
		steer180(p)
	if not ok(a.ready,"match coin or weight "+str([a.step,a.age,a.title])):return
	await view159("bread258-market-"+str(side))
	await press("nearby")
	await restore258(1,p,4+side)
	if not failed.is_empty():return
	a=l.sites[key]
	if side:
		steer180(p)
		for j in 65:frame_inside()
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"bring wax before pressing it"):return
		steer180(p+Vector2.DOWN*.56)
		steer180(p)
		for j in 70:frame_inside()
	else:
		steer180(p+Vector2.RIGHT*.56)
		steer180(p+Vector2.UP*.56)
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"both folds needed"):return
		steer180(p+Vector2.LEFT*.56)
		steer180(p+Vector2.UP*.56)
	if not ok(a.ready,"seal the bread or lift the imprint"):return
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and Bread258.result(g.saga,1033)==side,"proof from the baker"):return
	await press("saga_care" if side else "saga_watch")
	if not ok(g.saga.decision==1-side and not g.saga.tracing,"distinguish a gift from a report"):return
	if not g.saga.ready():await press("saga_close")

func choose258(trace:bool,side:int):
	var i:=int(trace)
	var room:String=Bread258.ROOMS[i]
	var key:String=Bread258.SITES[i]
	if trace:
		var feet:Vector2=l._pos()
		if g.page!="saga":await menu_action("guide_saga")
		for cmd in ["saga_trace","saga_close"]:await press(cmd)
		if not ok(g.saga.tracing and feet.distance_to(l._pos())<.2 and not w.travel_target,"choose the market in place"):return
	if l.kind!="city":
		if not ok(l.saga_site()=="exit","walk back into the district"):return
		await venue("exit")
	if not ok(l.kind=="city" and l.saga_site()==room,"see the correct address from the square "+l.saga_site()):return
	await venue(room)
	if not failed.is_empty() or not space185([key]):return
	if not ok(not g.saga.ready() and l.saga_site()==key and not Bread258.stage(g.saga,1032+i),"a visit alone cannot feed Branka"):return
	await station151(key)
	if not failed.is_empty():return
	var p:Vector2=l.sites[key].pos
	steer180(p)
	await press("nearby")
	if not ok(Bread258.stage(g.saga,1032+i)==1,"no default recipe"):return
	steer180(p+Vector2.RIGHT*(.56 if side else -.56))
	await press("nearby")
	await restore258(i,p,2+side)
	if not failed.is_empty():return
	if trace:await market258(side,p)
	else:await bowl258(side,p)

func pair258(side:int,clue:int):
	if not ok(l.kind=="city" and l.region==19 and Bread258.live(g.saga),"begin at the square in the Dead Lands"):return
	var wallet:int=g.town.data.silver
	for trace in [bool(side),not bool(side)]:
		await choose258(trace,clue if trace else side)
		if not failed.is_empty():return
		if not ok(wallet==g.town.data.silver and g.saga.paid==258,"a quest coin is not currency"):return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","only the report remains"):return
	var feet:Vector2=l._pos()
	var due:int=wallet+g.saga.silver(258)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==259 and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"one in-place payment"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.active and s.current()==259 and s.answers[258]==-1 and s.traces.get(258)==1-clue and Bread258.result(s,1032)==side and Bread258.result(s,1033)==clue,"both decisions survive"):return
	if not ok(s.echo(259).contains(Bread258.AFTER[side]) and s.echo(259).contains(Bread258.SIGNS[clue]),"the coin points to the next gate"):return
	await venue("exit")
	for i in 2:
		await venue(Bread258.ROOMS[i])
		if not failed.is_empty():return
		var key:String=Bread258.SITES[i]
		if not ok(l.sites.has(key) and not l.sites[key].has("tool"),"preserve the result without restarting the task"):return
		await station151(key)
		if not ok(g.notice==(Bread258.SIGNS[clue] if i else Bread258.AFTER[side]) and s.paid==259 and g.town.data.silver==due and not s.ready(),"no repeat payment on return "+g.notice):return
		await view159("bread258-return-"+str(i)+"-"+str(side))
		await venue("exit")
	if not ok(l.kind=="city" and l.region==19 and not w.travel_target,"the next district requires travel"):return
	print("BREAD258 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
