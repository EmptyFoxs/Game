extends "leash162.gd"

const Pane163=preload("res://saga/glass163.gd")

func extra163(_side:int):pass

func free_pin(side:int):
	await super.free_pin(side)
	if failed.is_empty():await enter163(side)

func action163(index:int,expected:int):
	if not failed.is_empty():return
	await station151(Pane163.SITES[index])
	ok(not g.saga.ready() and Pane163.stage(g.saga)==expected and g.saga.paid==163,"forge action %d stage %d got %d "%[index,expected,Pane163.stage(g.saga)]+g.notice)

func enter163(side:int):
	var gate:Vector2=w.center(10)+l.DOOR
	if not ok(w.active and w.travel_target==null and g.saga.current()==163 and l.saga_world_point()==gate,"walk back to the canyon forge"):return
	await road(gate,"Yaroslav","door10")
	if not ok(l.active and l.kind=="city" and l.region==10 and not g.saga.ready(),"arrive before the forge"):return
	await extra163(side)
	if not failed.is_empty():return
	if not ok(l.saga_site()=="forge" and not g.saga.ready(),"route back to the forge"):return
	await venue("forge")
	if not ok(Pane163.in_room(l) and Pane163.live(g.saga) and l.sites.has_all(Pane163.SITES),"forge before work"):return
	var prior=g.saga.witness.history.get(633)
	if prior!=null and not ok(l.sites.has_all(Smith158.SITES),"preserve Aule's tools"):return
	for k in Pane163.SITES:
		var p:Vector2=l.sites[k].pos
		if not ok(l.valid(p,.42) and not l.nav.plan(l.data.start,p).is_empty(),"tool reachable "+k+str(p)):return
		for other in l.sites:
			if k!=other and not ok(p.distance_to(l.sites[other].pos)>=1.85,"distinct tool "+k+" "+other):return
	await action163(0,0)
	if side:
		await action163(3,9)
		await action163(1,9)
		await action163(0,11 if Pane163.clamp_ready(g.saga) else 10)
		await portable67()
		if not Pane163.clamp_ready(g.saga):
			await action163(0,10)
			await action163(3,11)
		await view159("glass163-mark")
	else:
		var left:bool=Pane163.target(g.saga)==5
		var first:=2 if left else 1
		await action163(first,3 if left else 1)
		await action163(first,6 if left else 2)
		await action163(3-first,7 if left else 5)
		await action163(0,7 if left else 5)
		await portable67()
		if not ok(l.saga_site()==Pane163.SITES[3-first],"after DR34 pump from the full tank"):return
		await action163(3-first,Pane163.target(g.saga))
		await view159("glass163-pump")
	if not failed.is_empty():return
	if not ok(l.saga_site()==Pane163.SITES[0],"final tap at the glass"):return
	await station151(Pane163.SITES[0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(652)==[10,"forge",side] and g.saga.encounter()[0]=="vow","physical solution before the vow"):return
	var spot:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(163)
	await press("saga_pick"+str(1-side))
	if not ok(g.saga.receipt and g.saga.answers[163]==1-side and g.saga.paid==164 and g.town.data.silver==due and l._pos().distance_to(spot)<.2,"independent vow paid once in place"):return
	await view159("glass163-result-"+str(side))
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	await station151(Pane163.SITES[0])
	if not ok(g.notice==Pane163.AFTER[side] and g.saga.witness.history.get(633)==prior and g.saga.current()==164 and g.town.data.silver==due,"both craft histories after DR34"):return
	await venue("exit")
	await venue("exit")
	if not ok(w.active and not l.active and w.travel_target==null and w.pos().distance_to(gate)<3.,"leave through same gate"):return
	print("GLASS163 work ",side," vow ",1-side," ",taps," taps ",reloads," DR34")
