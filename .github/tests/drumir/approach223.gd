extends "vow222.gd"

# Keep Jean's outcome while taking the other approach to the small door.
# Reaching the inn or temple is an approach, never sign-off for Lana.
func go():
	await start_eight(221,approach223)

func approach223(side:int):
	await pair221(1-side,side)
	if not failed.is_empty():return
	await vow222(side)
	if not failed.is_empty():return
	var s=g.saga
	var paid:int=g.town.data.silver
	if not ok(s.current()==223 and s.answers[221]==1-side and s.used_paths.get(222)==side and s.promise(228)==1-side,"Jean and Shadow must be independent"):return
	for tracing in [true,false]:
		var feet:Vector2=l._pos()
		var target:="temple" if tracing else "inn"
		await menu_action("guide_saga")
		for cmd in ["saga_trace","saga_close"]:await press(cmd)
		if not failed.is_empty():return
		if not ok(s.tracing==tracing and s.goal()==["room",34,target] and l.saga_site()==target and feet.distance_to(l._pos())<.2,"the next lead points to "+target+" "+str([s.goal(),l.saga_site()])):return
		await portable67()
		if not failed.is_empty():return
		if not ok(l.kind=="city" and l.region==34 and l._pos().distance_to(feet)<.2 and g.saga.tracing==tracing and g.saga.paid==223 and not g.saga.ready() and g.town.data.silver==paid and w.travel_target==null,"no travel, payment or automatic credit for the switch"):return
		s=g.saga
		if not ok(s.witness.history.get(884)==[34,"city",1-side] and s.witness.history.get(890)==[34,"city",side] and not s.witness.history.has(888) and s.promise(228)==1-side,"keep earlier choices in the same save"):return
		await venue(target)
		if not ok(l.kind==target and l.region==34 and s.paid==223 and s.current()==223 and g.town.data.silver==paid,"reach "+target+" on foot without payment"):return
		if g.page=="saga":await press("saga_close")
		await venue("exit")
		if not failed.is_empty():return
	print("APPROACH223 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
