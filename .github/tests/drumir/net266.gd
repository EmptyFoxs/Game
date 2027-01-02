extends "key265.gd"

const Net266=preload("res://saga/net266.gd")

func resume266(index:int,n:int,p:Vector2):
	var feet:Vector2=l._pos()
	await portable67()
	if not failed.is_empty():return
	var key:String=Net266.SITES[index]
	if not ok(l.sites.has(key) and l.saga_site()==key and not g.saga.ready() and not str(l.sites[key].get("title","")).is_empty() and Net266.stage(g.saga,1064+index)==n,"resume at "+key):return
	if not ok(l._pos().distance_to(feet)<.2 and l.sites[key].pos.distance_to(p)<.01,"station and feet stay put"):return

func pole266():
	if not ok(l.saga_site()=="exit" and not g.saga.tracing,"search outside the gates"):return
	g.saga.arrive("gather",0,"0")
	if not ok(not Net266.stage(g.saga) and not g.saga.count,"event alone cannot brace the net"):return
	await venue("exit")
	if not failed.is_empty():return
	if not ok(w.active and l.saga_site()=="gather" and not w.travel_target,"gather on foot outside the gate"):return
	var deposit:Dictionary=g.assist.gather_point(0)
	if not ok(not deposit.is_empty(),"nearby deposit in the Bright City district"):return
	var before:=length_m
	await road(deposit.pos,"lever",deposit.key)
	if not failed.is_empty():return
	var work=w.harvest
	if not ok(work.active() and work.key==deposit.key and not Net266.stage(g.saga,1064),"start the real harvest"):return
	var amount:int=g.gear.materials[work.item]
	for j in 690:
		if not work.active() or not failed.is_empty():break
		if not work.final and work.recovery<=0. and absf(work.cursor()-work.center)<.035:await press("harvest_hit")
		advance()
	if not ok(g.gear.materials[work.item]>amount and Net266.stage(g.saga,1064)==1 and not g.saga.ready() and not g.saga.count,"a successful harvest carries a brace as well as loot "+str([work.item,g.notice,Net266.stage(g.saga,1064)])):return
	await transfer169()
	if not failed.is_empty():return
	if not ok(l.saga_site()=="door" and l.saga_world_point()==w.center(0)+l.DOOR and Net266.stage(g.saga,1064)==1,"the brace redirects the guide to the gate"):return
	await road(w.center(0)+l.DOOR,"return with a brace","door0")
	if not failed.is_empty():return
	if not ok(l.active and l.kind=="city" and l.saga_site()==Net266.SITES[0] and not g.saga.ready(),"back through the gate without credit"):return
	print("BRACE266 "," ",snappedf(length_m-before,.01)," m ",deposit.key)

