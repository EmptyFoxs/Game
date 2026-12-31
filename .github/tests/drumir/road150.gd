extends "pillar149.gd"

# Use both real reports, then leave the city and walk to volume VI.
func resume150(side:int,inside:bool):
	if not failed.is_empty():return
	var point:Vector2=l._pos() if inside else w.pos()
	if g.page=="saga":await press("saga_close")
	await press("pause")
	await press("title")
	var src:=ConfigFile.new()
	if not ok(src.load(save)==OK,"save on the road to Chronos"):return
	var codec=g.profiles.transfer
	var text:String=codec.encode(src)
	var copy=codec.decode(text)
	if not ok(text.begins_with("DR34.") and copy!=null,"valid transfer"):return
	await retire()
	if not ok(copy.save(save)==OK,"write transferred profile"):return
	await launch()
	await press("continue")
	reloads+=1
	if inside:
		if not ok(l.active and l.kind=="dungeon" and l.region==20 and l.level==0 and l._pos().distance_to(point)<.51,"same step in Chronos"):return
	elif not ok(w.active and not l.active and w.pos().distance_to(point)<.4,"same position on the coast"):return
	ok(g.saga.active and g.saga.current()==150 and g.saga.paid==150 and g.saga.witness.history.get(596)==[33,"city",side],"verdict and payment survive transfer")

func journey150(side:int):
	if not failed.is_empty():return
	await venue("exit")
	if not ok(w.active and w.pos().distance_to(w.center(33)+l.DOOR)<4.,"depart Jade"):return
	var before:Vector2=w.pos()
	var goal:Vector2=w.center(20)+l.DEPTH
	await menu_action("guide_saga")
	await press("saga_play")
	await press("saga_close")
	if not ok(g.saga.active and before==w.pos() and w.travel_target==null and l.saga_world_point()==goal,"read the destination without warping"):return
	var start:=length_m
	var edges:=crossings
	await road(Vector2(478,183),"out of Jade")
	await road(Vector2(520,266),"south road")
	await resume150(side,false)
	if not failed.is_empty():return
	if not ok(l.saga_world_point()==goal,"destination after transfer"):return
	await road(Vector2(564,358),"coastal trail")
	await road(Vector2(602,437),"crypt approach")
	await road(goal,"Chronos","depth20")
	if not failed.is_empty():return
	if not ok(l.active and l.kind=="dungeon" and l.region==20 and l.level==0 and not l.vault and not l.annex,"enter the first floor"):return
	if not ok(crossings>edges and length_m-start>=before.distance_to(goal)-3.,"walk the full route"):return
	var target:String=l.saga_site()
	if not ok(target==["chrono150_runner","chrono150_dial"][side] and not g.saga.ready(),"arrival directs to the runner or the clock, got "+target):return
	await resume150(side,true)
	if not ok(l.saga_site()==target and not g.saga.ready() and not g.saga.witness.history.has(600),"no automatic credit on resuming inside the crypt"):return
	print("ROAD150 side ",side," ",length_m-start," m ",crossings-edges," edges, target ",l.saga_site()," ready ",g.saga.ready())

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		await opening149(side)
		await square149(side)
		await journey150(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("ROAD150 ",count," checks ",length_m," m ",reloads," DR34 ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
