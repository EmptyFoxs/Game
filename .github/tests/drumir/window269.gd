extends "line268.gd"

const Window269=preload("res://saga/window269.gd")

func resume269(i:int,p:Vector2,n:int):
	var feet:Vector2=l._pos()
	await portable67()
	if not failed.is_empty():return
	var key:String=Window269.SITES[i]
	if not ok(l.region==0 and l.sites.has(key) and l.saga_site()==key and l._pos().distance_to(feet)<.2,"restore the final site on foot"):return
	ok(l.sites[key].pos.distance_to(p)<.01 and Window269.stage(g.saga,1076+i)==n and not g.saga.ready() and not g.saga.witness.history.has(1076+i),"restore the lens or token before commit")

func choose269(trace:bool,side:int):
	var i:=int(trace)
	var key:String=Window269.SITES[i]
	if trace:
		var feet:Vector2=l._pos()
		if g.page!="saga":await menu_action("guide_saga")
		for cmd in ["saga_trace","saga_close"]:await press(cmd)
		if not ok(g.saga.tracing and l.kind=="city" and feet.distance_to(l._pos())<.2 and l.saga_site()=="landmark" and not w.travel_target,"the first token belongs to the square"):return
		await station151("landmark")
	else:
		if not ok(l.kind=="city" and l.saga_site()=="house" and not l.sites.has(key),"walk home"):return
		await venue("house")
	if not failed.is_empty() or not space185([key]):return
	if not ok(l.saga_site()==key and not g.saga.ready() and Window269.stage(g.saga,1076+i)==i,"the venue cannot finish the quest"):return
	await station151(key)
	if not failed.is_empty():return
	var p:Vector2=l.sites[key].pos
	steer180(p)
	await press("nearby")
	if not ok(Window269.stage(g.saga,1076+i)==1,"do not guess the last choice"):return
	steer180(p+Vector2.RIGHT*(.56 if side else -.56))
	await press("nearby")
	await resume269(i,p,2+side)
	if not failed.is_empty():return
	var a:Dictionary=l.sites[key]
	steer180(p)
	if trace:
		if side:
			for j in 160:
				if a.ready:break
				frame_inside()
		else:
			steer180(p+Vector2.UP*.56)
			await press("nearby")
			if not ok(not a.ready,"cannot thread backwards"):return
			for d in [Vector2.DOWN,Vector2.LEFT,Vector2.UP]:steer180(p+d*.56)
	elif side:
		steer180(p+Vector2.LEFT*.56)
		steer180(p)
		await press("nearby")
		if not ok(not a.ready,"one ray does not complete the map"):return
		steer180(p+Vector2.RIGHT*.56)
		steer180(p)
	else:
		steer180(p+Vector2.LEFT*.56)
		await press("nearby")
		await press("nearby")
		if not ok(not a.ready,"one shutter twice cannot hide the conversation"):return
		steer180(p+Vector2.RIGHT*.56)
	if not ok(a.ready,"project or press "+str([a.title,a.step,a.age,a.last,p,l._pos()])):return
	await press("nearby")
	await resume269(i,p,4+side)
	if not failed.is_empty():return
	a=l.sites[key]
	steer180(p)
	if trace and not side:
		steer180(p+Vector2.RIGHT*.58)
		steer180(p+Vector2.LEFT*.58)
	elif side:
		steer180(p+(Vector2.DOWN if trace else Vector2.UP)*.58)
		for j in 88:frame_inside()
	else:
		var hinge:=Window269.hinge(g.saga)
		steer180(p-Vector2.RIGHT*hinge*.56)
		for j in 84:frame_inside()
		if not ok(not a.age,"the lens must use the actual hinge"):return
		steer180(p+Vector2.RIGHT*hinge*.56)
		for j in 84:frame_inside()
		steer180(p)
	if not ok(a.ready,"focus or bind "+str([a.title,a.last,a.age,p,l._pos()])):return
	await view159("window269-"+str(i)+"-"+str(side))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and Window269.result(g.saga,1076+i)==side,"last physical choice"):return
	if trace:
		await press("saga_care" if side else "saga_watch")
		if not ok(g.saga.decision==1-side and not g.saga.tracing,"tell the family independently"):return
		if not g.saga.ready():await press("saga_close")
	elif g.saga.decision<0:
		await press("saga_close")
		await venue("exit")

func pair269(side:int,clue:int):
	if not ok(l.kind=="city" and l.region==0 and Window269.live(g.saga),"start on the square"):return
	var wallet:int=g.town.data.silver
	for trace in [bool(side),not bool(side)]:
		await choose269(trace,clue if trace else side)
		if not failed.is_empty():return
		if not ok(wallet==g.town.data.silver and g.saga.paid==269,"neither half pays early"):return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","the prism already sets the channel"):return
	var feet:Vector2=l._pos()
	var due:int=wallet+g.saga.silver(269)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==270 and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"one final payment"):return
	await press("saga_next")
	if not ok(g.saga.finished() and g.saga.view=="ending" and g.saga.answers[269]==side and g.saga.traces[269]==1-clue,"ending and token"):return
	for letter in 3:await press("saga_postscript")
	if not ok(g.saga.postscript==3 and not g.saga.last_letter().is_empty(),"read the three letters"):return
	await press("saga_close")
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.finished() and not s.active and s.answers[269]==side and s.traces.get(269)==1-clue and Window269.result(s,1076)==side and Window269.result(s,1077)==clue,"retain the ending"):return
	if not ok(s.echo(270).contains(Window269.AFTER[side]) and s.echo(270).contains(Window269.SIGNS[clue]),"both outcomes reach the diary"):return
	if l.kind=="city":await venue("house")
	for i in [0,1]:
		if not failed.is_empty():return
		var key:String=Window269.SITES[i]
		if not ok(l.sites.has(key) and not l.sites[key].has("tool"),"retain the final site"):return
		await station151(key)
		if not ok(g.notice==(Window269.SIGNS[clue] if i else Window269.AFTER[side]) and s.paid==270 and g.town.data.silver==due,"do not pay again "+g.notice):return
		await view159("window269-return-"+str(i)+"-"+str(side))
		if not i:await venue("exit")
	if not ok(l.kind=="city" and not w.travel_target and l.sites.landmark.title==["Окно семьи","Карта переходов"][side] and l.root.has_node("Plaza34"),"public memorial "+l.sites.landmark.title):return
	print("WINDOW269 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
