extends "tribute228.gd"

const Vow228=preload("res://saga/vow228.gd")

func go():
	await start_eight(228,vow228)

func vow228(side:int):
	var keys:=Vow228.SITES
	var room:="forge" if side else "castle"
	var feet:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(228)
	await menu_action("guide_saga")
	for cmd in ["saga_oath","saga_close"]:await press(cmd)
	if not ok(Vow228.live(g.saga) and g.saga.promise(228)==side and l._pos().distance_to(feet)<.2 and l.saga_site()==room,"recall the promise in place "+str([l.saga_site(),g.saga.promise(228)])):return
	if not space185(keys.slice(0,1)):return
	await station151(keys[0])
	if not ok(not Vow228.stage(g.saga) and not g.saga.ready(),"no shortcut at the square"):return
	await venue(Vow228.ROOMS[1-side])
	if not ok(not l.sites.has(keys[2-side]) and l.saga_site()=="exit" and not g.saga.ready(),"the other answer gives no item"):return
	await venue("exit")
	await venue(room)
	if not ok(l.kind==room and l.saga_site()==keys[1+side] and not Vow228.stage(g.saga) and not g.saga.ready(),"the room alone cannot qualify "+str([l.kind,l.saga_site(),g.saga.ready()])):return
	if not space185([keys[1+side]]):return
	var key:String=keys[1+side]
	await station151(key)
	if not ok(Vow228.stage(g.saga)==1+4*side and l.saga_site()==key and not g.saga.ready(),"begin at the desk or in the forge"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.kind==room and Vow228.stage(g.saga)==1+4*side,"starting action survives DR34"):return
	var a:Dictionary=l.sites[key]
	if side:
		steer180(a.pos+Vow228.COOL)
		await press("nearby")
		if not ok(not a.open and Vow228.stage(g.saga)==5,"cold stamp cannot be used"):return
		for attempt in 2:
			steer180(a.pos+Vow228.HEAT)
			for j in 110:frame_inside()
			if not ok(a.open and l.nearest()==key,"brass is hot"):return
			await view159("vow228-heat")
			await press("nearby")
			if not ok(Vow228.stage(g.saga)==6,"lifted stamp"):return
			if not attempt:
				for j in 330:frame_inside()
				if not ok(Vow228.stage(g.saga)==5,"cooling without water permits retry"):return
		await portable67()
		if not failed.is_empty():return
		a=l.sites[key]
		steer180(a.pos+Vow228.COOL)
		for j in 4:frame_inside()
		if not ok(a.open and l.nearest()==key,"cool it at the other basin"):return
		await press("nearby")
	else:
		steer180(a.pos+Vow228.TYPE[2])
		await press("nearby")
		if not ok(Vow228.stage(g.saga)==1,"no skipping to the last letter"):return
		for j in 3:
			a=l.sites[key]
			steer180(a.pos+Vow228.TYPE[j])
			await view159("vow228-letter"+str(j))
			await press("nearby")
			if not ok(Vow228.stage(g.saga)==2+j,"letter accepted "+str(j)):return
			if not j:await portable67()
			if not failed.is_empty():return
	if not ok(Vow228.stage(g.saga)==4+3*side and l.saga_site()=="exit" and not g.saga.ready(),"copy or stamp, still in the room"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Vow228.stage(g.saga)==4+3*side and l.kind==room and not g.saga.ready(),"cargo survives DR34"):return
	await venue("exit")
	if not ok(l.kind=="city" and l.saga_site()==keys[0] and not g.saga.ready(),"back at the square on foot"):return
	await station151(keys[0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.encounter()[0]=="read" and g.saga.witness.history.get(914)==[12,"city",side] and not g.saga.witness.history.has(912),"resolve the promise alone "+str([g.page,g.notice,g.saga.ready()])):return
	feet=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.used_paths.get(228)==side and g.saga.paid==229 and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"record the decision and pay once"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	await venue(room)
	await station151(key)
	if not ok(Vow228.result(g.saga)==side and g.notice==Vow228.AFTER[side] and not g.saga.ready() and g.town.data.silver==due,"no second package or reward"):return
	await view159("vow228-return"+str(side))
	await venue("exit")
	await station151(keys[0])
	if not ok(l.region==12 and l.kind=="city" and g.saga.current()==229 and g.saga.paid==229 and not g.saga.ready() and g.town.data.silver==due and g.notice==Vow228.AFTER[side],"courier remembers "+g.notice):return
	steer180(l.sites[keys[0]].pos+Vector2(-1.1,1.42))
	await view159("vow228-after"+str(side))
	print("VOW228 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
