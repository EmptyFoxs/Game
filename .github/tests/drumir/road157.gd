extends "manifest156.gd"

# Continue both paid manifests to the real canyon without setting the
# location, accepting a shortcut or triggering the old sluice challenge.
var road_income:=0

func advance():
	var cash:int=g.town.data.silver
	super()
	road_income+=g.town.data.silver-cash

func orders156(side:int):
	await super.orders156(side)
	if not failed.is_empty():return
	await crossing_inside("exit")
	var before:Vector2=w.pos()
	var goal:Vector2=w.center(10)+l.DEPTH
	var start:=length_m
	var edges:=crossings
	road_income=0
	var money:int=g.town.data.silver
	var memory:String=g.saga.echo(157)
	await menu_action("guide_saga")
	await press("saga_close")
	if not ok(w.active and w.pos()==before and w.travel_target==null and l.saga_world_point()==goal,"canyon marked without automatic travel"):return
	for waypoint in [Vector2(158,452),Vector2(232,423),Vector2(304,390)]:
		await road(waypoint,"leaving the Lost City")
	if not failed.is_empty():return
	var saved:Vector2=w.pos()
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"save between districts"):return
	var codec=g.profiles.transfer
	var copy=codec.decode(codec.encode(cfg))
	if not ok(copy!=null,"DR34 on the road"):return
	await retire()
	if not ok(copy.save(save)==OK,"write road profile"):return
	await launch()
	await press("continue")
	if not ok(w.active and not l.active and w.pos().distance_to(saved)<.5 and w.travel_target==null and l.saga_world_point()==goal,"resume on the road"):return
	for waypoint in [Vector2(380,358),Vector2(448,324),Vector2(474,296),Vector2(493,282),Vector2(513,284)]:
		await road(waypoint,"canyon trail")
	await road(goal,"Terracotta Canyon","depth10")
	if not failed.is_empty():return
	if not ok(crossings>edges and length_m-start>=before.distance_to(goal)-3.,"no skipped sections"):return
	if not ok(l.active and l.kind=="dungeon" and l.region==10 and l.level==0 and not l.annex and not l.vault and not g.saga.ready(),"real canyon entrance without credit"):return
	if not ok(g.saga.current()==157 and g.saga.paid==157 and g.saga.echo(157)==memory and g.town.data.silver==money+road_income,"unpaid next objective and preserved testimony "+str([money,road_income,g.town.data.silver,g.saga.paid,g.saga.current(),g.saga.echo(157)])):return
	print("ROAD157 side ",side," ",length_m-start," m ",crossings-edges," edges, next ",l.saga_site()," road income ",road_income)
