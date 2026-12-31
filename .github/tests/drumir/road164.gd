extends "twin163.gd"

# Follow the same hero out of the canyon to Asclepius. No fast travel.
func enter163(side:int):
	await super.enter163(side)
	if failed.is_empty():await route164(side)

func route164(side:int):
	var gate:Vector2=w.center(16)+l.DOOR
	if not ok(w.active and w.travel_target==null and w.pos().distance_to(w.center(10)+l.DOOR)<w.DIST and l.saga_world_point()==gate and g.saga.current()==164,"leave the canyon for the First City"):return
	var start:Vector2=w.pos()
	var length:=length_m
	var edges:=crossings
	var sea_before:=sea
	await road(Vector2(490,298),"south of the kilns")
	if not failed.is_empty():return
	await road(Vector2(190,44),"between the canyon and the First City")
	if not failed.is_empty():return
	var p:Vector2=w.pos()
	var coins:int=g.town.data.silver
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"on-foot save at the halfway point"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(cfg)
	var copy=codec.decode(code)
	if not ok(code.begins_with("DR34") and copy!=null,"portable road save"):return
	await retire()
	if not ok(copy.save(save)==OK,"write portable road save"):return
	await launch()
	await press("continue")
	reloads+=1
	if not ok(w.active and w.travel_target==null and w.pos().distance_to(p)<.48 and l.saga_world_point()==gate and not g.saga.ready(),"continue on the same road"):return
	if not ok(g.saga.witness.history.get(652)==[10,"forge",side] and g.saga.witness.history.get(653)==[10,"city",side] and g.town.data.silver==coins and g.saga.paid==164,"keep both crafts after DR34"):return
	await road(gate,"First City gate","door16")
	if not failed.is_empty():return
	if not ok(length_m-length>=start.distance_to(gate)-3. and crossings>edges and sea==sea_before,"continuous walk across the mainland"):return
	if not ok(l.active and l.kind=="city" and l.region==16 and not g.saga.ready() and g.saga.current()==164 and g.saga.paid==164,"arrival does not admit patients"):return
	print("ROAD164 ",side," ",snappedf(length_m-length,.01)," m ",crossings-edges," seams ",taps," taps ",reloads," DR34 ",l.saga_site())
