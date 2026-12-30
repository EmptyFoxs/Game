extends "lock148.gd"

# Restore from the transferred file itself, after quitting to the title.
# A subsequent title save must not replace the imported data.
func transfer149(side:int):
	if not failed.is_empty():return
	var point:Vector2=w.pos()
	await press("pause")
	await press("title")
	var src:=ConfigFile.new()
	if not ok(src.load(save)==OK,"saved outdoors"):return
	var codec=g.profiles.transfer
	var text:String=codec.encode(src)
	var restored=codec.decode(text)
	if not ok(text.begins_with("DR34") and restored!=null,"encoded and decoded on the road"):return
	await retire()
	if not ok(restored.save(save)==OK,"write the decoded profile"):return
	await launch()
	await press("continue")
	if not ok(w.active and not l.active and w.pos().distance_to(point)<.4,"same point on the road"):return
	if not ok(g.saga.current()==149 and g.saga.paid==149 and g.saga.tracing==bool(side) and g.saga.witness.history.get(592)==[18,"dungeon",side],"same destination, lock and payment"):return
	reloads+=1

func journey149(side:int):
	if not failed.is_empty():return
	await crossing_inside("exit")
	if not ok(w.active and w.pos().distance_to(w.center(18)+l.DEPTH)<4.,"return to the First Temple before walking"):return
	var before:Vector2=w.pos()
	var goal:Vector2=w.center(33)+(l.DEPTH if side else l.DOOR)
	await menu_action("guide_saga")
	if side:await press("saga_trace")
	await press("saga_close")
	if not ok(w.pos()==before and w.travel_target==null and l.saga_world_point()==goal,"choosing an objective does not move the hero"):return
	var start_m:=length_m
	var edges:=crossings
	await road(Vector2(416,-142),"leaving First Temple")
	await road(Vector2(416,-49),"road to Jade")
	await transfer149(side)
	if not failed.is_empty():return
	if not ok(l.saga_world_point()==goal,"same route after transfer"):return
	await road(Vector2(416,42),"south to the Pillar")
	await road(goal,"Jade descent" if side else "Jade gate","depth33" if side else "door33")
	if not failed.is_empty():return
	if not ok(l.active and l.region==33 and l.kind==("dungeon" if side else "city"),"the chosen threshold"):return
	if side and not ok(l.level==0 and not l.vault and not l.annex and l.saga_site()=="secret" and not g.saga.ready(),"wax at the grille, no credit on descent"):return
	if side:
		await crossing_inside("secret")
		if not ok(l.near("secret") and l.done("secret") and l.saga_site()==g.saga.fittings.PLACE and not g.saga.ready(),"lift the real grille to expose the wax"):return
	else:
		if not ok(l.saga_site() in ["pillar149_root","pillar149_roof"] and not g.saga.ready(),"city gate points to an imprint, no automatic credit"):return
	if not ok(crossings>edges and length_m-start_m>=before.distance_to(goal)-3.,"walk the full road"):return
	await portable67()
	if side and not ok(l.done("secret") and l.saga_site()==g.saga.fittings.PLACE,"grille still lifted after transfer"):return
	if not ok(g.saga.current()==149 and g.saga.paid==149 and g.saga.witness.history.get(592)==[18,"dungeon",side] and g.saga.tracing==bool(side),"lock choice and route survive arrival"):return
	print("ROAD149 side ",side," ",length_m-start_m," m, ",crossings-edges," edges, target ",l.saga_site())

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in [1,0]:
		await opening148(side)
		await court148(side)
		await journey149(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("ROAD149 ",count," checks ",length_m," m ",reloads," DR34 ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
