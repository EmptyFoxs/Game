extends "eyes215.gd"

const Pick216=preload("res://saga/pick216.gd")

func smith216(clue:int):
	var keys:=Pick216.SITES
	var here:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(here)<.2 and not g.saga.ready(),"no transfer to the forge"):return
	if l.kind=="dungeon":await venue("exit")
	if not ok(l.kind=="city" and l.saga_site()=="forge","go to the workshop "+l.saga_site()):return
	await venue("forge")
	if not ok(l.kind=="forge" and l.sites.has_all(keys.slice(3)) and not l.sites.has("fit34_work") and not g.saga.ready(),"forge tools "+str(l.sites.keys())):return
	await station151(keys[3])
	if not ok(not Pick216.stage(g.saga,865),"empty anvil cannot test chaos"):return
	await station151(keys[4+clue])
	if not ok(Pick216.stage(g.saga,865)==(4 if clue else 1) and not g.saga.ready(),"leather or ore"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Pick216.stage(g.saga,865)==(4 if clue else 1) and l.saga_site()==keys[3],"resume at the forge"):return
	var a:Dictionary=l.sites[keys[3]]
	var p:Vector2=a.pos
	if clue:
		steer180(p+Vector2(-.79,.92))
		for j in 230:
			if absf(a.tool.position.x)>.38:break
			frame_inside()
		await press("nearby")
		if not ok(Pick216.stage(g.saga,865)==4 and not g.saga.ready(),"missing the vein leaves the rock intact"):return
		for j in 230:
			if a.ready:break
			frame_inside()
		if not ok(a.ready and absf(a.tool.position.x)<.18,"chisel over the seam"):return
		await view159("pick216-chisel")
		await press("nearby")
	else:
		await station151(keys[3])
		if not ok(Pick216.stage(g.saga,865)==2,"fit sleeve"):return
		steer180(p+Vector2.RIGHT*.5)
		await press("nearby")
		if not ok(Pick216.stage(g.saga,865)==2 and not g.saga.ready(),"cannot close the second hook first"):return
		steer180(p+Vector2.LEFT*.5)
		await press("nearby")
		if not ok(Pick216.stage(g.saga,865)==3,"first hook caught "+str([p,l._pos(),l.nearest()])):return
		await press("nearby")
		if not ok(Pick216.stage(g.saga,865)==3 and not g.saga.ready(),"a second tap on the same hook cannot tighten the sleeve"):return
		steer180(p+Vector2.RIGHT*.5)
		await view159("pick216-clasp")
		await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(865)==[8,"forge",clue],"smith's result "+str([g.page,g.notice,l._pos(),l.nearest()])):return
	here=l._pos()
	await press("saga_care" if clue else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-clue and l._pos().distance_to(here)<.2,"independent support"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func mining216(side:int):
	var keys:=Pick216.SITES
	if not ok(l.kind=="city" and l.saga_site()=="dungeon","walk to the mine "+l.saga_site()):return
	await venue("dungeon")
	if not failed.is_empty():return
	if not ok(l.under_city and Pick216.room(l) and l.sites.has_all(keys.slice(0,3)) and not l.sites.has("fit34_work") and not g.saga.ready(),"shaft anchors "+str(l.sites.keys())):return
	if not l.done("secret"):
		if not ok(l.saga_site()=="secret","first floor grille"):return
		await use130(keys[0])
		if not ok(not Pick216.stage(g.saga) and not g.saga.ready(),"no planting through the grille"):return
		await use130("secret")
	if not ok(l.done("secret") and not g.saga.ready() and l.saga_site()==keys[0],"the open grille doesn't free the pick "+str([g.page,g.notice,l.saga_site()])):return
	await use130(keys[1+side])
	if not ok(not Pick216.stage(g.saga),"plant the seed before taking a tool"):return
	await use130(keys[0])
	if not ok(Pick216.stage(g.saga)==1 and not g.saga.ready(),"plant at the handle"):return
	await use130(keys[1+side])
	if not ok(Pick216.stage(g.saga)==(4 if side else 2),"return with rope or water"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.done("secret") and Pick216.stage(g.saga)==(4 if side else 2) and l.saga_site()==keys[0],"keep grille and tool after import "+str([l.done("secret"),Pick216.stage(g.saga),l.saga_site()])):return
	await use130(keys[0])
	if not ok(Pick216.stage(g.saga)==(5 if side else 3) and not g.saga.ready(),"water the root or tie the rope"):return
	if side:
		await use130(keys[2])
		var drum:Dictionary=l.sites[keys[2]]
		var p:Vector2=drum.pos
		steer180(p+Vector2.RIGHT*.61)
		steer180(p+Vector2.LEFT*.61)
		steer180(p+Vector2.RIGHT*.61)
		await press("nearby")
		if not ok(not drum.ready and not g.saga.ready(),"walking across the hub cannot winch the pick"):return
		for j in range(1,17):
			steer180(p+Vector2.from_angle(j*TAU/16.)*.61)
			if j==8:
				if not ok(not drum.ready and absf(drum.turn)>2.3,"half turn "+str([p,l._pos(),drum.turn])):return
				await view159("pick216-drum")
		if not ok(drum.ready and not g.saga.ready(),"finish one winding before braking "+str([p,l._pos(),drum.turn])):return
		await press("nearby")
	else:
		var root_pick:Dictionary=l.sites[keys[0]]
		await press("nearby")
		if not ok(not root_pick.ready and not g.saga.ready(),"root has not lifted the handle yet"):return
		for j in 245:
			if root_pick.ready:break
			frame_inside()
		if not ok(root_pick.ready and root_pick.tool.position.y>.57,"root lifts the handle"):return
		await view159("pick216-root")
		await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(864)==[8,"dungeon",side],"free the pick "+str([g.page,g.notice,l._pos(),l.nearest()])):return

