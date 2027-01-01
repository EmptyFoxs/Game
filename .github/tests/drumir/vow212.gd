extends "voyage211.gd"

const Vow212=preload("res://saga/vow212.gd")

func go():
	await start_eight(212,vow212)

func vow212(side:int):
	var keys:=Vow212.SITES
	var room:="castle" if side else "house"
	var feet:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(212)
	await menu_action("guide_saga")
	for cmd in ["saga_oath","saga_close"]:await press(cmd)
	if not ok(Vow212.live(g.saga) and g.saga.promise(212)==side and l._pos().distance_to(feet)<.2 and l.saga_site()==room,"recall the wizard in place "+str([l.saga_site(),g.saga.promise(212)])):return
	if not space185(keys.slice(0,1)):return
	await station151(keys[0])
	if not ok(not Vow212.stage(g.saga) and not g.saga.ready(),"no shortcut at the square"):return
	await venue(Vow212.ROOMS[1-side])
	if not ok(not l.sites.has(keys[2-side]) and l.saga_site()=="exit" and not g.saga.ready(),"the other answer gives no item"):return
	await venue("exit")
	await venue(room)
	if not ok(l.kind==room and l.saga_site()==keys[1+side] and not Vow212.stage(g.saga) and not g.saga.ready(),"the room alone cannot qualify "+str([l.kind,l.saga_site(),g.saga.ready()])):return
	if not space185([keys[1+side]]):return
	await station151(keys[1+side])
	await station151(keys[1+side])
	if not ok(Vow212.stage(g.saga)==1+2*side and l.saga_site()=="exit" and not g.saga.ready(),"one item even after revisiting"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.kind==room and Vow212.stage(g.saga)==1+2*side,"item survives DR34"):return
	await venue("exit")
	if not ok(l.kind=="city" and l.saga_site()==keys[0] and not g.saga.ready(),"back at the square on foot"):return
	await station151(keys[0])
	await portable67()
	if not failed.is_empty():return
	if not ok(Vow212.stage(g.saga)==2+2*side and l.saga_site()==keys[0] and not g.saga.ready(),"cup filled or lock open after DR34"):return
	var a:Dictionary=l.sites[keys[0]]
	steer180(a.pos)
	if side:
		steer180(a.pos-Vector2(.8,0.))
		if not ok(a.grip and not a.open,"take the handle"):return
		steer180(a.pos+Vector2(0.,1.))
		steer180(a.pos+Vector2(.8,0.))
		await press("nearby")
		if not ok(not a.grip and not g.saga.ready(),"letting go breaks the pull"):return
		steer180(a.pos-Vector2(.8,0.))
		steer180(a.pos+Vector2(.8,0.))
	else:
		for j in 60:frame_inside()
		steer180(a.pos+Vector2(.73,0.))
		for j in 40:frame_inside()
		await press("nearby")
		if not ok(not a.open and not g.saga.ready(),"moving disturbs the water"):return
		for j in 90:frame_inside()
	if not ok(a.open and not g.saga.ready() and l.nearest()==keys[0],"ready to look "+str([a.open,l.nearest(),l._pos(),a.pos])):return
	await view159("vow212-mirror"+str(side))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.encounter()[0]=="read" and g.saga.witness.history.get(850)==[18,"city",side] and not g.saga.witness.history.has(848),"resolve the promise alone "+str([g.page,g.notice,g.saga.ready()])):return
	feet=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.passed and not g.saga.receipt and g.saga.encounter()[0]=="deed","independent reaction to the shadow"):return
	await press("saga_pick"+str(1-side))
	if not ok(g.saga.receipt and g.saga.used_paths.get(212)==side and g.saga.deeds.get(212)==1-side and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"record the decision and pay once"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	await station151(keys[0])
	if not ok(g.saga.current()==213 and not g.saga.ready() and g.town.data.silver==due and g.notice==Vow212.AFTER[side] and g.saga.promise(222)==1-side,"reflection remains and feeds 222 "+g.notice):return
	await view159("vow212-after"+str(side))
	print("VOW212 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
