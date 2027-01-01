extends "approach226.gd"

const Ore226=preload("res://saga/ore226.gd")

func slag226(clue:int):
	var keys:=Ore226.SITES
	var here:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(here)<.2 and l.saga_site()=="forge","choose assay in place "+l.saga_site()):return
	await venue("forge")
	if not space185(keys.slice(3)):return
	await station151(keys[4])
	if not ok(not Ore226.stage(g.saga,905) and not g.saga.ready(),"the magnet alone gives no credit"):return
	await station151(keys[3])
	if not ok(Ore226.stage(g.saga,905)==1 and not g.saga.ready(),"compare the ingots first"):return
	await station151(keys[4+clue])
	await portable67()
	if not failed.is_empty():return
	if not ok(Ore226.stage(g.saga,905)==2+clue and not g.saga.ready() and l.saga_site()==keys[4+clue],"keep the chosen instrument"):return
	var item:Dictionary=l.sites[keys[4+clue]]
	var p:Vector2=item.pos
	if clue:
		steer180(p+Vector2(.61,.39))
		for j in 340:
			if item.age<1.5:break
			frame_inside()
		await press("nearby")
		if not ok(not item.ready and Ore226.stage(g.saga,905)==3 and not g.saga.ready(),"too hot to quench"):return
		for j in 320:
			if item.ready:break
			frame_inside()
		if not ok(item.ready and item.part.mesh==item.blue,"visible change of colour"):return
		await view159("ore226-temper")
		await press("nearby")
		if not ok(Ore226.stage(g.saga,905)==4 and l.saga_site()==keys[3] and not g.saga.ready(),"bring the sample back by hand"):return
		await station151(keys[3])
	else:
		steer180(p)
		steer180(p+Vector2.LEFT*.74)
		await press("nearby")
		if not ok(item.mask==1 and not g.saga.ready() and Ore226.stage(g.saga,905)==2,"one heap of slag is not enough "+str([item.mask,l._pos()])):return
		steer180(p+Vector2.RIGHT*.74)
		if not ok(item.ready and item.mask==3 and item.chips[0].position.x>.28,"both heaps travel with the magnet"):return
		await view159("ore226-magnet")
		await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(905)==[12,"forge",clue],"forge outcome "+str([g.page,g.notice,l.nearest()])):return
	here=l._pos()
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing and l._pos().distance_to(here)<.2,"independent backing and physical evidence"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func share226(side:int):
	var keys:=Ore226.SITES
	if not ok(l.saga_site()=="market","the share is at market"):return
	await venue("market")
	if not space185(keys.slice(0,3)):return
	if not ok(l.sites[keys[0]].person.who=="Сиреневый" and l.saga_site()==keys[0],"meet Sirenevy in the trading hall"):return
	await station151(keys[1+side])
	if not ok(not Ore226.stage(g.saga) and not g.saga.ready(),"cannot distribute before reading the terms"):return
	await station151(keys[0])
	if not ok(Ore226.stage(g.saga)==1 and not g.saga.ready(),"choose raw ore or smelted metal"):return
	await station151(keys[1+side])
	if not failed.is_empty():return
	var key:String=keys[1+side]
	var p:Vector2=l.sites[key].pos
	for step in 2:
		var n:=2+2*side+step
		if not ok(Ore226.stage(g.saga)==n and l.saga_site()==key,"resume the correct half "+str([n,l.saga_site()])):return
		var item:Dictionary=l.sites[key]
		if side:
			var direction:=Vector2.RIGHT if step else Vector2.LEFT
			steer180(p-direction*.77)
			for j in 324:
				if absf(item.part.position.z)<.23:break
				frame_inside()
			await press("nearby")
			if not ok(not item.ready and Ore226.stage(g.saga)==n,"one cart per consignee"):return
			steer180(p+direction*.77)
			for j in 340:
				if item.ready:break
				frame_inside()
			if not ok(item.ready and absf(item.part.position.z)<.44,"meet the cart at the fork"):return
		else:
			steer180(p+Vector2(-.77,.18))
			await press("nearby")
			if not ok(not item.ready and Ore226.stage(g.saga)==n,"no cut at the wrong division"):return
			steer180(p+Vector2(.63*step,.11))
			if not ok(item.ready and absf(item.part.position.x-.54*step)<.03,"cut the ingot "+str([p,l._pos(),item.title])):return
		if step:await view159("ore226-rail" if side else "ore226-saw")
		await press("nearby")
		if not step:
			if not ok(Ore226.stage(g.saga)==n+1 and not g.saga.ready(),"half the ore still belongs to the miners"):return
			await portable67()
			if not failed.is_empty():return
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(904)==[12,"market",side],"cut or dispatch "+str([g.page,g.notice,l.nearest()])):return
	if g.saga.decision<0:
		await press("saga_close")
		await venue("exit")

func ore226(side:int):
	await pair226(side,side)

func pair226(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==12 and Ore226.live(g.saga),"begin in the mining town "+str([l.kind,l.region,g.saga.current(),g.page])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await slag226(clue)
		else:await share226(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no arithmetic quiz afterwards"):return
	var due:int=g.town.data.silver+g.saga.silver(226)
	var here:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==227 and g.town.data.silver==due and l._pos().distance_to(here)<.2,"manual payment at the last stop"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==227 and s.answers[226]==-1 and s.traces.get(226)==1-clue and Ore226.result(s,904)==side and Ore226.result(s,905)==clue,"keep the two shares, clue and help"):return
	if not ok(s.echo(227).begins_with(Ore226.AFTER[side]) and s.echo(227).ends_with(Ore226.SIGNS[clue]),"separate effects in journal"):return
	var keys:=Ore226.SITES
	await venue("exit")
	for room in ["forge","market"]:
		var i:=3 if room=="forge" else 0
		await venue(room)
		await station151(keys[i])
		var line:String=Ore226.SIGNS[clue] if i else Ore226.AFTER[side]
		if not ok(g.notice==line and not l.sites.has(keys[i+1]) and not l.sites.has(keys[i+2]) and g.town.data.silver==due and g.saga.paid==227,"one result on return "+g.notice):return
		steer180(l.sites[keys[i]].pos+Vector2(-.82,1.23))
		await view159("ore226-"+room+str(side))
		await venue("exit")
	if not ok(l.active and l.kind=="city" and l.region==12 and g.saga.current()==227 and not g.saga.ready() and w.travel_target==null,"walk back into the mining town"):return
	print("ORE226 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
