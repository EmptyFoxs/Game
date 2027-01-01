extends "bench235.gd"

const Saw236=preload("res://saga/saw236.gd")

func blade236(side:int):
	var keys:=Saw236.SITES
	if g.page=="saga":await press("saga_close")
	if not ok(l.saga_site()=="forge","walk from the square to the smithy"):return
	await venue("forge")
	if not failed.is_empty() or not space185(keys.slice(0,2)):return
	if not ok(l.kind=="forge" and not l.sites.has("fit34_work") and not g.saga.ready(),"the door is not a new blade"):return
	if Lash234.result(g.saga,937)>=0 and not ok(l.sites.has(Lash234.SITES[1]),"old crucible remains"):return
	await station151(keys[1])
	if not ok(not Saw236.stage(g.saga),"a bare hand cannot cut the pin"):return
	await station151(keys[0])
	var p:Vector2=l.sites[keys[0]].pos
	steer180(p)
	await press("nearby")
	if not ok(not Saw236.stage(g.saga),"choose a tool at the edge of the vise"):return
	steer180(p+Vector2.RIGHT*(.6 if side else -.6))
	await press("nearby")
	if not ok(Saw236.stage(g.saga)==(4 if side else 1),"choose punch or wire "+str([l._pos(),l.nearest(),g.notice])):return
	await portable67()
	if not failed.is_empty():return
	var vise:Dictionary=l.sites[keys[0]]
	if not ok(l.saga_site()==keys[0] and vise.tool.visible and not g.saga.ready(),"the selected tool survives DR34"):return
	if side:
		steer180(p+Vector2.LEFT*.56)
		for j in 30:frame_inside()
		await press("nearby")
		if not ok(Saw236.stage(g.saga)==4 and not vise.ready,"cannot fasten slack wire"):return
		steer180(p+Vector2.RIGHT*.59)
		for j in 200:
			if vise.age>=.58:break
			frame_inside()
		steer180(p)
		if not ok(vise.ready and vise.age>.5 and vise.age<.75,"tension in range "+str([vise.age,l._pos()])):return
		await view159("saw236-tension")
		await press("nearby")
	else:
		steer180(p+Vector2.RIGHT*.6)
		await press("nearby")
		if not ok(Saw236.stage(g.saga)==1,"cannot set every tooth the same way"):return
		for index in 3:
			steer180(p+Vector2.RIGHT*(.6 if index==1 else -.6))
			if not ok(Saw236.stage(g.saga)==index+1 and vise.ready,"alternate blade teeth "+str(index)):return
			if index==2:await view159("saw236-punch")
			await press("nearby")
			if not index:
				await portable67()
				if not failed.is_empty():return
				vise=l.sites[keys[0]]
	if not ok(Saw236.stage(g.saga)==5+side and not g.saga.ready() and l.saga_site()==keys[1],"the saw must reach the pin"):return
	await portable67()
	if not failed.is_empty():return
	await station151(keys[1])
	if not ok(Saw236.stage(g.saga)==5+side and not g.saga.ready(),"no cut without strokes"):return
	var hatch:Dictionary=l.sites[keys[1]]
	for step in 3 if side else 4:
		var axis:=Vector2.DOWN if side else Vector2.RIGHT
		steer180(hatch.pos+axis*(.57 if step%2 else -.57))
	if not ok(hatch.ready and l.nearest()==keys[1],"cut the bar by hand "+str([side,hatch.count,hatch.pos,l._pos(),l.nearest()])):return
	await view159("saw236-hatch"+str(side))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(944)==[34,"forge",side],"save the actual blade"):return
	if g.saga.decision<0:
		await press("saga_close")
		await venue("exit")

func scrap236(clue:int):
	var keys:=Saw236.SITES
	var feet:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l.region==34 and l.kind=="city" and l._pos().distance_to(feet)<.2 and l.saga_site()==keys[2],"follow scrap by the smithy without moving "+str([l.saga_site(),l.kind,l.sites.keys()])):return
	if not space185(keys.slice(2)):return
	await station151(keys[3])
	if not ok(not Saw236.stage(g.saga,945),"the tray needs material"):return
	await station151(keys[2])
	if not ok(Saw236.stage(g.saga,945)==1,"find both tools"):return
	steer180(l.sites[keys[2]].pos+Vector2.RIGHT*(.58 if clue else -.58))
	await press("nearby")
	await portable67()
	if not failed.is_empty():return
	if not ok(Saw236.stage(g.saga,945)==2+clue and l.saga_site()==keys[3] and not g.saga.ready(),"resume carrying magnet or sieve"):return
	await station151(keys[3])
	var tray:Dictionary=l.sites[keys[3]]
	var p:Vector2=tray.pos
	steer180(p)
	await press("nearby")
	if not ok(not g.saga.ready() and not tray.ready and not tray.count,"standing here does not sort scrap"):return
	if clue:
		for stroke in [-1,1,-1,1]:
			steer180(p+Vector2.RIGHT*stroke*.6)
		await press("nearby")
		if not ok(not g.saga.ready() and not tray.ready,"dust must settle"):return
		steer180(p)
		for j in 75:frame_inside()
		if not ok(tray.ready,"sieve level "+str([tray.count,tray.age,l._pos(),p])):return
		await view159("saw236-sieve")
		await press("nearby")
		if not ok(Saw236.stage(g.saga,945)==4 and l.saga_site()==keys[2] and not g.saga.ready(),"return to compare the powder"):return
		await portable67()
		if not failed.is_empty():return
		await station151(keys[2])
	else:
		for tooth in 3:
			steer180(p+Vector2.RIGHT*(.59 if tooth%2 else -.59))
			for j in 330:
				if tray.ready:break
				frame_inside()
			if not ok(tray.ready and tray.count==tooth,"wait for the iron "+str([tray.count,tray.age,l._pos(),p])):return
			if tooth==2:await view159("saw236-magnet")
			await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(945)==[34,"city",clue],"store the chosen sample"):return
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing,"separate sample and support"):return
	if not g.saga.ready():await press("saga_close")

func saw236(side:int):
	await pair236(side,side)

func pair236(side:int,clue:int):
	if not ok(l.kind=="city" and l.region==34 and Saw236.live(g.saga),"start the saw in the Citadel"):return
	for trace in [bool(side),not bool(side)]:
		if trace:await scrap236(clue)
		else:await blade236(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no order quiz after forging"):return
	var due:int=g.town.data.silver+g.saga.silver(236)
	var p:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==237 and g.town.data.silver==due and l._pos().distance_to(p)<.2,"pay once at the last job"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==237 and s.answers[236]==-1 and s.traces.get(236)==1-clue and Saw236.result(s,944)==side and Saw236.result(s,945)==clue,"keep both results across the chapter boundary"):return
	if not ok(s.echo(237).contains(Saw236.AFTER[side]) and s.echo(237).contains(Saw236.SIGNS[clue]),"remember the saw and the residue"):return
	if l.kind=="forge":await venue("exit")
	await venue("forge")
	await station151(Saw236.SITES[1])
	if not ok(g.notice==Saw236.AFTER[side] and g.town.data.silver==due and not l.sites.has(Saw236.SITES[0]),"revisit the hatch without a new tool"):return
	await view159("saw236-return"+str(side))
	await venue("exit")
	await station151(Saw236.SITES[3])
	if not ok(g.notice==Saw236.SIGNS[clue] and not s.ready() and g.town.data.silver==due and s.paid==237 and w.travel_target==null and l.kind=="city" and l.region==34,"the old tray cannot award a second sample"):return
	await view159("saw236-sign"+str(clue))
	print("SAW236 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
