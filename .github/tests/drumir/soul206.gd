extends "cross206.gd"

const Soul206=preload("res://saga/soul206.gd")

func pier204(side:int):
	await super.pier204(side)
	if failed.is_empty():await soul206(side)

func register206(side:int):
	var keys:=Soul206.SITES
	if g.page!="saga":await menu_action("guide_saga")
	var floor_pos:Vector2=l._pos()
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and floor_pos.distance_to(l._pos())<.2,"inspect reverse without transport"):return
	if not l.done("secret"):
		if not ok(l.saga_site()=="secret","grille before ledger"):return
		await use130(keys[3])
		if not ok(not Soul206.stage(g.saga,825),"no page before opening the grille"):return
		await use130("secret")
	if not ok(l.done("secret") and not g.saga.ready() and l.saga_site()==keys[3],"grille alone cannot restore a name"):return
	await use130(keys[3])
	await use130(keys[3])
	if not ok(Soul206.stage(g.saga,825)==1 and l.saga_site()==keys[1],"same half twice cannot form a name"):return
	if side:
		for n in [3,4,5]:
			await use130(keys[0])
			if not ok(Soul206.stage(g.saga,825)==n,"family, squad, city"):return
	else:
		await use130(keys[1])
		if not ok(Soul206.stage(g.saga,825)==2,"match two edges"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Soul206.stage(g.saga,825)==(5 if side else 2) and l.done("secret") and l.saga_site()==keys[3],"resume at ledger with pieces or scale"):return
	await use130(keys[3])
	if not ok(g.page=="saga" and g.saga.ready() and Soul206.result(g.saga,825)==side and not Soul206.stage(g.saga,825),"ledger restored"):return
	floor_pos=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and floor_pos.distance_to(l._pos())<.2,"decision at the ledger"):return
	if not g.saga.ready():await press("saga_close")

func scales206(side:int):
	var keys:=Soul206.SITES
	if not l.done("chest"):
		if not ok(l.saga_site()=="chest","recover old tag first"):return
		await use130(keys[0])
		if not ok(not Soul206.stage(g.saga),"scale without tag"):return
		await use130("chest")
	if not ok(l.done("chest") and not g.saga.ready() and l.saga_site()==keys[0],"loot alone cannot measure the stone"):return
	await use130(keys[0])
	if side:
		await use130(keys[2])
		if not ok(Soul206.stage(g.saga)==5,"change from weights to mould"):return
	else:
		if Soul206.result(g.saga,825)!=0:await use130(keys[1])
		if not ok(Soul206.stage(g.saga)==2 and not g.saga.ready(),"five of seven"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.done("chest") and Soul206.stage(g.saga)==(5 if side else 2),"restore wax or weights after transfer"):return
	if side:
		var kiln:Dictionary=l.sites[keys[2]]
		if not ok(l.nearest()==keys[2] and not kiln.aligned,"freshly restored wax is still hot"):return
		await press("nearby")
		if not ok(Soul206.stage(g.saga)==5 and not g.saga.ready(),"no instant impression"):return
		for step in 190:
			if kiln.aligned:break
			frame_inside()
		if not ok(kiln.aligned and kiln.ring.visible and kiln.ring.position.y<1.,"ring touches the rim"):return
		await view159("soul206-wax")
		await press("nearby")
		if not ok(Soul206.stage(g.saga)==6 and not kiln.ring.visible,"take the impression"):return
	else:
		await use130(keys[1])
		await use130(keys[1])
		if not ok(Soul206.stage(g.saga)==4 and not g.saga.ready(),"overload prevents reading"):return
		await use130(keys[0])
		if not ok(Soul206.stage(g.saga)==3 and l.saga_site()==keys[0],"remove one weight by hand"):return
		await view159("soul206-balanced")
	await use130(keys[0])
	if not ok(g.page=="saga" and g.saga.ready() and Soul206.result(g.saga,824)==side and not Soul206.stage(g.saga),"discover capacity"):return

func soul206(side:int):
	if not ok(l.active and l.kind=="city" and l.region==30 and Soul206.live(g.saga) and l.saga_site()=="dungeon","enter the Citadel in person"):return
	await venue("dungeon")
	if not failed.is_empty():return
	if not ok(l.under_city and Soul206.room(l) and l.sites.has_all(Soul206.SITES) and not l.sites.has("fit34_work"),"first floor workstations "+str(l.sites.keys())):return
	for trace in [bool(side),not bool(side)]:
		if trace:await register206(side)
		else:await scales206(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","report the count instead of arranging runes"):return
	var spot:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(206)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==207 and g.town.data.silver==due and l._pos().distance_to(spot)<.2,"one payment on the first floor"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==207 and g.saga.traces.get(206)==1-side and Soul206.result(g.saga,824)==side and Soul206.result(g.saga,825)==side,"preserve two records"):return
	await venue("exit")
	await venue("dungeon")
	if not ok(l.done("secret") and l.done("chest") and l.sites.has_all(Soul206.SITES),"both records visible on return"):return
	for j in [0,3]:
		await use130(Soul206.SITES[j])
		if not ok(g.notice==(Soul206.SIGNS[side] if j else Soul206.AFTER[side]) and g.town.data.silver==due,"inspect without second reward "+g.notice):return
		await view159("soul206-return%d-%d"%[side,j])
	await venue("exit")
	if not ok(l.kind=="city" and l.region==30 and g.saga.current()==207 and not g.saga.ready(),"continue to the Archangel in the Citadel"):return
	print("SOUL206 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
