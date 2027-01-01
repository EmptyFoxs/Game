extends "cross242.gd"

const Shad243=preload("res://saga/shad243.gd")

func descent243():
	await venue("dungeon")
	if not failed.is_empty() or not old_nef237():return
	for floor_id in [1,2]:
		await march243("down")
		if not failed.is_empty():return
		if floor_id==1:
			fight_inside()
			await portable67()
			if not failed.is_empty():return
		if not ok(l.kind=="dungeon" and l.region==34 and not l.sites.has(Shad243.SITES[1]),"no duplicate latch on the stairs"):return
	ok(Shad243.room(l,false) and l.level==2 and l.under_city,"the duel is in the third hall "+str([l.level,l.kind,l.sites.keys()]))

func choose243(trace:bool,side:int):
	var key:String=Shad243.SITES[int(trace)]
	var k:=973 if trace else 972
	if not space185([key]):return
	await use130(key)
	if not ok(Shad243.stage(g.saga,k)==1 and not g.saga.ready(),"expose the catch or accept the challenge "+str([l.nearest(),g.notice])):return
	var p:Vector2=l.sites[key].pos
	steer180(p)
	await press("nearby")
	if not ok(Shad243.stage(g.saga,k)==1,"the middle cannot select equipment"):return
	steer180(p+Vector2.RIGHT*(.57 if side else -.57))
	await press("nearby")
	if not ok(Shad243.stage(g.saga,k)==2+side and not g.saga.ready(),"walk to the desired tool "+str([p,l._pos(),l.nearest(),g.notice])):return
	var feet:Vector2=l._pos()
	await portable67()
	if not failed.is_empty():return
	if not ok(l.sites.has(key) and l.sites[key].pos.distance_to(p)<.01 and l._pos().distance_to(feet)<.2,"the tool and the hero stay in place after DR34 "+str([key,p,l._pos(),feet])):return
	ok(Shad243.stage(g.saga,k)==2+side and l.saga_site()==key and not g.saga.ready() and l.sites[key].tool.visible and l.done("secret" if trace else "boss"),"resume the selected action on the same floor")

func duel243(side:int):
	var key:String=Shad243.SITES[0]
	await descent243()
	if not failed.is_empty():return
	if not ok(l.done("boss") or (not l.sites.has(key) and l.saga_site()=="boss"),"no challenge before the keeper"):return
	var attacks:=underground
	for attempt in 10:
		fight_inside()
		if l.done("boss") or not failed.is_empty():break
		await menu_action("guide_walk:boss")
		for j in 1400:
			if l.danger() or (l.trail.is_empty() and j>60) or not failed.is_empty():break
			frame_inside()
	fight_inside()
	if not ok(l.done("boss") and not g.saga.ready() and not g.saga.main_count and l.saga_site()==key and l.sites.has(key),"a defeated keeper does not disarm Shad "+str([l.saga_site(),l.sites.keys(),g.notice,underground-attacks])):return
	if not ok(l.sites[key].shad.who=="Шад","the challenger has arrived"):return
	await portable67()
	if not failed.is_empty():return
	await choose243(false,side)
	if not failed.is_empty():return
	var a:Dictionary=l.sites[key]
	var p:Vector2=a.pos
	steer180(p)
	await press("nearby")
	if not ok(not a.ready and not a.count and not g.saga.ready(),"standing in the line of attack does not win the duel"):return
	if side:
		steer180(p+Vector2.DOWN*.6)
		for j in 170:
			if a.ready:break
			frame_inside()
		if not ok(a.ready,"dodge the slash"):return
		await press("nearby")
		await portable67()
		if not failed.is_empty():return
		a=l.sites[key]
		steer180(p+Vector2.UP*.58)
		await press("nearby")
		if not ok(Shad243.stage(g.saga)==4 and not a.ready,"cannot tie without tightening both ends"):return
		for dir:Vector2 in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP]:steer180(p+dir*.58)
		if not ok(a.ready and a.count==3,"bind four wrists"):return
	else:
		for hand in 2:
			steer180(p+Vector2.RIGHT*(.56 if hand else -.56))
			for j in 170:
				if a.ready:break
				frame_inside()
			if not ok(a.ready and a.count==hand,"parry on the correct side "+str([a.age,a.title,a.pos,l._pos()])):return
			if not hand:
				await press("nearby")
				if not ok(not a.ready and a.count==1 and not g.saga.ready(),"a second parry is necessary"):return
	await view159("shad243-duel"+str(side))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(972)==[34,"dungeon",side],"end the duel under the dome "+str([g.notice,g.page,l.nearest()])):return
	if g.saga.decision<0:
		await press("saga_close")
		await climb243()