func pick216(side:int):
	await pair216(side,side)

func pair216(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==8 and Pick216.live(g.saga),"start above the mine "+str([l.kind,l.region,g.saga.current(),g.page])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await smith216(clue)
		else:await mining216(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","physical solution before the story"):return
	var due:int=g.town.data.silver+g.saga.silver(216)
	var here:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==217 and g.town.data.silver==due and l._pos().distance_to(here)<.2,"one payment on site"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==217 and g.saga.answers[216]==-1 and g.saga.traces.get(216)==1-clue and Pick216.result(g.saga,864)==side and Pick216.result(g.saga,865)==clue,"both results and support survive DR34"):return
	await venue("exit")
	await venue("dungeon")
	if not ok(l.done("secret") and Pick216.room(l),"no second grille"):return
	if not ok(g.saga.echo(217)==Pick216.AFTER[side]+" "+Pick216.SIGNS[clue],"both outcomes in the journal"):return
	# The route can award silver for fresh guards. Compare at the object after combat.
	await use130(Pick216.SITES[0])
	if not ok(g.saga.paid==217 and g.notice==Pick216.AFTER[side],"no new contract on return"):return
	var balance:int=g.town.data.silver
	await use130(Pick216.SITES[0])
	if not ok(g.notice==Pick216.AFTER[side] and not l.sites[Pick216.SITES[0]].tool.visible and l.sites[Pick216.SITES[2]].tool.visible==bool(side) and g.town.data.silver==balance and g.saga.paid==217,"shaft remains open "+g.notice):return
	await view159("pick216-after"+str(side))
	await venue("exit")
	await venue("forge")
	balance=g.town.data.silver
	await station151(Pick216.SITES[3])
	if not ok(g.notice==Pick216.SIGNS[clue] and g.town.data.silver==balance and g.saga.paid==217,"no duplicate payment "+g.notice):return
	await view159("pick216-forge"+str(clue))
	await venue("exit")
	if not ok(l.active and l.kind=="city" and l.region==8 and g.saga.current()==217 and not g.saga.ready(),"leave on foot"):return
	print("PICK216 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
