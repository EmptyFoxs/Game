extends "quick198.gd"

# The trip starts at the actual roadblock, including the return to the arch.
func keep199(side:int)->bool:
	var s=g.saga
	if not ok(s.current()==199 and s.active and s.paid==199 and not s.ready() and not s.main_count and not s.trace_count and not g.siege.active,"a journey cannot solve the guardian"):return false
	return ok(s.traces.get(198)==1-side and s.witness.history.get(792)==[25,"city",side] and s.witness.history.get(793)==[25,"dungeon",side],"the cart and the arch survive the crossing")

func order198(side:int):
	await super.order198(side)
	if not failed.is_empty() or not keep199(side):return
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==25 and w.travel_target==null,"leave White Watch on foot"):return
	var before:Vector2=w.pos()
	var metres:=length_m
	var boating:=sea
	var edges:=crossings
	var gate:Vector2=w.center(17)+l.DOOR
	await menu_action("guide_saga")
	await press("saga_close")
	if not ok(before.distance_to(w.pos())<.2 and w.travel_target==null,"read the next request without moving"):return
	await road(w.center(25)+Vector2(12,11),"Eastern landing")
	await road(Vector2(549,-438),"White Watch strait")
	if not failed.is_empty() or not keep199(side):return
	if not ok(w.sail() and sea>boating,"cross the channel"):return
	await transfer169()
	if not failed.is_empty() or not keep199(side) or not ok(w.sail(),"resume on the boat"):return
	for p in [Vector2(510,-390),Vector2(483,-297),w.center(17)+Vector2(6,11)]:
		await road(p,"Valley approach "+str(p))
		if not failed.is_empty() or not keep199(side):return
	if not ok(not w.sail() and w.travel_target==null,"land near the pass"):return
	await transfer169()
	if not failed.is_empty() or not keep199(side):return
	await road(gate,"Fear Valley","door17")
	if not failed.is_empty() or not keep199(side):return
	if not ok(l.active and l.region==17 and l.kind=="city" and length_m-metres>=before.distance_to(gate)-2. and crossings>edges,"walk through gate 17"):return
	await portable67()
	if not failed.is_empty() or not keep199(side):return
	if not ok(l.active and l.kind=="city" and l.region==17 and g.page=="","resume inside Fear Valley"):return
	print("CROSS199 ",side," ",sea-boating," sailing frames ",snappedf(length_m-metres,.01)," m ",crossings-edges," edges ",reloads," DR34 ",taps," taps")
