extends "quick187.gd"

# The family decision in 177 unlocks an optional route in 187. Verify
# both old rooms without manufacturing evidence for the catacombs.
func hound187(side:int):
	g.saga.deeds[177]=side
	var spot:Vector2=l._pos()
	var room:="castle" if side else "house"
	await menu_action("guide_saga")
	for cmd in ["saga_oath","saga_close"]:await press(cmd)
	if not ok(l.kind=="city" and l._pos().distance_to(spot)<.22 and g.saga.oath and g.saga.promise(187)==side and l.saga_site()==room,"choose the promise at White Watch "+l.saga_site()):return
	await venue(room)
	if not ok(l.kind==room and not g.saga.ready() and l.sites.has("witness34") and l.sites.witness34.case_id==750,"enter "+room+" without credit"):return
	await station151("witness34")
	if not ok(g.page=="saga" and g.saga.witness.here(g.saga),"stand at the work table"):return
	await press("saga_sign_steam" if side else "saga_sign_turn")
	await press("saga_close")
	await portable67()
	if not failed.is_empty():return
	if not ok(l.kind==room and g.saga.oath and not g.saga.ready() and g.saga.witness.progress.get(750)==1 and l.near("witness34"),"recover the unfinished pledge"):return
	await station151("witness34")
	var seed:int=g.saga.witness.seed_for(g.saga)
	if side:
		await press("saga_sign_wax")
		await press("saga_sign_"+str((seed+1)%3))
	else:
		for i in seed%3:await press("saga_sign_turn")
		await press("saga_sign_open")
	if not ok(g.saga.ready() and g.saga.witness.history.get(750)==[25,room,0] and not g.saga.witness.history.has(748) and not g.saga.witness.history.has(749),"promise remains separate from cleaner and brush"):return
	var due:int=g.town.data.silver+g.saga.silver(187)
	spot=l._pos()
	for i in 30:
		if g.saga.passed or not failed.is_empty():break
		var entry:Array=g.saga.encounter()
		var action:int=0 if entry[0]=="read" else g.saga.trials.hint(entry,g.saga.state)
		if not ok(action>=0,"reachable pledge report"):return
		await press("saga_pick"+str(action))
	if not ok(g.saga.passed and g.saga.encounter()[0]=="deed" and g.town.data.silver<due,"independent promise for 194"):return
	await press("saga_pick"+str(1-side))
	if not ok(g.saga.receipt and g.saga.paid==188 and g.town.data.silver==due and l._pos().distance_to(spot)<.2,"reward for the oath once"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not ok(g.saga.current()==188 and g.saga.promise(194)==1-side and g.saga.used_paths.get(187)==side and not g.saga.ready(),"save the two distinct promises"):return
	await venue("exit")
	if not ok(l.kind=="city" and l.region==25 and g.town.data.silver==due,"walk back to White Watch"):return
	print("PLEDGE187 ",side," ",taps," taps ",reloads," DR34")
