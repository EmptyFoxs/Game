extends "quick185.gd"

# Begin only with the 185 fixture. From the actual cellar and street follow
# the stick over the mainland and channel. Do not seed Umka or either outcome.
func keep186(side:int)->bool:
	var s=g.saga
	if not ok(s.active and s.current()==186 and s.paid==186 and not s.ready() and not s.main_count and not s.trace_count,"arrival cannot collect snow"):return false
	if not ok(s.answers[185]==side and s.promise(200)==side and s.traces.get(185)==1-side,"independent shelter pledge and aid"):return false
	return ok(s.witness.history.get(740)==[31,"cellar",side] and s.witness.history.get(741)==[31,"city",side],"both signs of the sixth shelter")

func refuge185(side:int):
	await super.refuge185(side)
	if not failed.is_empty() or not keep186(side):return
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==31 and w.travel_target==null,"walk out of South Castle"):return
	var before:Vector2=w.pos()
	var metres:=length_m
	var initial_sea:=sea
	var edges:=crossings
	var gate:Vector2=w.center(25)+l.DOOR
	await menu_action("guide_saga")
	await press("saga_close")
	if not ok(before.distance_to(w.pos())<.2 and w.travel_target==null,"read chapter in place"):return
	for p in [Vector2(32,316),Vector2(131,210),Vector2(249,126),Vector2(346,15),Vector2(416,-49)]:
		await road(p,"North-east trail "+str(p))
		if not failed.is_empty() or not keep186(side):return
	await view159("cross186-mainland"+str(side))
	await transfer169()
	if not failed.is_empty() or not keep186(side):return
	for p in [Vector2(460,-161),Vector2(483,-297),Vector2(510,-390),Vector2(549,-438)]:
		await road(p,"Northern shore "+str(p))
		if not failed.is_empty() or not keep186(side):return
	if not ok(w.sail() and sea>initial_sea,"launch into the White Watch channel"):return
	var saved:Vector2=w.pos()
	await transfer169()
	if not failed.is_empty() or not keep186(side):return
	if not ok(w.sail() and w.pos().distance_to(saved)<.4 and w.travel_target==null,"resume at sea without moving"):return
	await view159("cross186-channel"+str(side))
	await road(w.center(25)+Vector2(12,11),"White Watch landing")
	if not failed.is_empty() or not keep186(side):return
	if not ok(w.region(w.pos())==25 and not w.sail() and w.travel_target==null,"walk ashore by hand"):return
	await view159("cross186-shore"+str(side))
	await road(gate,"White Watch","door25")
	if not failed.is_empty() or not keep186(side):return
	if not ok(l.active and l.kind=="city" and l.region==25 and g.page=="" and length_m-metres>=before.distance_to(gate)-2. and crossings>edges,"through gate 25 without jumping"):return
	await portable67()
	if not failed.is_empty() or not keep186(side):return
	if not ok(l.active and l.kind=="city" and l.region==25 and g.page=="","continue inside White Watch"):return
	print("CROSS186 ",side," ",sea-initial_sea," sailing frames ",saved," ",snappedf(length_m-metres,.01)," m ",crossings-edges," edges ",reloads," DR34 ",taps," taps")
