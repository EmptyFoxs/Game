extends "cloak172.gd"

const Dive173=preload("res://saga/rescue173.gd")

func cloak172(side:int):
	await super.cloak172(side)
	if failed.is_empty():await rescue173(side)

func third173(side:int):
	var keys:=Dive173.SITES
	var tool:String=keys[1+side]
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not l.done("secret"):
		if not ok(l.saga_site()=="secret","find the grille in the same hall"):return
		await use130("secret")
	if not ok(g.saga.tracing and l.done("secret") and not g.saga.ready() and not g.saga.witness.history.has(693),"the grille alone earns no testimony"):return
	await use130(tool)
	await portable67()
	if not failed.is_empty():return
	var n:=4 if side else 1
	if not ok(l.near(tool) and l.done("secret") and Dive173.stage(g.saga,693)==n,"recover the unfinished tool"):return
	await use130(keys[0])
	if not ok(not g.saga.ready() and Dive173.stage(g.saga,693)==n,"wrong angle or width cannot finish"):return
	var target:=5 if side else Dive173.gap(g.saga)
	for j in range(n,target):await use130(tool)
	if not ok(l.saga_site()==keys[0] and Dive173.stage(g.saga,693)==target,"return to the water with the adjusted tool"):return
	await use130(keys[0])
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(693)==[21,"dungeon",side] and not g.saga.witness.progress.has(693),"third hand "+g.notice):return
	var p:Vector2=l._pos()
	var cash:int=g.town.data.silver
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and g.saga.paid==173 and g.town.data.silver==cash and p.distance_to(l._pos())<.22,"testimony remains independent"):return
	if not g.saga.ready():await press("saga_close")

func haul173(side:int):
	var keys:=Dive173.SITES
	if not ok(l.saga_site()==keys[0] and not g.saga.tracing,"find the wings by the water "+l.saga_site()):return
	await use130(keys[side])
	if not failed.is_empty():return
	var n:=3 if side else 1
	if not ok(Dive173.stage(g.saga)==n and not g.saga.ready(),"prepare the rescue "+g.notice):return
	await view159("rescue173-start-"+str(side))
	await press("nearby")
	if not ok(Dive173.stage(g.saga)==n and not g.saga.ready(),"no lift by tapping twice immediately"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.near(keys[side]) and Dive173.stage(g.saga)==n,"recover by the same station"):return
	if side:
		var pump:Dictionary=l.sites[keys[1]]
		for j in 500:
			if pump.air>1.4 and pump.air<2.:break
			frame_inside()
		if not ok(pump.title.begins_with("Запереть") and pump.air<2. and l.nearest()==keys[1],"crystal gives an earlier opening "+str([pump.title,pump.air,l.nearest()])):return
		await view159("rescue173-valve")
		await press("nearby")
	else:
		if not ok(l.saga_site()==keys[2] and l._pos().distance_to(l.sites[keys[0]].pos)<Dive173.reach(g.saga),"begin pulling at the pool"):return
		await use130(keys[2])
		if not ok(l._pos().distance_to(l.sites[keys[0]].pos)>=Dive173.reach(g.saga),"move far enough to tighten the rope"):return
	if not ok(Dive173.stage(g.saga)==n+1 and not g.saga.ready() and l.saga_site()==keys[0],"prepared lift still needs hands "+str([Dive173.stage(g.saga),g.notice])):return
	await view159("rescue173-"+str(side))
	await use130(keys[0])
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(692)==[21,"dungeon",side] and not g.saga.witness.progress.has(692),"rescue at pool "+g.notice):return

func rescue173(side:int):
	if not ok(l.active and l.kind=="city" and l.region==21 and g.saga.current()==173 and not g.saga.ready() and l.saga_site()=="dungeon","call below the pier "+l.saga_site()):return
	await venue("dungeon")
	if not failed.is_empty():return
	if not ok(Dive173.in_room(l) and l.under_city and not g.saga.ready() and l.sites.has_all(Dive173.SITES),"through the town entrance "+str(l.sites.keys())):return
	var positions:={}
	for k in Dive173.SITES:
		var p:Vector2=l.sites[k].pos
		if not ok(l.valid(p,.42) and not l.nav.plan(l._pos(),p).is_empty(),"reach "+k):return
		for other in l.sites:
			if other!=k and not ok(p.distance_to(l.sites[other].pos)>=1.85,"separate tools "+k+" "+other):return
		positions[k]=p
	for trace in [bool(side),not bool(side)]:
		if trace:await third173(side)
		else:await haul173(side)
		if not failed.is_empty():return
		for k in Dive173.SITES:
			if not ok(l.sites.has(k) and l.sites[k].pos.distance_to(positions[k])<.01,"stable station "+k):return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","physical rescue ends in person"):return
	var p:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(173)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==174 and g.town.data.silver==due and l._pos().distance_to(p)<.2,"single reward at the same spot"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(l.done("secret") and g.saga.current()==174 and g.saga.witness.history.get(692)==[21,"dungeon",side] and g.saga.witness.history.get(693)==[21,"dungeon",side],"both choices survive DR34"):return
	for j in [0,1]:
		await use130(Dive173.SITES[j])
		if not j:await view159("rescue173-return-"+str(side))
		if not ok(g.notice==(Dive173.AFTER[side] if not j else Dive173.SIGNS[side]) and g.town.data.silver==due,"revisit without a second reward "+g.notice):return
	await venue("exit")
	if not ok(l.active and l.kind=="city" and l.region==21 and l.near("dungeon") and g.saga.current()==174 and not g.saga.ready(),"return through same city gate"):return
	print("RESCUE173 ",side," ",taps," taps ",reloads," DR34 ",underground," attacks")
