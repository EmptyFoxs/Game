extends "approach243.gd"

# A player may come to the last stair, change their mind and return to
# Elkil before fighting. The lower halls must not clone the first-floor props.
func go():
	await start_eight(243,landing243)

func landing243(side:int):
	var ledger:Dictionary=g.saga.witness.history.duplicate(true)
	if not ok(l.saga_site()=="dungeon" and l.region==34 and l.kind=="city","walk from the Citadel"):return
	await venue("dungeon")
	if not failed.is_empty():return
	if not ok(l.sites.has(Cage240.SITES[2]) and l.saga_site()=="down","the shared nave"):return
	for floor_id in [1,2]:
		await stairs243("down")
		if not failed.is_empty():return
		if not ok(l.kind=="dungeon" and l.region==34 and l.level==floor_id and l.under_city and not g.saga.ready() and not l.sites.has(Cage240.SITES[2]),"one stair at a time "+str([l.kind,l.level])):return
		if not ok(l.saga_site()==("down" if floor_id==1 else "boss"),"the last hall holds the keeper "+l.saga_site()):return
		if floor_id==1+side:await return243(floor_id)
		if not failed.is_empty():return
	for floor_id in [1,0]:
		await stairs243("exit")
		if not failed.is_empty():return
		if not ok(l.level==floor_id and l.kind=="dungeon" and l.sites.has(Cage240.SITES[2])==(floor_id==0),"only the first floor has the cage"):return
	await stairs243("exit")
	if not failed.is_empty():return
	await venue("inn")
	if not failed.is_empty():return
	await station151(Bead242.SITES[0])
	if not ok(g.notice==Bead242.AFTER[side] and not g.saga.ready() and g.saga.paid==243 and not g.saga.main_count and not g.saga.trace_count and g.saga.witness.history==ledger,"Elkil remembers, no auto fight or reward"):return
	print("LANDING243 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")

func return243(floor_id:int):
	fight_inside()
	if not failed.is_empty():return
	var feet:Vector2=l._pos()
	var silver:int=g.town.data.silver
	var destination:String=l.saga_site()
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"save before the duel"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(cfg)
	var copy=codec.decode(code)
	if not ok(code.begins_with("DR34.") and copy!=null and copy.get_value("district","floor",-1)==floor_id,"floor inside the transfer"):return
	await retire()
	if not ok(copy.save(save)==OK,"import after closing the profile"):return
	await launch()
	await press("continue")
	reloads+=1
	ok(l.active and l.level==floor_id and l.kind=="dungeon" and l.region==34 and l._pos().distance_to(feet)<.35 and l.saga_site()==destination and g.town.data.silver==silver and not g.saga.ready() and not w.travel_target,"same landing after import "+str([floor_id,l.level,l.saga_site()]))
