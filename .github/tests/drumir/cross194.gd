extends "quick193.gd"

# The two vows leave different people at the rift. Carry the actual choice
# back to the previous port without replacing the save or resetting the hero.
func keep194(side:int)->bool:
	var s=g.saga
	if not ok(s.current()==194 and s.active and s.paid==194 and not s.ready() and not s.main_count and not s.trace_count and not g.siege.active,"no credit in transit"):return false
	if not ok(s.answers[193]==side and s.traces.get(193)==1-side,"keep the vow and temple clue"):return false
	return ok(s.witness.history.get(772)==[35,"city",side] and s.witness.history.get(773)==[35,"temple",side],"keep the crew and the bells")

func lait193(side:int):
	await super.lait193(side)
	if not failed.is_empty() or not keep194(side):return
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==35 and w.travel_target==null,"leave through gate 35"):return
	var before:Vector2=w.pos()
	var metres:=length_m
	var initial_sea:=sea
	var edges:=crossings
	var gate:Vector2=w.center(25)+l.DOOR
	await menu_action("guide_saga")
	await press("saga_close")
	if not ok(before.distance_to(w.pos())<.2 and w.travel_target==null,"review Zena's request without a jump"):return
	for p in [Vector2(349,352),Vector2(350,252),Vector2(324,143),Vector2(346,15),Vector2(416,-49)]:
		await road(p,"Northbound "+str(p))
		if not failed.is_empty() or not keep194(side):return
	var saved:Vector2=w.pos()
	await transfer169()
	if not failed.is_empty() or not keep194(side):return
	if not ok(not w.sail() and w.pos().distance_to(saved)<.4 and w.travel_target==null,"keep the trail"):return
	for p in [Vector2(460,-161),Vector2(483,-297),Vector2(510,-390),Vector2(549,-438)]:
		await road(p,"Return to the channel "+str(p))
		if not failed.is_empty() or not keep194(side):return
	if not ok(w.sail() and sea>initial_sea,"cross the channel on water"):return
	saved=w.pos()
	await transfer169()
	if not failed.is_empty() or not keep194(side):return
	if not ok(w.sail() and w.pos().distance_to(saved)<.4 and w.travel_target==null,"keep the boat"):return
	await road(Vector2(540,-476),"Land east of the paddock")
	await road(gate,"White Watch again","door25")
	if not failed.is_empty() or not keep194(side):return
	if not ok(l.active and l.kind=="city" and l.region==25 and g.page=="" and length_m-metres>=before.distance_to(gate)-2. and crossings>edges,"return through gate 25 on foot"):return
	await portable67()
	if not failed.is_empty() or not keep194(side):return
	if not ok(l.active and l.kind=="city" and l.region==25 and g.page=="","resume in White Watch"):return
	print("CROSS194 ",side," ",sea-initial_sea," sailing frames ",saved," ",snappedf(length_m-metres,.01)," m ",crossings-edges," edges ",reloads," DR34 ",taps," taps")
