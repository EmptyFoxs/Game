extends "road164.gd"

const Ward164=preload("res://saga/ward164.gd")

func route164(side:int):
	await super.route164(side)
	if failed.is_empty():await admit164(side)

func admit164(side:int):
	if side:
		await venue("citizen2")
		await press("life_back")
	await venue("companion")
	await press("talk34_read" if side else "talk34_private")
	if not ok(g.page=="saga" and g.saga.accounts.told.get(164)==side and not g.saga.ready() and l.saga_site()=="house","open infirmary on foot "+l.saga_site()):return
	await press("saga_close")
	await venue("house")
	if not ok(l.kind=="house" and l.sites.has_all(Ward164.SITES) and not g.saga.ready(),"real sickroom"):return
	for key in Ward164.SITES:
		var p:Vector2=l.sites[key].pos
		if not ok(l.valid(p,.42) and not l.nav.plan(l.data.start,p).is_empty(),"bed or table reachable "+key):return
	var first:=2 if side else 0
	await station151(Ward164.SITES[first])
	var progress:=Ward164.stage(g.saga)
	if not ok(progress==(6 if side else 2) and not g.saga.ready(),"commit supply or stretcher "+g.notice):return
	await portable67()
	if not ok(Ward164.stage(g.saga)==progress and l.near(Ward164.SITES[first]),"resume at the right bed"):return
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l.kind=="house" and not g.saga.ready() and l.sites[Ward164.SITES[0]].job==657,"switch to guards inside the same room"):return
	var order:=[2,0,1] if side else [1,0,2]
	await station151(Ward164.SITES[order[0]])
	await portable67()
	if not ok(g.saga.witness.progress.has(657) and Ward164.stage(g.saga)==progress,"independent tasks in same room"):return
	await station151(Ward164.SITES[order[1]])
	if not ok(not g.saga.ready() and not g.saga.witness.history.has(657),"no credit before the second guard or stitching"):return
	await station151(Ward164.SITES[order[2]])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(657)==[16,"house",side],"resolve flags "+g.notice):return
	for cmd in ["saga_care" if side else "saga_watch","saga_close"]:await press(cmd)
	if not ok(g.saga.paid==164 and not g.saga.ready() and Ward164.stage(g.saga)==progress and l.sites[Ward164.SITES[0]].job==656,"return to the wounded"):return
	await station151(Ward164.SITES[0 if side else 1])
	if not ok(Ward164.stage(g.saga)==progress and not g.saga.ready(),"no bandage left or no other handle"):return
	await station151(Ward164.SITES[1 if side else 2])
	await view159("ward164-"+str(side))
	await station151(Ward164.SITES[0 if side else 1])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(656)==[16,"house",side],"both patients assisted "+g.notice):return
	var point:Vector2=l._pos()
	for cmd in ["saga_pick0","saga_next","saga_close"]:await press(cmd)
	if not ok(g.saga.current()==165 and g.saga.paid==165 and l.kind=="house" and l._pos().distance_to(point)<.22,"no automatic travel to temple"):return
	await portable67()
	await station151(Ward164.SITES[2])
	if not ok(g.saga.echo(165)==g.notice and g.saga.paid==165,"guard and patients still present after saving "+g.notice):return
	await venue("exit")
	print("WARD164 ",side," ",taps," taps ",reloads," DR34")
