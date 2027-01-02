extends "braces255.gd"

const Map256=preload("res://saga/map256.gd")

func resume256(index:int,n:int,p:Vector2):
	var feet:Vector2=l._pos()
	await portable67()
	if not failed.is_empty():return
	var key:String=Map256.SITES[index]
	if not ok(l.sites.has(key) and l.saga_site()==key and not g.saga.ready() and Map256.stage(g.saga,1024+index)==n,"resume at "+key):return
	if not ok(l._pos().distance_to(feet)<.2 and l.sites[key].pos.distance_to(p)<.01,"station and feet stay put"):return

func work256(index:int,method:int):
	var key:String=Map256.SITES[index]
	if not space185([key]):return
	if not ok(l.saga_site()==key and not g.saga.ready() and Map256.stage(g.saga,1024+index)==1,"only the first inspection"):return
	await station151(key)
	if not failed.is_empty():return
	var p:Vector2=l.sites[key].pos
	steer180(p)
	await press("nearby")
	if not ok(Map256.stage(g.saga,1024+index)==1 and not g.saga.ready(),"no default edge"):return
	steer180(p+Vector2.RIGHT*(.56 if method else -.56))
	await press("nearby")
	await resume256(index,2+method,p)
	if not failed.is_empty():return
	var a:Dictionary=l.sites[key]
	steer180(p)
	await press("nearby")
	if not ok(Map256.stage(g.saga,1024+index)==2+method and not a.ready,"a tap alone cannot expose the route"):return
	if method!=index:
		steer180(p+Vector2.DOWN*.56)
		for j in 36:frame_inside()
		if not ok(a.age>.4 and not a.ready,"give the water time"):return
		steer180(p+Vector2.UP*.56)
		for j in 93:frame_inside()
		if not ok(a.age<.1,"the bowl cools down"):return
		steer180(p+Vector2.DOWN*.56)
	elif index:steer180(p+Vector2.RIGHT*.56)
	else:
		steer180(p+Map256.SCRAPE.back())
		if not ok(not a.step,"do not start from the last corner"):return
		for point in Map256.SCRAPE:steer180(p+point)
	for j in 221:
		if a.ready:break
		frame_inside()
	if not ok(a.ready,"finish the first gesture "+str([key,method,a.title,a.step,l._pos(),p])):return
	await view159("map256-first-"+str(index)+"-"+str(method))
	await press("nearby")
	await resume256(index,4+method,p)
	if not failed.is_empty():return
	a=l.sites[key]
	if index:
		var list:Array=Map256.BORDER if method else Map256.STROKE
		for point in list:steer180(p+point)
	elif not method:
		steer180(p+Vector2.DOWN*.56)
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"take the walkway from above"):return
		steer180(p+Vector2.UP*.56)
		steer180(p+Vector2.DOWN*.56)
	else:steer180(p)
	for j in 165:
		if a.ready:break
		frame_inside()
	if not ok(a.ready,"secure the result "+str([key,method,a.title,a.step,l._pos(),p])):return
	await press("nearby")
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(1024+index)==[34,l.kind,method],"physical outcome "+str([key,g.page,g.notice])):return
	if index:
		await press("saga_care" if method else "saga_watch")
		if not ok(g.saga.decision==1-method and not g.saga.tracing,"report is separate from how the dust was used"):return
		if not g.saga.ready():await press("saga_close")
	elif g.saga.decision<0:await press("saga_close")

func spores256(clue:int):
	if g.page!="saga":await menu_action("guide_saga")
	var feet:Vector2=l._pos()
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(l.saga_site()=="exit" and g.saga.tracing and feet.distance_to(l._pos())<.2,"pin the samples from the square"):return
	g.saga.arrive("gather",34,"0")
	if not ok(not Map256.stage(g.saga,1025) and not g.saga.trace_count,"no spores from an ordinary event"):return
	await venue("exit")
	if not failed.is_empty():return
	if not ok(w.active and l.saga_site()=="gather" and not w.travel_target,"gather on foot outside the gate"):return
	var deposit:Dictionary=g.assist.gather_point(34)
	if not ok(not deposit.is_empty(),"nearby deposit in the Citadel district"):return
	var before:=length_m
	await road(deposit.pos,"yellow spores",deposit.key)
	if not failed.is_empty():return
	var work=w.harvest
	if not ok(work.active() and work.key==deposit.key and not Map256.stage(g.saga,1025),"start the real harvest"):return
	var amount:int=g.gear.materials[work.item]
	for j in 690:
		if not work.active() or not failed.is_empty():break
		if not work.final and work.recovery<=0. and absf(work.cursor()-work.center)<.035:await press("harvest_hit")
		advance()
	if not ok(g.gear.materials[work.item]>amount and Map256.stage(g.saga,1025)==1 and not g.saga.ready() and not g.saga.trace_count,"a successful harvest carries spores as well as loot "+str([work.item,g.notice,Map256.stage(g.saga,1025)])):return
	await transfer169()
	if not failed.is_empty():return
	if not ok(l.saga_site()=="door" and l.saga_world_point()==w.center(34)+l.DOOR and Map256.stage(g.saga,1025)==1,"the sample redirects the guide to the gate"):return
	await road(w.center(34)+l.DOOR,"return with spores","door34")
	if not failed.is_empty():return
	if not ok(l.active and l.kind=="city" and l.saga_site()=="market" and not g.saga.ready(),"back through the gate without credit"):return
	print("SPORES256 ",clue," ",snappedf(length_m-before,.01)," m ",deposit.key)
	await venue("market")
	if not failed.is_empty():return
	await work256(1,clue)

func pair256(side:int,clue:int):
	if not ok(l.kind=="city" and l.region==34 and Map256.live(g.saga),"find Erlost after the siege"):return
	var hour:int=g.saga.promise(260)
	for trace in [bool(side),not bool(side)]:
		if trace:await spores256(clue)
		else:
			if l.kind!="city":await venue("exit")
			if not failed.is_empty():return
			if not ok(l.saga_site()=="landmark" and not l.sites.has(Map256.SITES[0]),"the map first needs the route fragment"):return
			await station151("landmark")
			if not failed.is_empty():return
			await work256(0,side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no repeated rune puzzle"):return
	var due:int=g.town.data.silver+g.saga.silver(256)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==257 and g.town.data.silver==due and l._pos().distance_to(feet)<.2,"one payment in place"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.active and s.current()==257 and s.traces.get(256)==1-clue and s.answers[256]==-1 and not s.ready() and not w.travel_target and s.promise(260)==hour,"do not transport the hero when the map opens"):return
	if not ok(s.echo(257).contains(Map256.AFTER[side]) and s.echo(257).contains(Map256.SIGNS[clue]),"remember both results"):return
	if l.kind=="city":await venue("market")
	if not failed.is_empty():return
	for i in [1,0]:
		if not i:await venue("exit")
		if not failed.is_empty():return
		var key:String=Map256.SITES[i]
		await station151(key)
		if not ok(g.notice==(Map256.SIGNS[clue] if i else Map256.AFTER[side]) and g.town.data.silver==due and not l.sites[key].has("tool") and not s.ready(),"remember the result on return "+str([key,g.notice])):return
		await view159("map256-return-"+str(i)+"-"+str(side))
	print("MAP256 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")

func inspect_gate(id:int):
	if g.saga.current()==256 and w.objs.has(w.focus) and w.objs[w.focus].has("slot"):
		var p:Vector2=w.objs[w.focus].pos
		ok(w.region(p)==34 and w.chunks.has(w.cell(p)),"actual Citadel harvest")
	else:super.inspect_gate(id)
