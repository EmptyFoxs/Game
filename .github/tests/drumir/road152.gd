extends "relief151.gd"

# Keep the old landmark event untouched. Stop one pace before activation.
func awaiting152(side:int)->bool:
	return g.saga.active and g.saga.current()==152 and g.saga.paid==152 and g.saga.speaker()=="Лаит" and not g.saga.ready() and not g.saga.witness.history.has(608) and g.saga.witness.history.get(604)==[2,"city",side] and g.saga.echo(152)==Relief151.AFTER[side]

func transfer152(side:int,inside:bool):
	if not failed.is_empty():return
	var point:Vector2=l._pos() if inside else w.pos()
	var money:int=g.town.data.silver
	await press("pause")
	await press("title")
	var src:=ConfigFile.new()
	if not ok(src.load(save)==OK,"profile on the way to the model"):return
	var codec=g.profiles.transfer
	var text:String=codec.encode(src)
	var copy=codec.decode(text)
	if not ok(text.begins_with("DR34.") and copy!=null,"valid transfer"):return
	await retire()
	if not ok(copy.save(save)==OK,"restore transferred profile"):return
	await launch()
	await press("continue")
	reloads+=1
	if inside:
		if not ok(l.active and l.kind=="city" and l.region==2 and l._pos().distance_to(point)<.51,"same step in the quarter"):return
	elif not ok(w.active and not l.active and w.pos().distance_to(point)<.4,"same place on the northern road"):return
	ok(g.town.data.silver==money and awaiting152(side),"the watch is paid once and the circle remains open")

func journey152(side:int):
	if not failed.is_empty():return
	if not ok(awaiting152(side) and l.saga_site()=="landmark","Lait points to the model in the same town"):return
	var point:Vector2=l._pos()
	await menu_action("guide_saga")
	await press("saga_close")
	if not ok(awaiting152(side) and l.active and l._pos()==point and l.target=="" and l.trail.is_empty(),"reading the book does not move the hero"):return
	await venue("exit")
	var gate:Vector2=w.center(2)+l.DOOR
	if not ok(w.active and not l.active and w.pos().distance_to(gate)<4. and l.saga_world_point()==gate,"leave voluntarily through the Bone Keep gate"):return
	var start:=length_m
	await road(Vector2(414,-49),"north road detour")
	await transfer152(side,false)
	if not failed.is_empty():return
	if not ok(w.travel_target==null and l.saga_world_point()==gate,"return target survives travel"):return
	await road(gate,"return for Lait","door2")
	if not ok(length_m-start>90. and l.active and l.kind=="city" and l.region==2 and l.saga_site()=="landmark" and awaiting152(side),"return through the same gate, no credit"):return
	var room:Node=l.root
	var steps:=local_steps
	await menu_action("guide_walk:landmark")
	for i in 1200:
		if not ok(l.active and l.root==room and not g.siege.active and g.page=="" and not l.danger(),"approach on foot, no arena"):return
		if l.near("landmark",1.95):break
		frame_inside()
	if not ok(local_steps>steps and l.near("landmark") and not l.near("landmark",1.34) and awaiting152(side),"stop short of triggering the model"):return
	await transfer152(side,true)
	if not failed.is_empty():return
	for i in 30:frame_inside()
	if not ok(l.target=="" and l.trail.is_empty() and l.near("landmark") and awaiting152(side) and g.page=="","resume in reach without automatic activation"):return
	print("ROAD152 watch ",side," ",length_m-start," m detour, city steps ",local_steps-steps," speaker ",g.saga.speaker()," target ",l.saga_site()," ready ",g.saga.ready())

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		await opening150(side)
		await crypt150(side)
		await journey151(side)
		await relief151(side)
		await journey152(1-side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("ROAD152 ",count," checks ",length_m," m ",local_steps," local steps ",reloads," DR34 ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
