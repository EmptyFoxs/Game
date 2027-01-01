extends "lead212.gd"

# Explore the next city before resolving the bowl. Neither reaching the
# city nor going into a house may advance the pending objective in 18.
func lead212(side:int):
	await super.lead212(side)
	if not failed.is_empty():return
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==18,"leave on foot"):return
	var start:=length_m
	var edges:=crossings
	var route:=[Vector2(452,-171),Vector2(347,-165),Vector2(228,-163),Vector2(104,-159),Vector2(-25,-161),Vector2(-119,-174),Vector2(-130,-191)]
	for id in [16,18]:
		for p in route:
			await road(p,"detour "+str(p))
			if not failed.is_empty() or not intact212(side):return
			if p==Vector2(104,-159):
				await transfer169()
				if not failed.is_empty() or not intact212(side):return
		await road(w.center(id)+l.DOOR,"detour gate "+str(id),"door"+str(id))
		if not failed.is_empty() or not intact212(side):return
		if not ok(l.active and l.kind=="city" and l.region==id and g.saga.goal()==["landmark",18],"destination stays in the first temple"):return
		if id==16:
			await venue("house")
			if not failed.is_empty() or not intact212(side):return
			await portable67()
			if not failed.is_empty() or not intact212(side) or not ok(l.kind=="house" and l.region==16,"restore the house before the hearth request"):return
			await venue("exit")
			await venue("exit")
			route.reverse()
	if not ok(length_m-start>1100 and crossings-edges>=24,"walk both directions"):return
	print("ROAD212 ",side," ",snappedf(length_m-start,.01)," m ",crossings-edges," edges ",reloads," DR34 ",taps," taps")
