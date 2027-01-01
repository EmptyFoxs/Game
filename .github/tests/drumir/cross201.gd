extends "gate200.gd"

func gate200(side:int):
	await super.gate200(side)
	if failed.is_empty():await reach201(side)

func keep201(side:int)->bool:
	var s=g.saga
	if not ok(s.current()==201 and s.active and s.paid==201 and not s.ready() and not s.main_count and not s.trace_count and not g.siege.active,"travel cannot mend a wing"):return false
	return ok(s.answers[200]==side and s.witness.history.get(800)==[17,"city",side] and s.witness.history.get(801)==[17,"house",side],"evacuation survives the road")

func reach201(side:int):
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==17 and w.travel_target==null,"leave valley on foot"):return
	var before:Vector2=w.pos()
	var metres:=length_m
	var edges:=crossings
	var gate:Vector2=w.center(7)+l.DOOR
	await menu_action("guide_saga")
	await press("saga_close")
	if not ok(before.distance_to(w.pos())<.2 and w.travel_target==null,"consult the map in place"):return
	for p in [Vector2(454,-258),Vector2(460,-161),Vector2(416,-49),Vector2(346,15),Vector2(244,82),Vector2(138,167),Vector2(38,232),w.center(7)+Vector2(0.,-22.),w.center(7)+Vector2(0.,-4.)]:
		await road(p,"Frontier approach "+str(p))
		if not failed.is_empty() or not keep201(side):return
		if p==Vector2(244,82):
			await transfer169()
			if not failed.is_empty() or not keep201(side):return
	await road(gate,"Frontier","door7")
	if not failed.is_empty() or not keep201(side):return
	if not ok(l.active and l.region==7 and l.kind=="city" and length_m-metres>=before.distance_to(gate)-2. and crossings>edges,"walk through gate 7"):return
	await portable67()
	if not failed.is_empty() or not keep201(side):return
	if not ok(l.active and l.kind=="city" and l.region==7 and g.page=="","resume inside Frontier"):return
	print("CROSS201 ",side," ",snappedf(length_m-metres,.01)," m ",crossings-edges," edges ",reloads," DR34 ",taps," taps")
