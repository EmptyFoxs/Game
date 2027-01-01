extends "hunters248.gd"

# Entry condition for Lana. A previously opened gate must remain open, but
# the ratchet and the lever cannot stand in for the next chapter's work.
func go():
	await start_eight(248,grate249)

func grate249(side:int):
	await pair248(side,1-side)
	if not failed.is_empty():return
	var history:Dictionary=g.saga.witness.history.duplicate(true)
	var purse:int=g.town.data.silver
	for visit in 2:
		await venue("dungeon")
		if not failed.is_empty():return
		await portable67()
		if not failed.is_empty():return
		var s=g.saga
		var key:String=l.saga_site()
		if not ok(l.under_city and l.region==35 and l.kind=="dungeon" and not l.level and l.done("secret"),"the old gate stays raised on return"):return
		if not ok(key!="" and key not in ["exit","secret",Hunters248.SITES[1]] and l.sites.has(key),"lead to the new job, not the spent lever "+key):return
		if not ok(not l.nav.plan(l._pos(),l.sites[key].pos).is_empty(),"reach Lana's work on foot"):return
		await use130(Hunters248.SITES[1])
		if not ok(s.current()==249 and not s.ready() and not s.main_count and not w.travel_target and l.saga_site()==key,"old gear cannot finish Lana's mission"):return
		if not ok(s.witness.history==history and s.paid==249 and g.town.data.silver==purse and g.notice==Hunters248.SIGNS[1-side],"keep the ratchet's actual outcome and wallet"):return
		await venue("exit")
		if not ok(l.kind=="city" and l.region==35,"exit on foot"):return
	print("GRATE249 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
