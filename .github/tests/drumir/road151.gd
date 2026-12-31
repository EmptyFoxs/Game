extends "chronos150.gd"

func transfer151(side:int,inside:bool):
	if not failed.is_empty():return
	var point:Vector2=l._pos() if inside else w.pos()
	if g.page=="saga":await press("saga_close")
	await press("pause")
	await press("title")
	var src:=ConfigFile.new()
	if not ok(src.load(save)==OK,"save on the road from Chronos"):return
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
		if not ok(l.active and l.kind=="city" and l.region==2 and l._pos().distance_to(point)<.51,"same step in the city"):return
	elif not ok(w.active and not l.active and w.pos().distance_to(point)<.4,"same position on the road"):return
	ok(g.saga.active and g.saga.current()==151 and g.saga.paid==151 and not g.saga.ready() and g.saga.witness.history.get(600)==[20,"dungeon",side] and g.saga.answers[150]==side,"verdict and payment survive transfer")

# Stop at the actual briefing. No siege or credit for the next mission.
func journey151(side:int):
	if not failed.is_empty():return
	await crossing_inside("exit")
	if not ok(w.active and not l.active and w.pos().distance_to(w.center(20)+l.DEPTH)<4.,"leave through the crypt entrance"):return
	var before:Vector2=w.pos()
	var goal:Vector2=w.center(2)+l.DOOR
	await menu_action("guide_saga")
	await press("saga_close")
	if not ok(g.saga.active and w.pos()==before and w.travel_target==null and l.saga_world_point()==goal,"read the next destination on foot"):return
	var start:=length_m
	var edges:=crossings
	await road(Vector2(602,437),"leaving Chronos")
	await road(Vector2(564,358),"coast")
	await road(Vector2(520,266),"north road")
	await transfer151(side,false)
	if not failed.is_empty():return
	if not ok(l.saga_world_point()==goal and w.travel_target==null,"same destination after transfer"):return
	await road(Vector2(478,183),"toward Jade")
	await road(Vector2(416,115),"west of Jade")
	await road(Vector2(416,42),"north crossing")
	await road(Vector2(416,-49),"approach")
	await road(goal,"Bone Keep","door2")
	if not failed.is_empty():return
	if not ok(crossings>edges and length_m-start>=before.distance_to(goal)-3.,"walk the full distance"):return
	if not ok(l.active and l.region==2 and l.kind=="city" and l.saga_site()=="companion" and l.visitor=="Тянь-Лун" and not g.saga.ready() and not g.siege.active,"arrival without automatic siege"):return
	await transfer151(side,true)
	if not failed.is_empty():return
	if not ok(l.saga_site()=="companion" and l.visitor=="Тянь-Лун","same contact after transfer"):return
	await venue("companion")
	if not ok(l.siege_briefing() and not g.siege.active and not g.saga.ready() and g.saga.paid==151 and g.saga.current()==151,"briefing only"):return
	print("ROAD151 side ",side," ",length_m-start," m ",crossings-edges," edges, contact ",l.visitor," ready ",g.saga.ready())

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		await opening150(side)
		await crypt150(side)
		await journey151(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("ROAD151 ",count," checks ",length_m," m ",reloads," DR34 ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
