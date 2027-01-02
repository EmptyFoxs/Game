extends "approach248.gd"

# The former gather and dungeon objectives must now point to the city,
# even when selected from a save made on the open road.
func go():
	await start_eight(250,approach250)

func approach250(side:int):
	var id:int=g.saga.current()
	var ledger:Dictionary=g.saga.witness.history.duplicate(true)
	var silver:int=g.town.data.silver
	if not ok(l.kind=="city" and l.region==35 and l.saga_site()=="dungeon","the roots are below the city"):return
	await venue("exit")
	if not failed.is_empty() or not door248(id,false):return
	await road(w.center(35)+Vector2(6.,11.),"Go beyond the gate "+str(id))
	if not failed.is_empty() or not door248(id,false):return
	var p:Vector2=w.pos()
	if side:await change248()
	if not failed.is_empty() or not door248(id,bool(side)):return
	await transfer169()
	if not failed.is_empty() or not door248(id,bool(side)):return
	if not ok(w.pos().distance_to(p)<.4,"restore outside the walls"):return
	await guided248()
	if not failed.is_empty():return
	var target:="dungeon"
	if side:target="fairy249_poppy" if id==249 else "temple"
	if not ok(l.active and l.kind=="city" and l.region==35 and l.saga_site()==target and l.sites.has(target),"mark the right place after entering "+str([id,side,l.saga_site()])):return
	await portable67()
	if not failed.is_empty():return
	if not ok(l.saga_site()==target and g.saga.current()==id and g.saga.paid==id and not g.saga.ready() and not g.saga.trace_count and not g.saga.main_count and not w.travel_target and g.saga.witness.history==ledger and g.town.data.silver==silver,"no automatic payment at either gate"):return
	print("APPROACH250 ",id," ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
