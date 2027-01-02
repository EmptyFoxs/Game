extends "pendulum253.gd"

const Promise253=preload("res://saga/vow253.gd")

func watch253(side:int):
	var room:String=Promise253.ROOMS[side]
	var key:String=Promise253.SITES[side]
	var p:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_oath","saga_close"]:await press(cmd)
	if not ok(Promise253.live(g.saga) and l.kind=="city" and l.saga_site()==room and l._pos().distance_to(p)<.2 and not w.travel_target,"pin the keeper from 246 without moving"):return
	await venue(Promise253.ROOMS[1-side])
	if not ok(not l.sites.has(Promise253.SITES[1-side]) and l.saga_site()=="exit" and not g.saga.ready(),"no substitute for the keeper of the stone"):return
	await venue("exit")
	await venue(room)
	if not space185([key]):return
	if not ok(l.saga_site()==key and not g.saga.ready() and g.saga.instructions()==Promise253.hint(g.saga),"the doorway cannot settle a promise"):return
	await station151(key)
	if not ok(Promise253.stage(g.saga)==1+side*2,"consult "+Promise253.PEOPLE[side]+" "+str([l.nearest(),g.notice])):return
	await menu_action("guide_saga")
	for cmd in ["saga_fight","saga_close"]:await press(cmd)
	if not ok(not l.sites.has(key) and not g.saga.ready(),"put the promise aside"):return
	await portable67()
	await menu_action("guide_saga")
	for cmd in ["saga_oath","saga_close"]:await press(cmd)
	if not failed.is_empty():return
	if not ok(l.sites.has(key) and Promise253.stage(g.saga)==1+side*2,"unfinished promise survives a switch and a reload"):return
	var a:Dictionary=l.sites[key]
	steer180(a.pos)
	await press("nearby")
	if not ok(not a.ready and Promise253.stage(g.saga)==1+side*2 and not g.saga.ready(),"touching the centre cannot skip the first gesture"):return
	if side:
		steer180(a.pos+Vector2.RIGHT*.56)
		if not ok(a.step==0,"start on the left socket"):return
		for point in Promise253.RIM:steer180(a.pos+point*.56)
	else:
		for i in 2:
			steer180(a.pos+Vector2.RIGHT*(.56 if i else -.56))
			for j in 185:
				if a.step>i:break
				frame_inside()
	if not ok(a.ready,"wind the dial or catch both swings "+str([l._pos(),a.pos,a.title,a.step])):return
	await view159("vow253-wind-"+str(side))
	await press("nearby")
	await portable67()
	if not failed.is_empty():return
	if not ok(l.sites.has(key) and Promise253.stage(g.saga)==2+side*2 and not g.saga.ready(),"retain the wound mechanism"):return
	a=l.sites[key]
	steer180(a.pos)
	await press("nearby")
	if not ok(not a.ready and Promise253.stage(g.saga)==2+side*2,"no early stop or unfocused lens"):return
	if side:steer180(a.pos+Promise253.FOCUS)
	for j in 360:
		if a.ready:break
		frame_inside()
	if not ok(a.ready,"stop on the last word or capture the star "+str([a.title,l._pos(),a.pos])):return
	await view159("vow253-stop-"+str(side))
	await press("nearby")
	if not ok(g.saga.ready() and g.page=="saga" and Promise253.result(g.saga)==side and g.saga.encounter()[0]=="read","finish the watch in person "+str([g.notice,g.page])):return

func path253(seed:int):
	var side:int=g.saga.promise(253)
	if not ok(side in [0,1] and g.saga.deeds.get(246)==side,"the ruby has a known keeper"):return
	for trace in [bool(seed),not bool(seed)]:
		if trace:await arch253(1-side)
		else:await watch253(side)
		if not failed.is_empty():return
	if not ok(g.saga.oath and not g.saga.tracing and g.saga.ready() and g.saga.encounter()[0]=="read","keep the finished watch after investigating the arch"):return
	var due:int=g.town.data.silver+g.saga.silver(253)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==254 and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"one payment in place"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==254 and s.paid==254 and s.used_paths.get(253)==side and s.traces.get(253)==side and not s.ready() and not w.travel_target,"both leads survive in 254 "+str([s.current(),s.used_paths.get(253),s.traces.get(253)])):return
	if not ok(not s.witness.progress.has(1014) and not s.witness.history.has(1012) and s.echo(254).contains(Promise253.AFTER[side]) and s.echo(254).contains(Pendulum253.SIGNS[1-side]),"keep only the chosen route and the sign"):return
	if l.kind!="city":await venue("exit")
	await venue(Promise253.ROOMS[side])
	await station151(Promise253.SITES[side])
	if not ok(g.notice==Promise253.AFTER[side] and g.town.data.silver==due and not s.ready(),"a scar or a drop survives without a second reward "+g.notice):return
	await view159("vow253-return-"+str(side))
	await venue("exit")
	print("PATH253 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
