extends "quick188.gd"

# Only 188 is seeded. Keep the vow and support distinct, even out at sea.
func keep189(side:int)->bool:
	var s=g.saga
	if not ok(s.current()==189 and s.active and s.paid==189 and not s.ready() and not s.main_count and not s.trace_count and not g.siege.active,"no siege on arrival"):return false
	if not ok(s.answers[188]==side and s.traces.get(188)==1-side,"independent answers on the road"):return false
	return ok(s.witness.history.get(752)==[25,"city",side] and s.witness.history.get(753)==[25,"field",side],"keep Anunakh and the herd")

func unicorn188(side:int):
	await super.unicorn188(side)
	if not failed.is_empty() or not keep189(side):return
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==25 and w.travel_target==null,"walk out of White Watch"):return
	var before:Vector2=w.pos()
	var metres:=length_m
	var initial_sea:=sea
	var edges:=crossings
	var gate:Vector2=w.center(35)+l.DOOR
	await menu_action("guide_saga")
	await press("saga_close")
	if not ok(before.distance_to(w.pos())<.2 and w.travel_target==null and not g.siege.active,"read orders in place"):return
	await road(w.center(25)+Vector2(12,11),"White Watch landing")
	await road(Vector2(549,-438),"Ice channel")
	if not failed.is_empty() or not keep189(side):return
	if not ok(w.sail() and sea>initial_sea,"sail away from the White Watch"):return
	var saved:Vector2=w.pos()
	await transfer169()
	if not failed.is_empty() or not keep189(side):return
	if not ok(w.sail() and w.pos().distance_to(saved)<.4 and w.travel_target==null,"resume at sea without moving"):return
	await view159("cross189-channel"+str(side))
	for p in [Vector2(510,-390),Vector2(483,-297),Vector2(460,-161),Vector2(416,-49)]:
		await road(p,"Northern mainland "+str(p))
		if not failed.is_empty() or not keep189(side):return
	if not ok(not w.sail() and w.travel_target==null,"walk ashore by hand"):return
	await transfer169()
	if not failed.is_empty() or not keep189(side):return
	for p in [Vector2(346,15),Vector2(324,143),Vector2(350,252),Vector2(349,352)]:
		await road(p,"Statue road "+str(p))
		if not failed.is_empty() or not keep189(side):return
	await view159("cross189-statues"+str(side))
	await road(gate,"Statue City gate","door35")
	if not failed.is_empty() or not keep189(side):return
	if not ok(l.active and l.kind=="city" and l.region==35 and g.page=="" and length_m-metres>=before.distance_to(gate)-2. and crossings>edges,"through gate 35 without jumping"):return
	await portable67()
	if not failed.is_empty() or not keep189(side):return
	if not ok(l.active and l.kind=="city" and l.region==35 and g.page=="","continue inside Statue City"):return
	print("CROSS189 ",side," ",sea-initial_sea," sailing frames ",saved," ",snappedf(length_m-metres,.01)," m ",crossings-edges," edges ",reloads," DR34 ",taps," taps")