func catch243(clue:int):
	var key:String=Shad243.SITES[1]
	var feet:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(feet)<.2 and l.saga_site()=="dungeon" and not g.saga.ready(),"a clue on foot from the Citadel"):return
	await venue("dungeon")
	if not failed.is_empty() or not old_nef237():return
	if not ok(Shad243.room(l,true) and l.sites.has(key),"the catch is on the first landing"):return
	if not l.done("secret"):
		if not ok(l.saga_site()=="secret","open the real secret first"):return
		await use130(key)
		if not ok(not Shad243.stage(g.saga,973),"the secret gate blocks access"):return
		await use130("secret")
	if not ok(l.done("secret") and not g.saga.ready() and not g.saga.trace_count and l.saga_site()==key,"the lever alone does not free anyone "+str([l.saga_site(),g.notice])):return
	await choose243(true,clue)
	if not failed.is_empty():return
	var a:Dictionary=l.sites[key]
	var p:Vector2=a.pos
	if clue:
		steer180(p)
		for j in 175:
			if a.ready:break
			frame_inside()
		if not ok(a.ready and absf(a.tool.position.x)<.26,"the tooth is between the clamps"):return
		await press("nearby")
		await portable67()
		if not failed.is_empty():return
		await press("nearby")
		if not ok(Shad243.stage(g.saga,973)==4 and not g.saga.ready(),"the safety pin goes in from behind"):return
		steer180(p+Vector2.UP*.58)
	else:
		steer180(p+Vector2.DOWN*.6)
		for j in 100:
			if a.count==1:break
			frame_inside()
		await press("nearby")
		if not ok(a.count==1 and not a.ready and not g.saga.ready(),"one prisoner is not all three "+str([a.age,a.count,a.ready,a.pos,l._pos(),l.nearest(),a.title,g.notice])):return
		for j in 190:
			if a.ready:break
			frame_inside()
		if not ok(a.count==3 and a.ready,"keep the gate open until the last prisoner passes"):return
	await view159("shad243-catch"+str(clue))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(973)==[34,"dungeon",clue],"open the passage or jam the latch "+str([g.notice,l.nearest(),l._pos(),p])):return
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing,"support is independent of the latch"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func pair243(side:int,clue:int):
	if not ok(l.kind=="city" and l.region==34 and Shad243.live(g.saga),"start above the nave"):return
	for trace in [bool(side),not bool(side)]:
		if trace:await catch243(clue)
		else:await duel243(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","both outcomes are decided in the nave"):return
	var due:int=g.town.data.silver+g.saga.silver(243)
	var p:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==244 and g.town.data.silver==due and l._pos().distance_to(p)<.2,"collect once without leaving the floor"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==244 and s.answers[243]==-1 and s.traces.get(243)==1-clue and Shad243.result(s,972)==side and Shad243.result(s,973)==clue,"duel and latch stay separate"):return
	if not ok(s.echo(244).contains(Shad243.AFTER[side]) and s.echo(244).contains(Shad243.SIGNS[clue]),"carry both outcomes to the statues"):return
	await climb243()
	await descent243()
	if not failed.is_empty():return
	if not ok(l.done("boss") and l.sites.has(Shad243.SITES[0]) and l.sites[Shad243.SITES[0]].has("shad")==bool(side),"no revived keeper and only a bound Shad remains"):return
	await use130(Shad243.SITES[0])
	if not ok(g.notice==Shad243.AFTER[side] and s.paid==244 and not s.ready(),"the duel is over "+g.notice):return
	await view159("shad243-rim"+str(side))
	while l.level>0 and failed.is_empty():await march243("exit")
	if not failed.is_empty() or not old_nef237():return
	if not ok(l.done("secret"),"the secret gate remains open"):return
	await use130(Shad243.SITES[1])
	var balance:int=g.town.data.silver
	await use130(Shad243.SITES[1])
	if not ok(g.notice==Shad243.SIGNS[clue] and s.paid==244 and g.town.data.silver==balance and not s.ready(),"no duplicate reward "+g.notice):return
	await view159("shad243-gate"+str(clue))
	await venue("exit")
	if not ok(l.kind=="city" and l.region==34 and not w.travel_target,"return to the Citadel before a new journey"):return
	print("SHAD243 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")

func march243(key:String):
	var start:int=l.root.get_instance_id()
	for attempt in 18:
		fight_inside()
		if not failed.is_empty():return
		await menu_action("guide_walk:"+key)
		if not failed.is_empty():return
		for j in 1500:
			if l.root.get_instance_id()!=start:return
			if l.danger() or g.page!="" or (l.trail.is_empty() and l.target==""):break
			frame_inside()
		if l.root.get_instance_id()!=start:return
		if not l.danger():break
	ok(false,"stairs blocked "+str([key,l._pos(),l.nearest(),g.notice]))

func climb243():
	while l.level>0 and failed.is_empty():await march243("exit")
	if not failed.is_empty():return
	fight_inside()
	await march243("exit")
