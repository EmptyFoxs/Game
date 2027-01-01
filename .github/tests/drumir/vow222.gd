extends "jean221.gd"

const Vow222=preload("res://saga/vow222.gd")

func vow222(side:int):
	var keys:=Vow222.SITES
	var room:="cellar" if side else "house"
	var feet:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(222)
	await menu_action("guide_saga")
	for cmd in ["saga_oath","saga_close"]:await press(cmd)
	if not ok(Vow222.live(g.saga) and g.saga.promise(222)==side and l._pos().distance_to(feet)<.2 and l.saga_site()==room,"recall the shadow in place "+str([l.saga_site(),g.saga.promise(222)])):return
	if not space185(keys.slice(0,1)):return
	await station151(keys[0])
	if not ok(not Vow222.stage(g.saga) and not g.saga.ready(),"no shortcut at the square"):return
	await venue(Vow222.ROOMS[1-side])
	if not ok(not l.sites.has(keys[2-side]) and l.saga_site()=="exit" and not g.saga.ready(),"the other answer gives no item"):return
	await venue("exit")
	await venue(room)
	if not ok(l.kind==room and l.saga_site()==keys[1+side] and not Vow222.stage(g.saga) and not g.saga.ready(),"the room alone cannot qualify "+str([l.kind,l.saga_site(),g.saga.ready()])):return
	if not space185([keys[1+side]]):return
	var key:String=keys[1+side]
	await station151(key)
	if not ok(Vow222.stage(g.saga)==1+2*side and l.saga_site()==key and not g.saga.ready(),"begin at the door or in the cellar"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.kind==room and Vow222.stage(g.saga)==1+2*side,"starting action survives DR34"):return
	var a:Dictionary=l.sites[key]
	if side:
		steer180(a.pos+Vow222.MARKS[1])
		for j in 60:frame_inside()
		await press("nearby")
		if not ok(not a.open and Vow222.stage(g.saga)==3 and l.nearest()==key,"right first cannot lift parcel"):return
		steer180(a.pos+Vow222.MARKS[0])
		for j in 90:frame_inside()
		if not ok(a.open and a.part.visible and a.part.position.x>.45 and l.nearest()==key,"shadow crosses to the right "+str([a.open,l._pos(),a.pos,l.nearest()])):return
		await view159("vow222-left")
		await press("nearby")
		await portable67()
		if not failed.is_empty():return
		if not ok(Vow222.stage(g.saga)==4 and l.saga_site()==key,"resume on the first plate"):return
		a=l.sites[key]
		steer180(a.pos+Vow222.MARKS[1])
		for j in 90:frame_inside()
		if not ok(a.open and a.part.position.x<-.45 and l.nearest()==key,"shadow follows back to the left"):return
	else:
		steer180(a.pos+Vector2(.75,.48))
		await press("nearby")
		if not ok(not a.open and a.waited<.45 and Vow222.stage(g.saga)==1,"early knock resets rhythm"):return
		for j in 300:
			if a.open:break
			frame_inside()
		if not ok(a.open and a.title=="Стучи!" and l.nearest()==key,"eighth beat "+str([a.title,a.waited,l.nearest()])):return
	await view159("vow222-ready"+str(side))
	await press("nearby")
	if not ok(Vow222.stage(g.saga)==2+3*side and l.saga_site()=="exit" and not g.saga.ready(),"pass or parcel, still in the room"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Vow222.stage(g.saga)==2+3*side and l.kind==room and not g.saga.ready(),"cargo survives DR34"):return
	await venue("exit")
	if not ok(l.kind=="city" and l.saga_site()==keys[0] and not g.saga.ready(),"back at the square on foot"):return
	await station151(keys[0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.encounter()[0]=="read" and g.saga.witness.history.get(890)==[34,"city",side] and not g.saga.witness.history.has(888),"resolve the promise alone "+str([g.page,g.notice,g.saga.ready()])):return
	feet=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.passed and not g.saga.receipt and g.saga.encounter()[0]=="deed","independent choice at the registry"):return
	await press("saga_pick"+str(1-side))
	if not ok(g.saga.receipt and g.saga.used_paths.get(222)==side and g.saga.deeds.get(222)==1-side and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"record the decision and pay once"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	await venue(room)
	await station151(key)
	if not ok(Vow222.result(g.saga)==side and g.notice==Vow222.AFTER[side] and not g.saga.ready() and g.town.data.silver==due,"no second package or reward"):return
	await view159("vow222-return"+str(side))
	await venue("exit")
	await station151(keys[0])
	if not ok(l.region==34 and l.kind=="city" and g.saga.current()==223 and g.saga.paid==223 and not g.saga.ready() and g.town.data.silver==due and g.notice==Vow222.AFTER[side] and g.saga.promise(228)==1-side,"courier remembers and choice reaches 228 "+g.notice):return
	steer180(l.sites[keys[0]].pos+Vector2(-1.1,1.42))
	await view159("vow222-after"+str(side))
	print("VOW222 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
