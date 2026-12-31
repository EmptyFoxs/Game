extends "wide153.gd"

# Start from either actual resolution on the square. From here on, walk
# continuously, including a profile transfer before the last stretch.
func carry154(side:int):
	if not failed.is_empty():return
	var spot:Vector2=w.pos()
	var paid:int=g.town.data.silver
	var target:Vector2=l.saga_world_point()
	await press("pause")
	await press("title")
	var profile:=ConfigFile.new()
	if not ok(profile.load(save)==OK,"profile on the trail"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(profile)
	var restored=codec.decode(code)
	if not ok(code.begins_with("DR34.") and restored!=null,"decode on the trail"):return
	await retire()
	if not ok(restored.save(save)==OK,"restore profile"):return
	await launch()
	await press("continue")
	reloads+=1
	if not ok(w.active and not l.active and w.pos().distance_to(spot)<.4 and w.travel_target==null,"continue on the road"):return
	if not ok(l.saga_world_point()==target and g.town.data.silver==paid and g.saga.paid==154,"same destination, no duplicate coins"):return
	ok(g.saga.witness.history.get(612)==[2,"city",side] and g.saga.echo(154).contains(g.saga.witness.Paw.AFTER[side]),"the decision travels with the hero")

func journey153(side:int):
	await super.journey153(side)
	if not failed.is_empty():return
	await venue("exit")
	var before:Vector2=w.pos()
	var start:=length_m
	var edges:=crossings
	await menu_action("guide_saga")
	await press("saga_close")
	if not ok(w.active and before==w.pos() and w.travel_target==null and g.saga.current()==154,"journal does not move the hero"):return
	await road(Vector2(416,-49),"south of the Keep")
	await road(Vector2(416,42),"crossing")
	await road(Vector2(416,115),"west of Jade")
	await road(Vector2(366,196),"descent")
	await road(Vector2(306,258),"moorland")
	await carry154(side)
	await road(Vector2(227,326),"southwest track")
	await road(Vector2(167,410),"eastern approach")
	await road(w.center(3)+Vector2(6,11),"Lost City")
	if not failed.is_empty():return
	if not ok(w.region(w.pos())==3 and length_m-start>=before.distance_to(w.pos())-3. and crossings>edges,"full distance to Lost City"):return
	if not ok(g.saga.current()==154 and not g.saga.ready() and g.saga.count==0 and w.travel_target==null,"no progress from walking alone"):return
	print("ROAD154 side ",side," m ",length_m-start," edges ",crossings-edges," destination ",l.saga_world_point())
