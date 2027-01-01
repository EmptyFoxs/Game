extends "vein227.gd"

const Tribute228=preload("res://saga/tribute228.gd")

func letter228(clue:int):
	var keys:=Tribute228.SITES
	var here:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(here)<.2 and not g.saga.ready(),"switch to the letter in place"):return
	if l.kind=="dungeon":
		fight_inside()
		await venue("exit")
	if not failed.is_empty() or not space185(keys.slice(3)):return
	if not ok(l.saga_site()==keys[3] and l.visitor!="Лаит" and l.sites[keys[3]].person.who=="Лаит","a single Lait at the writing desk "+str([l.saga_site(),l.visitor,l.sites[keys[3]].person.who])):return
	await station151(keys[4+clue])
	if not ok(not Tribute228.stage(g.saga,913),"no invisible letter"):return
	await station151(keys[3])
	if not ok(Tribute228.stage(g.saga,913)==1 and not g.saga.ready(),"take the corners, no credit for meeting alone"):return
	await station151(keys[4+clue])
	await portable67()
	if not failed.is_empty():return
	var k:String=keys[4+clue]
	if not ok(Tribute228.stage(g.saga,913)==2+2*clue and l.saga_site()==k,"selected work remains after transfer"):return
	var item:Dictionary=l.sites[k]
	var p:Vector2=item.pos
	if clue:
		await press("nearby")
		if not ok(Tribute228.stage(g.saga,913)==4 and not item.ready,"do not take soft wax"):return
		for j in 230:frame_inside()
		if not ok(Tribute228.stage(g.saga,913)==1 and not g.saga.ready(),"both imprints spoiled by long immersion"):return
		await press("nearby")
		for j in 135:
			if item.ready:break
			frame_inside()
		if not ok(item.ready and not item.tool.visible and l.nearest()==k,"red wax has cracked"):return
		await view159("tribute228-wax")
		await press("nearby")
	else:
		steer180(p+Vector2.LEFT*.91)
		await press("nearby")
		if not ok(Tribute228.stage(g.saga,913)==2 and not item.ready,"mismatched wax cannot restore the text"):return
		steer180(p+Vector2.UP*.85)
		steer180(p+Vector2(-.69,-.69))
		if not ok(item.ready and l.nearest()==k,"overlapping seals on the disc "+str([p,l._pos(),l.nearest()])):return
		await view159("tribute228-fold")
		await press("nearby")
		if not ok(Tribute228.stage(g.saga,913)==3 and not g.saga.ready() and l.saga_site()==keys[3],"return the letter to Lait"):return
		await station151(keys[3])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(913)==[12,"city",clue],"the request or seal "+str([g.page,g.notice,l.nearest()])):return
	here=l._pos()
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing and l._pos().distance_to(here)<.2,"independent support, still on the square"):return
	if not g.saga.ready():await press("saga_close")

