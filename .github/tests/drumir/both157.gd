extends "foam157.gd"

# Surface first, then take the opposite option below. The journal choice
# must not overwrite either record when Aule pays and the player comes back.
func journey157(side:int):
	await super.journey157(side)
	if not failed.is_empty():return
	var entry:Vector2=w.center(10)+l.DEPTH
	await road(entry,"from outfall to kilns","depth10")
	if not failed.is_empty():return
	var sluice=g.saga.witness.Sluice
	if not ok(sluice.in_room(l) and sluice.live(g.saga) and not g.saga.ready(),"reach kilns on foot"):return
	var keys:Array=sluice.SITES
	var other:=1-side
	for j in ([side,2,0,1] if other==1 else [side,2,3]):
		await use130(keys[j])
		if not failed.is_empty():return
	var proof:String=sluice.AFTER[other]+" "+Foam.AFTER[side]
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.echo(158)==proof,"independent physical proof"):return
	var spot:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==158 and g.saga.awarded,"one payment"):return
	for k in ["saga_next","saga_close"]:await press(k)
	if not ok(l.active and l._pos().distance_to(spot)<.2 and g.saga.current()==158,"no automatic travel"):return
	await crossing_inside("exit")
	if not ok(w.active and not l.active and w.travel_target==null,"back on the surface"):return
	var coins:int=g.town.data.silver
	await act157(2+side,"old-outfall")
	if not ok(g.notice==Foam.AFTER[side] and g.town.data.silver==coins and g.saga.echo(158)==proof,"return after payment"):return
	print("BOTH157 ",side," ",length_m," m ",taps," taps ",proof)
