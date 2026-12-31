extends "choir166.gd"

const PIPES166:=["ward164_left","ward164_right","ward164_desk"]

func extra166(side:int):
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and not g.saga.ready() and l.saga_site()=="cellar","off the square to the cellar "+l.saga_site()):return
	await venue("cellar")
	if not ok(l.kind=="cellar" and l.region==16 and l.sites.has_all(PIPES166) and not g.saga.ready(),"three physical stations below the First City"):return
	var order:=[2,1,0] if side else [1,0,2]
	await station151(PIPES166[order[0]])
	var n:int=g.saga.witness.progress.get(665,0)
	if not ok(n>0 and not g.saga.ready(),"choose a direction in the drain "+g.notice):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.kind=="cellar" and g.saga.witness.progress.get(665,0)==n and l.near(PIPES166[order[0]]),"DR34 at the same pipe"):return
	await station151(PIPES166[order[1]])
	if not ok(not g.saga.ready() and not g.saga.witness.history.has(665),"both ends must be clear"):return
	await view159("beat166-"+str(side))
	await station151(PIPES166[order[2]])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.tracing and g.saga.witness.history.get(665)==[16,"cellar",side] and not g.saga.witness.progress.has(665),"spiders out of the drain "+g.notice):return
	var p:Vector2=l._pos()
	for cmd in ["saga_care" if side else "saga_watch","saga_close"]:await press(cmd)
	if not ok(g.saga.paid==166 and not g.saga.ready() and g.saga.decision==1-side and p.distance_to(l._pos())<.22,"return in place to the search above"):return
	await portable67()
	await venue("exit")
	if not ok(Choir166.in_room(l) and g.saga.witness.history.get(665)==[16,"cellar",side] and not g.saga.witness.history.has(664),"return through the cellar door before the search"):return
	print("BEAT166 ",side," ",taps," taps ",reloads," DR34")
