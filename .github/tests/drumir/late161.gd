extends "acid161.gd"

# Delay confirmation of the main repair and follow the optional lead.
# The physical pin is already present before the press is installed.
func free_pin(side:int):
	if side:
		await touch_pin(2,4)
		await touch_pin(0,5)
		await touch_pin(1,6)
	else:
		await touch_pin(1,1)
		if not Clasp161.full(g.saga):
			await touch_pin(0,2)
			await touch_pin(1,3)
		await touch_pin(0,7)
	await use130(Clasp161.SITES[0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(644)==[10,"dungeon",side] and g.saga.paid==161,"pin first before payment"):return
	var p:Vector2=l._pos()
	await press("saga_trace")
	await press("saga_close")
	if not ok(Drop161.live(g.saga) and l.sites.has_all(Clasp161.SITES+Drop161.SITES) and l._pos().distance_to(p)<.25,"trace after repair without relocation"):return
	print("LATE161 pin first ",side," ",l.sites[Clasp161.SITES[0]].pos," ",l.sites[Drop161.SITES[0]].pos)
	if side:
		await sample161(3,4)
		await sample161(0,Drop161.source(g.saga))
	else:
		await sample161(1,2)
		await sample161(0,3)
	await portable67()
	if not failed.is_empty():return
	await use130(Drop161.SITES[Drop161.source(g.saga)-Drop161.LINE if side else 2])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(645)==[10,"dungeon",side],"late evidence first"):return
	await press("saga_watch" if not side else "saga_care")
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.decision==1-side and g.saga.paid==161,"main repair still waiting"):return
	var due:int=g.town.data.silver+g.saga.silver(161)
	for key in ["saga_pick0","saga_next","saga_close"]:await press(key)
	if not ok(g.saga.current()==162 and g.saga.paid==162 and g.town.data.silver==due,"single payment"):return
	await portable67()
	await use130(Clasp161.SITES[0])
	if not ok(g.notice==Clasp161.AFTER[side],"repair persists"):return
	await use130(Drop161.SITES[0])
	ok(g.notice==Drop161.AFTER[side] and g.town.data.silver==due,"late evidence persists")
	print("LATE161 outcome ",side," ",taps," taps ",reloads," DR34")
