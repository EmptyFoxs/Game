extends "ruby246.gd"

const Gear247=preload("res://saga/gear247.gd")

func fittings247(side:int):
	var keys:=Gear247.SITES
	if g.page=="saga":await press("saga_close")
	if not ok(l.kind=="city" and l.saga_site()==keys[0] and not g.saga.ready(),"find the snagged pack by the gate"):return
	if not space185([keys[0]]):return
	await station151(keys[0])
	if not ok(Gear247.stage(g.saga)==1 and l.sites[keys[0]].smith.who=="Авось" and l.sites[keys[0]].cub.visible and l.saga_site()=="market","measure the straps with Avos"):return
	await venue("market")
	if not failed.is_empty() or not space185([keys[1]]):return
	if not ok(l.saga_site()==keys[1] and not g.saga.ready(),"walking into the market gives no buckles"):return
	await station151(keys[1])
	var rack:Vector2=l.sites[keys[1]].pos
	steer180(rack+Vector2.RIGHT*.61)
	await press("nearby")
	if not ok(Gear247.stage(g.saga)==1 and not g.saga.ready(),"the narrow clasp won't hold the broad strap"):return
	steer180(rack+Vector2.LEFT*.61)
	await press("nearby")
	if not ok(Gear247.stage(g.saga)==2 and not g.saga.ready(),"broad buckle in hand"):return
	if not side:
		for trace in [true,false]:
			var feet:Vector2=l._pos()
			await menu_action("guide_saga")
			for cmd in ["saga_trace","saga_close"]:await press(cmd)
			if not ok(g.saga.tracing==trace and feet.distance_to(l._pos())<.2 and l.sites.has(keys[1])!=trace and l.saga_site()==("exit" if trace else keys[1]),"leave and resume the fitting in place"):return
			await portable67()
			if not failed.is_empty():return
	else:await portable67()
	if not failed.is_empty():return
	if not ok(l.kind=="market" and l.saga_site()==keys[1] and Gear247.stage(g.saga)==2 and not g.saga.ready(),"first buckle survives transfer"):return
	steer180(rack+Vector2.RIGHT*.61)
	await press("nearby")
	if not ok(Gear247.stage(g.saga)==3 and l.saga_site()=="exit" and not g.saga.ready(),"two loose buckles cannot finish the fitting"):return
	await venue("exit")
	await station151(keys[0])
	if not failed.is_empty():return
	var p:Vector2=l.sites[keys[0]].pos
	steer180(p+Vector2.RIGHT*(.62 if side else -.62))
	await press("nearby")
	await portable67()
	if not failed.is_empty():return
	if not ok(l.saga_site()==keys[0] and Gear247.stage(g.saga)==(6 if side else 4) and l.sites[keys[0]].pos.distance_to(p)<.01,"same cub and method on return"):return
	var a:Dictionary=l.sites[keys[0]]
	if side:
		steer180(p+Vector2.UP*.81)
		steer180(p+Vector2.DOWN*.81)
		await press("nearby")
		if not ok(not a.ready and not a.step and not g.saga.ready(),"plate cannot go through the cub"):return
		for j in 5:steer180(p+Vector2.UP.rotated(j*PI/4.)*.81)
		if not ok(a.ready and a.tool.visible and cos(a.tool.rotation.y)>.9,"swing the plate around the right paw "+str([a.step,l._pos(),p,a.title])):return
		await view159("gear247-shield")
		await press("nearby")
	else:
		for j in 2:
			a=l.sites[keys[0]]
			var lane:=p+Vector2.RIGHT*(1.1*j-.55)
			steer180(lane+Vector2.UP*.63)
			steer180(p)
			steer180(lane+Vector2.DOWN*.63)
			await press("nearby")
			if not ok(not a.ready and Gear247.stage(g.saga)==4+j and not g.saga.ready(),"clasp slips off the strap"):return
			steer180(lane+Vector2.UP*.63)
			steer180(lane+Vector2.DOWN*.63)
			if not ok(a.ready and a.tool.visible and a.tool.position.z>.37,"straight draw "+str([j,a.step,l._pos(),p,a.title])):return
			await view159("gear247-strap"+str(j))
			await press("nearby")
			if not j:
				await portable67()
				if not failed.is_empty():return
				if not ok(Gear247.stage(g.saga)==5 and not g.saga.ready(),"only left strap fastened"):return
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(988)==[35,"city",side],"fitting decided by the action "+str([g.page,g.notice,Gear247.stage(g.saga)])):return

