extends "forge158.gd"

# Return to the street and cross from the canyon to Yavanna.
func before_defence(_side:int):pass

func journey157(side:int):
	await super.journey157(side)
	if not failed.is_empty():return
	var proof:String=g.saga.echo(158)
	await venue("exit")
	if not ok(w.active and not l.active and w.travel_target==null,"exit canyon by hand"):return
	var target:Vector2=w.center(32)+l.DOOR
	if not ok(l.saga_world_point()==target,"marker at the fortress"):return
	var start:Vector2=w.pos()
	var length:=length_m
	var edges:=crossings
	for waypoint in [Vector2(490,298),Vector2(435,338),Vector2(398,374)]:
		await road(waypoint,"Yavanna road")
	if not failed.is_empty():return
	var spot:Vector2=w.pos()
	var coins:int=g.town.data.silver
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"road save before the fortress"):return
	var codec=g.profiles.transfer
	var text:String=codec.encode(cfg)
	var copy=codec.decode(text)
	if not ok(text.begins_with("DR34.") and copy!=null,"road transfer"):return
	await retire()
	if not ok(copy.save(save)==OK,"restore the road save"):return
	await launch()
	await press("continue")
	reloads+=1
	if not ok(w.active and not l.active and w.pos().distance_to(spot)<.51 and w.travel_target==null and l.saga_world_point()==target,"resume by the road without guidance"):return
	if not ok(g.saga.answers[158]==side and g.saga.echo(158)==proof and g.town.data.silver==coins and not g.siege.active,"history and reward after transfer"):return
	await road(target,"Yavanna","door32")
	if not failed.is_empty():return
	if not ok(length_m-length>=start.distance_to(target)-3. and crossings>edges,"walk the distance"):return
	if not ok(l.active and l.region==32 and l.kind=="city" and l.visitor=="Младкор" and not g.saga.ready() and not g.siege.active,"arrive before siege"):return
	await before_defence(side)
	if not failed.is_empty():return
	await venue("companion")
	if not ok(l.siege_briefing() and not g.siege.active and not g.saga.ready() and g.saga.paid==159 and g.saga.echo(158)==proof,"no forced defense or lost history"):return
	print("ROAD159 ",side," ",length_m-length," m ",crossings-edges," edges ",taps," taps ",reloads," DR34")
