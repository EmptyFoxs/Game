extends "oathroute228.gd"

# Reach the distributor both with the envoy's gift and with the corrected
# contract. Never force-open the grille or set a mission flag in the fixture.
func go():
	await start_eight(227,approach229)

func approach229(side:int):
	await pair227(side,1-side)
	if not failed.is_empty():return
	if side:await vow228(side)
	else:await pair228(side,1-side)
	if not failed.is_empty():return
	var balance:int=g.town.data.silver
	if not ok(l.kind=="city" and g.saga.current()==229 and l.saga_site()=="dungeon" and w.travel_target==null,"walk back from the square"):return
	await venue("dungeon")
	fight_inside()
	if not failed.is_empty():return
	for reload in 2:
		if reload:await portable67()
		if not failed.is_empty():return
		var s=g.saga
		if not ok(l.level==0 and l.region==12 and l.done("secret") and l.done("chest")==bool(1-side) and not s.ready() and not s.main_count and not s.trace_count,"a prior grille or chest cannot solve the distributor "+str([l.done("secret"),l.done("chest"),l.level,s.ready(),s.main_count,s.trace_count])):return
		var station:String=l.saga_site()
		if not ok(station not in ["","exit","secret","chest"] and l.sites.has(station) and l.valid(l.sites[station].pos,.4),"an open grille leads to the actual distributor "+str([station,l.sites.keys()])):return
		for k in Vein227.SITES.slice(2):
			if not ok(l.sites.has(k) and l.sites[k].pos.distance_to(l.sites[station].pos)>1.4,"old tools remain accessible "+k):return
		if not ok(l.sites.has(Tribute228.SITES[0])==(side==0) and s.paid==229 and g.town.data.silver==balance,"keep the chosen outcome without repaying"):return
	var target:String=l.saga_site()
	await use130(target)
	if not failed.is_empty():return
	if not ok(l.near(target) and l.kind=="dungeon" and l.level==0 and g.saga.current()==229 and g.saga.paid==229 and not g.saga.ready(),"no payment or teleport on first contact"):return
	print("APPROACH229 ",side," ",reloads," DR34 ",taps," taps ",local_steps," steps ",underground," attacks")
