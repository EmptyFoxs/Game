extends "seraph207.gd"

const Ember208=preload("res://saga/ember208.gd")

func seraph207(side:int):
	await super.seraph207(side)
	if failed.is_empty():await ember208(side)

func leave208():
	# Walk back through the first hall. A trap or a roaming enemy can
	# interrupt a single long command starting at the writing board.
	if l.kind=="dungeon":await use130(Soul206.SITES[1])
	await venue("exit")

func charcoal208(side:int):
	var keys:=Ember208.SITES
	if g.page!="saga":await menu_action("guide_saga")
	var feet:Vector2=l._pos()
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and feet.distance_to(l._pos())<.2,"start the charcoal trace in place"):return
	if l.kind=="castle":await leave208()
	if not ok(l.kind=="city" and l.saga_site()=="dungeon","head to the first floor"):return
	await venue("dungeon")
	if not failed.is_empty():return
	if not ok(Ember208.room(l) and l.under_city and l.sites.has_all(keys.slice(3)) and l.sites.has_all(Soul206.SITES),"old ledger and new charcoal tools "+str(l.sites.keys())):return
	if not l.done("chest"):
		await use130(keys[3])
		if not ok(not Ember208.stage(g.saga,833) and l.saga_site()=="chest","no charcoal without real loot"):return
		await use130("chest")
	if not ok(l.done("chest") and not g.saga.ready() and l.saga_site()==keys[3],"an opened chest alone is insufficient"):return
	await use130(keys[4])
	if not ok(not Ember208.stage(g.saga,833),"no transfer with an empty hand"):return
	await use130(keys[3])
	if not ok(Ember208.stage(g.saga,833)==1,"take charcoal from box"):return
	await use130(keys[5 if side else 4])
	await portable67()
	if not failed.is_empty():return
	if not ok(l.done("chest") and Ember208.stage(g.saga,833)==2+side and l.saga_site()==keys[4],"resume with soot or paper"):return
	if side:
		await use130(keys[4])
		if not ok(Ember208.stage(g.saga,833)==4 and not g.saga.ready(),"reversed text needs a mirror"):return
	await view159("ember208-copy"+str(side))
	await use130(keys[5 if side else 4])
	if not ok(g.page=="saga" and g.saga.ready() and Ember208.result(g.saga,833)==side and not Ember208.stage(g.saga,833),"name or order "+g.notice):return
	feet=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and feet.distance_to(l._pos())<.2,"recipient independent of recovered text"):return
	if not g.saga.ready():
		await press("saga_close")
		await leave208()

func rescue208(side:int):
	var keys:=Ember208.SITES
	if not ok(l.kind=="city" and l.saga_site()=="castle","take the castle door"):return
	await venue("castle")
	if not ok(l.kind=="castle" and l.sites.has_all(keys.slice(0,3)) and not g.saga.ready() and not l.sites.has("fit34_work"),"castle entry alone cannot rescue the list"):return
	await station151(keys[0])
	if not ok(not Ember208.stage(g.saga) and not g.saga.ready(),"bare hands cannot enter the fire"):return
	var center:Vector2=l.sites[keys[0]].pos
	if side:
		await station151(keys[2])
		await station151(keys[0])
		if not ok(Ember208.stage(g.saga)==5,"do not grip at high flame"):return
		await portable67()
		if not failed.is_empty():return
		var fire:Dictionary=l.sites[keys[0]]
		if not ok(not fire.low and Ember208.stage(g.saga)==5,"tongs saved without freezing time"):return
		for step in 200:
			if fire.low:break
			frame_inside()
		if not ok(fire.low and fire.flame.scale.y<.32 and l.nearest()==keys[0],"flame dips "+str(l._pos())):return
		await view159("ember208-grip")
		await press("nearby")
		if not ok(Ember208.stage(g.saga)==6,"grip brass edge"):return
		await pull182(center+Vector2(1.9,.38))
		if not ok(Ember208.stage(g.saga)==5,"crooked pull drops list"):return
		await pull182(center+Vector2(.0,.64))
		for step in 200:
			if fire.low:break
			frame_inside()
		await press("nearby")
		if not ok(Ember208.stage(g.saga)==6,"grip again"):return
		await pull182(center+Vector2(.0,1.92))
		if not ok(Ember208.stage(g.saga)==7 and not g.saga.ready() and fire.sheet.position.y<.2,"pull onto sand "+str(l._pos())):return
		await view159("ember208-pull")
	else:
		await station151(keys[1])
		if not ok(Ember208.stage(g.saga)==1,"wet the felt"):return
		await pull182(center+Ember208.VALVES[0])
		if not ok(Ember208.stage(g.saga)==2,"close west vent "+str(l._pos())):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Ember208.stage(g.saga)==2 and not g.saga.ready(),"left valve survives DR34"):return
		await station151(keys[0])
		if not ok(Ember208.stage(g.saga)==2,"one vent still open"):return
		await pull182(center+Ember208.VALVES[1])
		if not ok(Ember208.stage(g.saga)==4 and not l.sites[keys[0]].flame.visible,"two vents shut by foot"):return
		await view159("ember208-felt")
	await station151(keys[0])
	if not ok(g.page=="saga" and g.saga.ready() and Ember208.result(g.saga,832)==side and not Ember208.stage(g.saga),"secure sheet "+g.notice):return

func ember208(side:int):
	if not ok(l.active and l.kind=="city" and l.region==30 and Ember208.live(g.saga),"start at the Citadel "+str([l.kind,l.region,g.saga.current(),g.page])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await charcoal208(side)
		else:await rescue208(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","report with no additional arena"):return
	var due:int=g.town.data.silver+g.saga.silver(208)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==209 and g.town.data.silver==due and l._pos().distance_to(feet)<.2,"one payment for the saved list "+str(g.saga.encounter())):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.echo(209)==Ember208.AFTER[side]+" "+Ember208.SIGNS[side],"journal remembers methods"):return
	if not ok(g.saga.current()==209 and g.saga.traces.get(208)==1-side and Ember208.result(g.saga,832)==side and Ember208.result(g.saga,833)==side,"two records survive transfer"):return
	await leave208()
	await venue("castle")
	var balance:int=g.town.data.silver
	await station151(Ember208.SITES[0])
	if not ok(g.notice==Ember208.AFTER[side] and g.town.data.silver==balance and g.saga.paid==209,"return to remains of fire "+g.notice):return
	await view159("ember208-list"+str(side))
	await leave208()
	await venue("dungeon")
	await use130(Ember208.SITES[5 if side else 4])
	balance=g.town.data.silver
	await use130(Ember208.SITES[5 if side else 4])
	if not ok(g.notice==Ember208.SIGNS[side] and g.town.data.silver==balance and g.saga.paid==209 and l.done("chest"),"return to original inscription "+g.notice):return
	await view159("ember208-inscription"+str(side))
	await leave208()
	if not ok(l.kind=="city" and l.region==30 and not g.saga.ready(),"leave the Citadel ready for 209"):return
	print("EMBER208 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
