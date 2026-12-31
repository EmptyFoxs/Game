extends "both157.gd"

# From the outfall, follow the city marker without jumping. Keep the
# sluice and surface decisions while meeting the Fallen in both ways.
func errand158(_side:int,_proof:String):
	pass

func journey157(side:int):
	await super.journey157(side)
	if not failed.is_empty():return
	var proof:String=g.saga.echo(158)
	var goal:Vector2=w.center(10)+l.DOOR
	if not ok(l.saga_world_point()==goal and w.travel_target==null,"canyon city waypoint"):return
	await road(goal,"meet the Fallen","door10")
	if not failed.is_empty():return
	if not ok(l.active and l.region==10 and l.kind=="city" and l.visitor=="Павший" and not g.saga.ready(),"the Fallen waits in the canyon"):return
	await errand158(side,proof)
	if not failed.is_empty():return
	var witness:String=g.saga.accounts.witness(158)
	if side:
		await venue(witness)
		if not ok(l.near(witness) and g.saga.accounts.evidence.has(158) and not g.saga.ready(),"weigh before speaking"):return
		await press("life_back")
	var spot:Vector2=l._pos()
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"save at the market"):return
	var codec=g.profiles.transfer
	var text:String=codec.encode(cfg)
	var copy=codec.decode(text)
	if not ok(text.begins_with("DR34.") and copy!=null,"DR34 in city"):return
	await retire()
	if not ok(copy.save(save)==OK,"write transferred save"):return
	await launch()
	await press("continue")
	reloads+=1
	if not ok(l.active and l.kind=="city" and l.region==10 and l._pos().distance_to(spot)<.51 and g.saga.echo(158)==proof and g.saga.accounts.evidence.has(158)==bool(side),"resume by the scales"):return
	await venue("companion")
	if not ok(l.near("companion") and l.visitor=="Павший" and not g.saga.ready(),"not yet heard"):return
	spot=l._pos()
	await press("talk34_read" if side else "talk34_private")
	for j in 3:await process_frame
	if not ok(g.saga.accounts.told.get(158)==side and g.page=="saga" and g.saga.ready() and g.saga.encounter()[0]=="vow","face the choice"):return
	await press("saga_pick"+str(side))
	if not ok(g.saga.receipt and g.saga.paid==159 and g.saga.answers[158]==side and g.saga.echo(158)==proof,"one reward without rewriting channels"):return
	for k in ["saga_next","saga_close"]:await press(k)
	if not ok(g.saga.current()==159 and l.active and l.kind=="city" and l._pos().distance_to(spot)<.2 and not g.siege.active,"no direct jump to the siege"):return
	print("ROAD158 ",side," ",taps," taps ",reloads," DR34 ",witness," ",proof)
