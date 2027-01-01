extends "spirit205.gd"

func pier204(side:int):
	await super.pier204(side)
	if failed.is_empty():await reach206(side)

func keep206(side:int)->bool:
	var s=g.saga
	if not ok(s.current()==206 and s.active and s.paid==206 and not s.ready() and not s.main_count and not s.trace_count and not g.siege.active,"a voyage cannot weigh souls"):return false
	return ok(s.witness.history.get(820)==[7,"dungeon",side] and s.witness.history.get(821)==[7,"temple",side],"the wizard's voice survives the crossing")

func reach206(side:int):
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==7 and w.travel_target==null,"leave Frontier on foot"):return
	var before:Vector2=w.pos()
	var metres:=length_m
	var boating:=sea
	var edges:=crossings
	var gate:Vector2=w.center(30)+l.DOOR
	await menu_action("guide_saga")
	await press("saga_close")
	if not ok(before.distance_to(w.pos())<.2 and w.travel_target==null,"read the next request without moving"):return
	# Round the boulder south of the gate from the east before turning in.
	for p in [Vector2(6,311),Vector2(-90,333),Vector2(-218,352),Vector2(-349,355),Vector2(-473,342),Vector2(-569,365),Vector2(-682,376),Vector2(-693,312),w.center(30)+Vector2(13,7),w.center(30)+Vector2(12,0)]:
		await road(p,"Citadel crossing "+str(p))
		if not failed.is_empty() or not keep206(side):return
		if p==Vector2(-349,355) or p==Vector2(-693,312):
			var ship:bool=w.sail()
			await transfer169()
			if not failed.is_empty() or not keep206(side) or not ok(ship==w.sail(),"resume on the same surface"):return
	if not ok(not w.sail() and sea>boating and w.travel_target==null,"reach the western continent after sailing"):return
	await road(gate,"Citadel","door30")
	if not failed.is_empty() or not keep206(side):return
	if not ok(l.active and l.region==30 and l.kind=="city" and length_m-metres>=before.distance_to(gate)-2. and crossings>edges,"pass gate 30 on foot"):return
	await portable67()
	if not failed.is_empty() or not keep206(side):return
	if not ok(l.active and l.kind=="city" and l.region==30 and g.page=="","resume inside the Citadel"):return
	print("CROSS206 ",side," ",sea-boating," sailing frames ",snappedf(length_m-metres,.01)," m ",crossings-edges," edges ",reloads," DR34 ",taps," taps")