func gift228(side:int):
	var keys:=Tribute228.SITES
	if not ok(l.kind=="city" and l.saga_site()=="dungeon","reach the envoy through the mine entrance "+l.saga_site()):return
	await venue("dungeon")
	if not failed.is_empty():return
	if not ok(l.under_city and Tribute228.room(l) and not l.sites.has("fit34_work") and not g.saga.ready(),"the envoy waits near the underground chest"):return
	if not space185(keys.slice(0,3)):return
	if not l.done("chest"):
		if not ok(l.saga_site()=="chest","open the chest first"):return
		await use130(keys[0])
		if not ok(not Tribute228.stage(g.saga),"no tribute from a closed chest"):return
		await use130("chest")
	if not ok(l.done("chest") and not g.saga.ready() and l.saga_site()==keys[0],"loot is not an answer"):return
	await use130(keys[1+side])
	if not ok(not Tribute228.stage(g.saga),"speak to the envoy before cutting cheese"):return
	await use130(keys[0])
	if not ok(Tribute228.stage(g.saga)==1 and not g.saga.ready(),"the envoy awaits a reply"):return
	await use130(keys[1+side])
	await portable67()
	if not failed.is_empty():return
	var k:String=keys[1+side]
	if not ok(l.done("chest") and Tribute228.stage(g.saga)==2+2*side and l.saga_site()==k,"tool and chest survive DR34"):return
	var item:Dictionary=l.sites[k]
	var p:Vector2=item.pos
	if side:
		steer180(p)
		for j in 115:frame_inside()
		await press("nearby")
		if not ok(not item.ready and not g.saga.ready(),"the cat will not come while the hero blocks the basket"):return
		steer180(p+Vector2(-.78,-.73))
		await view159("tribute228-cat")
		await use130(keys[0])
		steer180(l.sites[keys[0]].pos)
		for j in 110:frame_inside()
		if not ok(item.ready and is_zero_approx(item.tool.position.x),"the cat caught the mouse in the basket"):return
		await use130(k)
	else:
		steer180(p+Vector2.LEFT*.72)
		steer180(p)
		steer180(p+Vector2.RIGHT*.72)
		await press("nearby")
		if not ok(not item.ready and Tribute228.stage(g.saga)==2,"no shortcut across the cheese"):return
		steer180(p)
		for j in 13:
			var a:=PI*j/12.
			steer180(p+Vector2(-cos(a),sin(a))*.72)
		if not ok(item.ready and l.nearest()==k,"cut the cheese along the arc "+str([p,l._pos(),item.turn,l.nearest()])):return
		await view159("tribute228-cheese")
		await press("nearby")
		if not ok(Tribute228.stage(g.saga)==3 and not g.saga.ready() and l.saga_site()==keys[0],"carry the slice back to the envoy"):return
		await use130(keys[0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(912)==[12,"dungeon",side],"feed the guard or clear the way "+str([g.page,g.notice,l.nearest()])):return

func tribute228(side:int):
	await pair228(side,side)

func pair228(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==12 and Tribute228.live(g.saga),"start in Eldorado "+str([l.kind,l.region,g.saga.current(),g.page])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await letter228(clue)
		else:await gift228(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","the gift replaces the closed lift puzzle"):return
	var due:int=g.town.data.silver+g.saga.silver(228)
	var here:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==229 and g.town.data.silver==due and l._pos().distance_to(here)<.2,"one reward at the last physical goal "+str([g.page,g.saga.paid,g.saga.encounter()])):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==229 and g.saga.answers[228]==-1 and g.saga.traces.get(228)==1-clue and Tribute228.result(g.saga,912)==side and Tribute228.result(g.saga,913)==clue,"keep the tribute, letter and support separately"):return
	if not ok(g.saga.echo(229).contains(Tribute228.AFTER[side]) and g.saga.echo(229).contains(Tribute228.SIGNS[clue]),"the journal shows both results "+g.saga.echo(229)):return
	if l.kind=="dungeon":await venue("exit")
	await venue("dungeon")
	if not ok(l.done("chest") and Tribute228.room(l),"no second tribute"):return
	await use130(Tribute228.SITES[0])
	var balance:int=g.town.data.silver
	await use130(Tribute228.SITES[0])
	if not ok(g.notice==Tribute228.AFTER[side] and g.town.data.silver==balance and g.saga.paid==229,"the envoy remembers "+g.notice):return
	await view159("tribute228-envoy"+str(side))
	await venue("exit")
	balance=g.town.data.silver
	await station151(Tribute228.SITES[3])
	if not ok(g.notice==Tribute228.SIGNS[clue] and l.sites.has(Tribute228.SITES[4+clue]) and not l.sites.has(Tribute228.SITES[5-clue]) and g.town.data.silver==balance and g.saga.paid==229,"the document remains in the square "+g.notice):return
	await view159("tribute228-lait"+str(clue))
	if not ok(l.active and l.kind=="city" and l.region==12 and g.saga.current()==229 and not g.saga.ready(),"continue to the distributor without teleportation"):return
	print("TRIBUTE228 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
