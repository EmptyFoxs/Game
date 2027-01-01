extends "cross239.gd"

func go():
	await start_eight(239,approach240)

# Stop before the first trade. Both keepers must be able to walk into the
# market and back after the book boundary without losing the new objective.
func approach240(side:int):
	if side:await vow239(side)
	else:await pair239(side,1-side)
	if not failed.is_empty():return
	if not ok(l.saga_site()=="market" and l.kind=="city" and l.region==34 and g.saga.promise(246)==1-side and not w.travel_target,"leave for the market by choice "+l.saga_site()):return
	var history:Dictionary=g.saga.witness.history.duplicate(true)
	var silver:int=g.town.data.silver
	for visit in 2:
		await venue("market")
		if not failed.is_empty():return
		if not ok(l.kind=="market" and l.region==34 and not g.saga.ready() and g.saga.current()==240 and not g.saga.main_count,"no trade at the door "+str([l.kind,g.saga.current(),l.saga_site(),g.page])):return
		var target:String=l.saga_site()
		if not ok(target!="" and target!="exit" and l.sites.has(target),"first trade is reachable "+target):return
		await portable67()
		if not failed.is_empty():return
		if not ok(l.kind=="market" and l.saga_site()==target and l.sites.has(target) and not l.nav.plan(l._pos(),l.sites[target].pos).is_empty(),"same market destination after transfer "+target):return
		await venue("exit")
		if not failed.is_empty():return
		if not ok(l.kind=="city" and l.saga_site()=="market" and not g.saga.ready() and g.saga.paid==240 and g.town.data.silver==silver and not w.travel_target and g.saga.witness.history==history,"no duplicate payment, teleport or lost evidence"):return
	print("APPROACH240 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
