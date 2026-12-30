extends "sprout147.gd"

# From the irrigated garden to the First Temple. The starting fixture
# precedes 147. Everything after the first garden visit uses actual taps.
func pilgrimage(side:int):
	if not failed.is_empty():return
	var before:Vector2=w.pos()
	var goal:Vector2=w.center(18)+(l.DEPTH if side else l.DOOR)
	if not side:
		await menu_action("guide_saga")
		await press("saga_trace")
		await press("saga_close")
	if not ok(l.saga_world_point()==goal and g.saga.current()==148,"correct destination at the First Temple"):return
	await menu_action("guide_saga")
	await press("saga_close")
	if not ok(before==w.pos() and w.travel_target==null,"reading keeps the hero at the wall"):return
	var length_before:=length_m
	var edges:=crossings
	await road(Vector2(416,42),"north beyond the walls")
	await road(Vector2(416,-49),"midway")
	if not failed.is_empty():return
	await restore128()
	if not ok(g.saga.witness.history.get(Garden.KEY)==[33,"city",side] and g.saga.tracing==bool(1-side) and g.saga.paid==148,"garden preserved on the road"):return
	await road(Vector2(416,-142),"First Temple approach")
	if side:await road(goal,"cellar","depth18")
	else:
		await road(goal,"gate","door18")
		if not ok(l.kind=="city" and l.saga_site()=="inn","the ticket leads to the tavern"):return
		await venue("inn")
	if not failed.is_empty():return
	if not ok(l.active and l.kind==("dungeon" if side else "inn") and l.region==18 and not g.saga.ready(),"no credit for arrival"):return
	await portable67()
	if not ok(g.saga.echo(148)==Garden.AFTER[side] and length_m-length_before>=before.distance_to(goal)-3.,"walked the full distance"):return
	print("ROAD148 from garden ",length_m-length_before," m, crossed ",crossings-edges," cell edges")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in [1,0]:
		await start_garden(side,"road148")
		await tend147(side)
		await pilgrimage(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("ROAD148 ",count," checks ",length_m," m ",reloads," DR34 ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