func rig266(index:int,method:int):
	var key:String=Net266.SITES[index]
	if not space185([key]):return
	if index:
		if not ok(l.under_city and not l.level,"follow the rope down one level"):return
		if not l.done("secret"):
			await use130(key)
			if not ok(l.saga_site()=="secret" and not Net266.stage(g.saga,1065) and not g.saga.ready(),"the grille still covers the captive"):return
			await use130("secret")
		if not ok(l.done("secret") and l.saga_site()==key and not g.saga.ready(),"opening the grille does not free him"):return
		await use130(key)
	else:await station151(key)
	if not failed.is_empty():return
	var p:Vector2=l.sites[key].pos
	steer180(p)
	await press("nearby")
	if not ok(Net266.stage(g.saga,1064+index)==1 and not g.saga.ready(),"no default edge "+str([l._pos(),p,g.notice])):return
	steer180(p+Vector2.RIGHT*(.56 if method else -.56))
	await press("nearby")
	await resume266(index,2+method,p)
	if not failed.is_empty():return
	var a:Dictionary=l.sites[key]
	if index:
		if method:
			steer180(p+Net266.CROSS[3])
			await press("nearby")
			if not ok(not a.ready and not a.step,"the last hook cannot start a cross"):return
			for point in Net266.CROSS:steer180(p+point)
		else:
			for i in [2,0,1]:
				steer180(p+Net266.STRANDS[i])
				for j in 36:frame_inside()
				if not i:
					await press("nearby")
					if not ok(a.step==2 and not a.ready,"one more strand above the captive"):return
	elif method:
		steer180(p)
		await press("nearby")
		if not ok(not a.ready and Net266.stage(g.saga)==3,"wait for both hunters"):return
		for j in 212:
			if a.ready:break
			frame_inside()
	else:
		steer180(p+Vector2.UP*.56)
		await press("nearby")
		if not ok(not a.ready and not a.step,"start below the net"):return
		for point in [Vector2.DOWN,Vector2.ZERO,Vector2.UP]:steer180(p+point*.56)
	if not ok(a.ready,"secure the rope "+str([key,method,a.title,a.step,l._pos(),p])):return
	await view159("net266-first-"+str(index)+"-"+str(method))
	await press("nearby")
	await resume266(index,4+method,p)
	if not failed.is_empty():return
	a=l.sites[key]
	if index:
		if method:steer180(p+Vector2.UP*.56)
		else:
			steer180(p+Vector2.DOWN*.56)
			await press("nearby")
			if not ok(not a.ready and not g.saga.ready(),"hold the captive before lowering"):return
			steer180(p)
			for j in 93:frame_inside()
			steer180(p+Vector2.DOWN*.56)
	elif method:
		steer180(p+Vector2.LEFT*.56)
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"the free end is on the right"):return
		steer180(p+Vector2.RIGHT*.56)
		steer180(p+Vector2.LEFT*.56)
	else:
		var anchor:=1 if Net266.result(g.saga,1060)==1 else -1
		steer180(p+Vector2.RIGHT*.56*anchor)
		for j in 41:frame_inside()
		await press("nearby")
		if not ok(not a.ready and a.age>.45,"the lever can still slip"):return
		steer180(p)
		for j in 43:frame_inside()
		if not ok(a.age==.0,"the net fell back down"):return
		steer180(p+Vector2.RIGHT*.56*anchor)
	for j in 165:
		if a.ready:break
		frame_inside()
	if not ok(a.ready,"secure the result "+str([key,method,a.title,a.step,l._pos(),p])):return
	await press("nearby")
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(1064+index)==[0,l.kind,method],"physical outcome "+str([key,g.page,g.notice])):return
	if index:
		await press("saga_care" if method else "saga_watch")
		if not ok(g.saga.decision==1-method and not g.saga.tracing,"report is separate from the tool"):return
		if not g.saga.ready():await press("saga_close")
	elif g.saga.decision<0:await press("saga_close")

func pair266(side:int,clue:int):
	if not ok(l.kind=="city" and l.region==0 and Net266.live(g.saga),"find Durin at the gate"):return
	for trace in [bool(side),not bool(side)]:
		if trace:
			if g.page!="saga":await menu_action("guide_saga")
			var feet:Vector2=l._pos()
			for cmd in ["saga_trace","saga_close"]:await press(cmd)
			if not ok(g.saga.tracing and l.saga_site()=="dungeon" and feet.distance_to(l._pos())<.2,"the hero stays in place"):return
			await venue("dungeon")
		else:
			if l.kind!="city":await venue("exit")
			if not failed.is_empty():return
			await pole266()
		if not failed.is_empty():return
		await rig266(int(trace),clue if trace else side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no repeated rune puzzle"):return
	var due:int=g.town.data.silver+g.saga.silver(266)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==267 and g.town.data.silver==due and l._pos().distance_to(feet)<.2,"one payment in place"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.active and s.current()==267 and s.traces.get(266)==1-clue and s.answers[266]==-1 and not s.ready() and not w.travel_target,"do not transport the hero when the branch appears"):return
	if not ok(s.echo(267).contains(Net266.AFTER[side]) and s.echo(267).contains(Net266.SIGNS[clue]),"remember both results"):return
	if l.kind=="city":await venue("dungeon")
	if not failed.is_empty():return
	for i in [1,0]:
		if not i:await venue("exit")
		if not failed.is_empty():return
		var key:String=Net266.SITES[i]
		if i:await use130(key)
		else:await station151(key)
		if not ok(g.notice==(Net266.SIGNS[clue] if i else Net266.AFTER[side]) and g.town.data.silver==due and not l.sites[key].has("tool") and not s.ready(),"remember the result on return "+str([key,g.notice])):return
		await view159("net266-return-"+str(i)+"-"+str(side))
	print("NET266 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")

func inspect_gate(id:int):
	if g.saga.current()==266 and w.objs.has(w.focus) and w.objs[w.focus].has("slot"):
		var p:Vector2=w.objs[w.focus].pos
		ok(w.region(p)==0 and w.chunks.has(w.cell(p)),"actual Bright City harvest")
	else:super.inspect_gate(id)
