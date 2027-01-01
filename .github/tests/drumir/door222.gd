extends "jean221.gd"

const Door222=preload("res://saga/door222.gd")

func line222(clue:int):
	var keys:=Door222.SITES
	var here:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(here)<.2 and not g.saga.ready(),"no transfer to the queue"):return
	if l.kind=="dungeon":await venue("exit")
	if not ok(l.kind=="city" and l.saga_site()==keys[3] and l.sites.has_all(keys.slice(3)),"find Lilac in the street "+str([l.saga_site(),l.sites.keys()])):return
	if not ok(not l.sites.has("companion") or l.visitor!="Сиреневый","only one guide at the door"):return
	await station151(keys[4+clue])
	if not ok(not Door222.stage(g.saga,889),"identify the hinge first"):return
	await station151(keys[3])
	if not ok(Door222.stage(g.saga,889)==1 and not g.saga.ready(),"meeting alone does not open a queue"):return
	await station151(keys[4+clue])
	await portable67()
	if not failed.is_empty():return
	if not ok(Door222.stage(g.saga,889)==(4 if clue else 2) and l.saga_site()==keys[4+clue],"keep rail or stove after import"):return
	var a:Dictionary=l.sites[keys[4+clue]]
	var p:Vector2=a.pos
	await press("nearby")
	if not ok(not g.saga.ready() and not a.ready,"pressing again cannot clear the line or heat wax"):return
	if clue:
		for j in 100:
			if a.ready:break
			frame_inside()
		if not ok(a.ready and a.tool.position.y>.35,"soft wax can take the seal"):return
		await view159("door222-wax")
		await press("nearby")
	else:
		for j in 80:frame_inside()
		if not ok(Door222.stage(g.saga,889)==2,"cannot pass through the hero"):return
		await view159("door222-line")
		await station151(keys[3])
		for j in 75:frame_inside()
		if not ok(Door222.stage(g.saga,889)==3 and not g.saga.ready(),"let the first messenger through "+str([p,l._pos()])):return
		await station151(keys[4])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(889)==[34,"city",clue],"witness in the square "+str([g.page,g.notice,l._pos(),l.nearest()])):return
	here=l._pos()
	await press("saga_care" if clue else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-clue and l._pos().distance_to(here)<.2,"independent support"):return
	if not g.saga.ready():await press("saga_close")

func stairs222(side:int):
	var keys:=Door222.SITES
	if not ok(l.kind=="city" and l.saga_site()=="dungeon","walk to the service stairs "+l.saga_site()):return
	await venue("dungeon")
	if not failed.is_empty():return
	if not ok(l.under_city and Door222.room(l) and l.sites.has_all(keys.slice(0,3)) and not l.sites.has("fit34_work") and not g.saga.ready(),"stairs anchors "+str(l.sites.keys())):return
	if not l.done("secret"):
		if not ok(l.saga_site()=="secret","grille before the stairs"):return
		await use130(keys[0])
		if not ok(not Door222.stage(g.saga) and not g.saga.ready(),"no access through the grille"):return
		await use130("secret")
	if not ok(l.done("secret") and not g.saga.ready() and l.saga_site()==keys[0],"grille is only access "+str([g.page,g.notice,l.saga_site()])):return
	await use130(keys[1+side])
	if not ok(not Door222.stage(g.saga),"inspect the staircase before taking a tool"):return
	await use130(keys[0])
	if not ok(Door222.stage(g.saga)==1 and not g.saga.ready(),"inspect the staircase"):return
	await use130(keys[1+side])
	if not ok(Door222.stage(g.saga)==(5 if side else 2),"attach counterweight or take punch"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.done("secret") and Door222.stage(g.saga)==(5 if side else 2) and l.saga_site()==keys[0],"keep grille and tool after import"):return
	await use130(keys[0])
	var stair:Dictionary=l.sites[keys[0]]
	if side:
		if not ok(not stair.ready and not g.saga.ready(),"weight starts below the notch"):return
		for j in 245:
			if stair.ready:break
			frame_inside()
		if not ok(stair.ready and stair.tool.position.y>.91,"weight reaches the brass marker"):return
		await view159("door222-hook")
		await press("nearby")
	else:
		var p:Vector2=stair.pos
		steer180(p)
		await press("nearby")
		if not ok(Door222.stage(g.saga)==2,"neither pin at centre"):return
		steer180(p+Vector2.LEFT*.5)
		await press("nearby")
		if not ok(Door222.stage(g.saga)==3,"first hinge "+str([p,l._pos(),l.nearest()])):return
		await press("nearby")
		if not ok(Door222.stage(g.saga)==3 and not g.saga.ready(),"same pin cannot release both feet"):return
		await portable67()
		if not failed.is_empty() or not ok(Door222.stage(g.saga)==3,"left hinge remains open after import"):return
		steer180(p+Vector2.RIGHT*.5)
		await view159("door222-pin")
		await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(888)==[34,"dungeon",side],"lower stairs "+str([g.page,g.notice,l._pos(),l.nearest()])):return

func door222(side:int):
	await pair222(side,side)

func pair222(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==34 and Door222.live(g.saga),"start above the service stairs "+str([l.kind,l.region,g.saga.current(),g.page])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await line222(clue)
		else:await stairs222(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","physical solution before the story"):return
	var due:int=g.town.data.silver+g.saga.silver(222)
	var here:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.passed and g.saga.encounter()[0]=="deed" and g.town.data.silver<due,"deed remains independent"):return
	await press("saga_pick"+str(1-side))
	if not ok(g.saga.receipt and g.saga.paid==223 and g.town.data.silver==due and l._pos().distance_to(here)<.2,"one payment on site"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==223 and g.saga.answers[222]==-1 and g.saga.deeds.get(222)==1-side and g.saga.traces.get(222)==1-clue and Door222.result(g.saga,888)==side and Door222.result(g.saga,889)==clue,"both results and support survive DR34"):return
	if not ok(g.saga.echo(223).ends_with(Door222.SIGNS[clue]) and (g.saga.witness.history.has(890) or g.saga.echo(223).begins_with(Door222.AFTER[side])),"effects in the journal"):return
	if l.kind=="dungeon":await venue("exit")
	await venue("dungeon")
	if not ok(l.done("secret") and Door222.room(l),"no second grille"):return
	await use130(Door222.SITES[0])
	if not ok(g.saga.paid==223 and g.notice==Door222.AFTER[side],"no new contract on return"):return
	var balance:int=g.town.data.silver
	await use130(Door222.SITES[0])
	if not ok(g.notice==Door222.AFTER[side] and not l.sites[Door222.SITES[0]].tool.visible and g.town.data.silver==balance and g.saga.paid==223,"stairs remain open "+g.notice):return
	await view159("door222-after"+str(side))
	await venue("exit")
	balance=g.town.data.silver
	await station151(Door222.SITES[3])
	if not ok(g.notice==Door222.SIGNS[clue] and l.sites.has(Door222.SITES[4+clue]) and not l.sites.has(Door222.SITES[5-clue]) and g.town.data.silver==balance and g.saga.paid==223,"no duplicate payment "+g.notice):return
	await view159("door222-street"+str(clue))
	if not ok(l.active and l.kind=="city" and l.region==34 and g.saga.current()==223 and not g.saga.ready(),"leave on foot"):return
	print("DOOR222 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
