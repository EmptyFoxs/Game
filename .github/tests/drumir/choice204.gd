extends "quick204.gd"

# A returning player can choose either deed at the raft, independently
# of how they will board. Only the past decision belongs to the fixture.
func pier204(side:int):
	g.saga.deeds[195]=1-side
	await super.pier204(side)
	if not failed.is_empty():return
	if not ok(g.saga.promise(204)==1-side and not g.saga.used_paths.has(204),"direct boarding does not spend the promise"):return
	print("CHOICE204 ",side," ",taps," taps ",reloads," DR34")

func defence204(side:int):
	await super.defence204(side)
	if not failed.is_empty():return
	var s=g.saga
	var place:Vector2=l._pos()
	var coins:int=g.town.data.silver
	var route:String=["house","landmark"][1-side]
	if not ok(s.promise(204)==1-side and Pier204.stage(s)==1,"restored raft decision after defence"):return
	await menu_action("guide_saga")
	for cmd in ["saga_oath","saga_close"]:await press(cmd)
	if not ok(s.oath and s.path(204)[0]==route and not s.ready() and l._pos().distance_to(place)<.3,"promise changes the destination only"):return
	await portable67()
	if not failed.is_empty():return
	s=g.saga
	if not ok(s.oath and s.path(204)[0]==route and not s.ready() and s.paid==204 and Pier204.stage(s)==1 and l.region==7 and l.kind=="city" and l._pos().distance_to(place)<.3,"promise and captured gate survive together"):return
	await menu_action("guide_saga")
	for cmd in ["saga_fight","saga_close"]:await press(cmd)
	if not ok(not s.oath and s.goal()==["siege",7,"defend"] and not s.ready() and not g.siege.active and l.saga_site()==Pier204.SITES[0] and l._pos().distance_to(place)<.3 and g.town.data.silver==coins,"return to pier without a second siege or payment"):return
