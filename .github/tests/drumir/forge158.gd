extends "road158.gd"

const Smith158=preload("res://saga/smith158.gd")

func order158(side:int)->int:return side

func craft158(i:int,n:int):
	await station151(Smith158.SITES[i])
	if not failed.is_empty():return
	ok(Smith158.stage(g.saga)==n and g.page=="" and not g.saga.ready() and not g.saga.main_count,"operation %d expected %d got %d"%[i,n,Smith158.stage(g.saga)])

func errand158(side:int,proof:String):
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(l.saga_site()=="forge","route to Aule's forge"):return
	await venue("forge")
	if not ok(l.kind=="forge" and not g.saga.ready() and l.sites.has_all(Smith158.SITES),"enter the forge on foot"):return
	var job:=order158(side)
	var keys:=Smith158.SITES
	for k in keys:
		var pos:Vector2=l.sites[k].pos
		if not ok(l.valid(pos,.42) and not l.nav.plan(l.data.start,pos).is_empty(),"reachable "+k+str(pos)):return
	await craft158(4,0)
	await craft158(0,8)
	await craft158(1,9)
	await craft158(3,9)
	if job==0:
		await craft158(2,10)
		await station151(keys[1])
	else:
		await craft158(0,0)
		await craft158(0,8)
		await craft158(3,11)
		await craft158(4,11)
		for j in Smith158.mark(g.saga):await craft158(3,12+j)
		if not ok(l.saga_site()==keys[4],"aligned telescope"):return
		await station151(keys[4])
	if not failed.is_empty():return
	if not ok(g.saga.ready() and g.saga.witness.history.get(633)==[10,"forge",job] and not g.saga.main_count,"order without meeting"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	await station151(keys[1+3*job])
	if not ok(g.notice==Smith158.AFTER[job],"physical order unchanged"):return
	await venue("exit")
	if not ok(l.active and l.kind=="city" and g.saga.decision==side and g.saga.echo(158)==proof,"keep both earlier outcomes"):return
	print("SMITH158 ",job," testimony ",side," ",g.saga.witness.history.get(633))
