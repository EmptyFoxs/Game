extends "voyage211.gd"

const Vow210=preload("res://saga/vow210.gd")

func go():
	await start_eight(210,vow210)

func vow210(side:int):
	var keys:=Vow210.SITES
	var room:="inn" if side else "house"
	var feet:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(210)
	await menu_action("guide_saga")
	for cmd in ["saga_oath","saga_close"]:await press(cmd)
	if not ok(Vow210.live(g.saga) and g.saga.promise(210)==side and l._pos().distance_to(feet)<.2 and l.saga_site()==room,"recall the decision in place "+str([l.saga_site(),g.saga.promise(210)])):return
	await station151(keys[0])
	if not ok(not Vow210.stage(g.saga) and not g.saga.ready(),"no shortcut at the square"):return
	if not space185(keys.slice(0,1)):return
	await venue(room)
	if not ok(l.kind==room and l.saga_site()==keys[1+side] and not Vow210.stage(g.saga) and not g.saga.ready(),"room is not the reward "+str([l.kind,l.saga_site(),g.saga.ready()])):return
	if not space185(keys.slice(2) if side else keys.slice(1,2)):return
	if side:
		# Go against the suggested order. Repeating a reply cannot add a bit.
		for i in [4,4,2]:await station151(keys[i])
		if not ok(Vow210.stage(g.saga)==7 and l.saga_site()==keys[3] and not g.saga.ready(),"two distinct voices"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(l.kind=="inn" and Vow210.stage(g.saga)==7,"both replies survived"):return
		await station151(keys[3])
		await view159("vow210-voices")
	else:
		await station151(keys[1])
		await portable67()
		if not failed.is_empty():return
		var a:Dictionary=l.sites[keys[1]]
		await pull182(a.pos)
		await press("nearby")
		if not ok(Vow210.stage(g.saga)==1 and not a.open and not a.part.visible,"no tracing in the dark"):return
		await pull182(a.pos+Vow210.LIGHT_SPOT)
		if not ok(a.open and a.part.visible and l.nearest()==keys[1],"shadow on paper "+str([l._pos(),l.nearest(),a.open])):return
		await view159("vow210-shadow")
		await press("nearby")
	if not ok(Vow210.stage(g.saga)==(9 if side else 2) and l.saga_site()=="exit" and not g.saga.ready(),"the hero still has to leave"):return
	await venue("exit")
	await portable67()
	if not failed.is_empty():return
	if not ok(l.kind=="city" and l.saga_site()==keys[0] and not g.saga.ready(),"back at the square on foot"):return
	await station151(keys[0])
	if side:
		var a:Dictionary=l.sites[keys[0]]
		if not ok(a.knocks==1 and not g.saga.ready(),"first knock alone"):return
		await pull182(a.pos)
		for i in 190:frame_inside()
		if not ok(not a.knocks and not g.saga.ready(),"a lone knock expires"):return
		for i in 3:await press("nearby")
		if not ok(a.knocks==1 and not g.saga.ready(),"rapid third knock cannot finish"):return
		await press("nearby")
		for i in 80:frame_inside()
		if not ok(a.open and a.part.visible and not g.saga.ready(),"wait for the final beat"):return
		await view159("vow210-knock")
		await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.encounter()[0]=="read" and g.saga.witness.history.get(842)==[19,"city",side] and not g.saga.witness.history.has(840),"resolve the promise alone "+str([g.page,g.notice,g.saga.ready()])):return
	feet=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.used_paths.get(210)==side and g.saga.answers[210]==side and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"record the actual decision and pay once"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	await station151(keys[0])
	if not ok(g.saga.current()==211 and not g.saga.ready() and g.town.data.silver==due and g.notice==Vow210.AFTER[side] and g.saga.promise(220)==side,"the voice remains and feeds 220 "+g.notice):return
	await view159("vow210-after"+str(side))
	print("VOW210 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
