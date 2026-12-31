extends "crossing160.gd"

# Repeat the whole journey, then turn back into the canyon on foot.
# A chapter change, a save and an entrance must never finish the search.
func load160(side:int,assisted:bool):
	await super.load160(side,assisted)
	if not failed.is_empty():return
	await venue("exit")
	var goal:Vector2=w.center(10)+l.DEPTH
	if not ok(w.active and w.travel_target==null and l.saga_world_point()==goal,"waypoint for the pin"):return
	var start:Vector2=w.pos()
	var length:=length_m
	var edges:=crossings
	await road(Vector2(398,374),"return through forest")
	if not failed.is_empty():return
	var pos:Vector2=w.pos()
	var coins:int=g.town.data.silver
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"save returning to canyon"):return
	var codec=g.profiles.transfer
	var copy=codec.decode(codec.encode(cfg))
	if not ok(copy!=null,"portable return"):return
	await retire()
	if not ok(copy.save(save)==OK,"write return"):return
	await launch()
	await press("continue")
	reloads+=1
	if not ok(w.active and w.pos().distance_to(pos)<.5 and w.travel_target==null and l.saga_world_point()==goal,"resume on the road"):return
	for key in [637,640]:
		if not ok(g.saga.witness.history[key][2]==side and g.saga.paid==161 and g.town.data.silver==coins,"preserve both mechanisms and reward"):return
	for p in [Vector2(435,338),Vector2(490,298)]:await road(p,"back to the kilns")
	await road(goal,"pin under the canyon","depth10")
	if not ok(length_m-length>=start.distance_to(goal)-3. and crossings>edges,"return distance"):return
	if not ok(l.active and l.kind=="dungeon" and l.region==10 and l.level==0 and not g.saga.ready(),"first floor before search"):return
	print("ROAD161 ",side," ",length_m-length," m ",crossings-edges," seams ",taps," taps ",reloads," DR34 ",l.saga_site())