func plates247(clue:int):
	var key:String=Gear247.SITES[2]
	var p:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l.saga_site()=="forge" and l._pos().distance_to(p)<.2,"visit the real smithy"):return
	await venue("forge")
	if not failed.is_empty() or not space185([key]):return
	if not ok(l.saga_site()==key and not g.saga.ready(),"forge entry cannot move plates"):return
	await station151(key)
	if not ok(Gear247.stage(g.saga,989)==1 and not g.saga.ready(),"inspect the frame"):return
	p=l.sites[key].pos
	steer180(p+Vector2.RIGHT*(.61 if clue else -.61))
	await press("nearby")
	await portable67()
	if not failed.is_empty():return
	if not ok(l.kind=="forge" and l.saga_site()==key and Gear247.stage(g.saga,989)==(4 if clue else 2),"frame remembers the chosen tool"):return
	var a:Dictionary=l.sites[key]
	if clue:
		steer180(p+Vector2.RIGHT*.61)
		for j in 180:frame_inside()
		await press("nearby")
		if not ok(a.load>.95 and not a.ready and not g.saga.ready(),"overloaded buckles cannot pass"):return
		steer180(p+Vector2.LEFT*.61)
		for j in 115:
			if a.load<.65:break
			frame_inside()
		steer180(p)
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"hold the load before removing it"):return
		for j in 65:frame_inside()
		if not ok(a.ready and a.tool.position.y>.84,"counterweight held within the blue band "+str([a.load,a.age,l._pos(),p])):return
		await view159("gear247-load")
		await press("nearby")
	else:
		for j in 2:
			a=l.sites[key]
			var offset:=Vector2.RIGHT*(1.22*j-.61)
			steer180(p-offset)
			await press("nearby")
			if not ok(not a.ready and Gear247.stage(g.saga,989)==j+2,"wrong shoulder"):return
			steer180(p+offset)
			for tick in 125:
				if a.ready:break
				frame_inside()
			if not ok(a.ready and absf(a.tool.position.y-1.2)<.14,"align the hinge "+str([a.title,p,l._pos()])):return
			await view159("gear247-pin"+str(j))
			await press("nearby")
			if not j:
				await portable67()
				if not failed.is_empty():return
				if not ok(Gear247.stage(g.saga,989)==3 and not g.saga.ready(),"first pin survives transfer"):return
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(989)==[35,"forge",clue],"frame outcome recorded "+str([g.page,g.notice,Gear247.stage(g.saga,989)])):return
	await press("saga_care" if clue else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-clue,"support independent of the test"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func pair247(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==35 and Gear247.live(g.saga),"begin at the gate"):return
	for trace in [bool(side),not bool(side)]:
		if trace:await plates247(clue)
		else:await fittings247(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no extra quiz after fastening the armour"):return
	var due:int=g.town.data.silver+g.saga.silver(247)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==248 and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"settle in the district once"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==248 and s.active and s.answers[247]==side and s.traces.get(247)==1-clue and Gear247.result(s,988)==side and Gear247.result(s,989)==clue,"actions and support retained"):return
	if not ok(s.echo(248).contains(Gear247.AFTER[side]) and s.echo(248).contains(Gear247.SIGNS[clue]),"both records before the hunters arrive"):return
	if l.kind=="city":await venue("forge")
	await station151(Gear247.SITES[2])
	if not failed.is_empty():return
	if not ok(g.notice==Gear247.SIGNS[clue] and l.sites[Gear247.SITES[2]].title==["Шарниры","Гиря"][clue] and g.town.data.silver==due,"frame on return"):return
	await view159("gear247-frame"+str(clue))
	await venue("exit")
	await station151(Gear247.SITES[0])
	if not failed.is_empty():return
	var stand:Dictionary=l.sites[Gear247.SITES[0]]
	if not ok(stand.title==["Лямки","Щит"][side] and not stand.has("cub") and not stand.has("smith") and g.notice==Gear247.AFTER[side] and g.town.data.silver==due and not s.ready() and s.paid==248 and not w.travel_target,"only the spare harness remains, no payment or travel"):return
	var next:String=s.witness.Hunters248.SITES[0]
	if not ok(l.saga_site()==next and l.sites.has(next) and l.sites[next].bear.visible and l.sites[next].pos.distance_to(stand.pos)>2.8,"one cub at the next station, clear of the fitting rack"):return
	await view159("gear247-return"+str(side))
	print("GEAR247 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
