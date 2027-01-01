extends "quick193.gd"

# Historical saves can carry either mitten outcome, independently of the
# spell at 193. This fixture changes only which deed was kept from 187.
func prepare_deed193(side:int):
	g.saga.deeds[187]=1-side

func lait193(side:int):
	await super.lait193(side)
	if not failed.is_empty():return
	var at:Vector2=l._pos()
	var vow:=1-side
	if not ok(g.saga.promise(194)==vow and not g.saga.oath and g.saga.goal()==["secret",25],"ordinary lead before choosing"):return
	await menu_action("guide_saga")
	await press("saga_oath")
	await press("saga_close")
	if not ok(l.active and l.region==35 and l._pos().distance_to(at)<.3 and g.saga.oath and g.saga.path(194)[0]==["meet","inn"][vow] and not g.saga.ready(),"choose a past promise in place"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.active and l.region==35 and l._pos().distance_to(at)<.3 and g.saga.oath and g.saga.promise(194)==vow and g.saga.answers[193]==side,"promise and spell survive together"):return
	await menu_action("guide_saga")
	await press("saga_fight")
	await press("saga_close")
	if not ok(not g.saga.oath and not g.saga.ready() and g.saga.goal()==["secret",25] and g.saga.paid==194 and l.region==35 and l._pos().distance_to(at)<.3,"return to the lever route without travel or payment"):return
	print("CHOICE194 ",side," ",g.saga.path(194)[1]," ",taps," taps ",reloads," DR34")
