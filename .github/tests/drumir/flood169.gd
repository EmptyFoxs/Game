extends "kitchen168.gd"

const Flood=preload("res://saga/flood169.gd")

func cook168(side:int):
	await super.cook168(side)
	if failed.is_empty():await reach169(side)

func reach169(side:int):
	if not ok(l.active and l.region==16 and l.kind=="city" and Flood.live(g.saga),"start the flood from the First City"):return
	await venue("exit")
	await road(Vector2(-83,61),"East bank")
	# Approach along the north road. A straight diagonal can lead the
	# stick into the narrow gap between the tower and the western palisade.
	await road(w.center(7)+Vector2(0.,-22.),"Frontier north road")
	await road(w.center(7)+Vector2(0.,-4.),"Frontier crossroads")
	await road(w.center(7)+l.DEPTH+Vector2(0.,3.5),"Floodplain")
	if not failed.is_empty():return
	if not ok(w.active and w.region(w.pos())==7 and w.travel_target==null and Flood.live(g.saga) and not g.saga.main_count,"no travel or credit crossing the map"):return
	await extra169(side)
	if failed.is_empty():await play169(side)

func extra169(_side:int):pass

func transfer169():
	if not failed.is_empty():return
	var p:Vector2=w.pos()
	var cash:int=g.town.data.silver
	var paid:int=g.saga.paid
	var n:=Flood.stage(g.saga)
	var record=g.saga.witness.history.get(Flood.KEY)
	var bell=g.saga.witness.history.get(677)
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"save by the canal"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(cfg)
	var restored=codec.decode(code)
	if not ok(code.begins_with("DR34.") and restored!=null,"decode canal save"):return
	await retire()
	if not ok(restored.save(save)==OK,"restore canal save"):return
	await launch()
	await press("continue")
	reloads+=1
	if not ok(w.active and not l.active and w.pos().distance_to(p)<.4 and w.travel_target==null,"resume on the same bank"):return
	if not ok(g.saga.paid==paid and g.town.data.silver==cash and g.saga.witness.history.get(677)==bell,"chapter, silver and bell return"):return
	ok(Flood.stage(g.saga)==n and g.saga.witness.history.get(Flood.KEY)==record,"water level and raft position "+str([n,Flood.stage(g.saga),record]))

func act169(j:int,label:String):
	await road(w.center(7)+Flood.OFFSETS[j],"flood169-"+label,Flood.SITES[j])

func along169(point:Vector2):
	if not failed.is_empty():return
	finger(true)
	for frame in 240:
		if not failed.is_empty() or w.pos().distance_to(point)<.23:break
		steer(point,w.pos().distance_to(point)<1.)
		advance()
	finger(false)
	for frame in 12:advance()
	ok(w.pos().distance_to(point)<.6,"follow canal by hand "+str([point,w.pos()]))

func play169(side:int):
	if not ok(w.objs.has_all(Flood.SITES) and Flood.live(g.saga) and not g.saga.ready(),"real flood sites on returning to open world"):return
	for j in Flood.SITES.size():
		var item:Dictionary=w.objs[Flood.SITES[j]]
		if not ok(item.node.is_visible_in_tree() and w.valid(item.pos,.45),"reachable "+item.key):return
	g.saga.signal_event("kill",7,"")
	if not ok(not g.saga.main_count and not g.saga.ready(),"kills cannot drain the street"):return
	await act169(3,"empty"+str(side))
	if not ok(Flood.stage(g.saga)==0 and not g.saga.ready(),"empty landing cannot rescue the families"):return
	if not side:
		await act169(1,"east")
		if not ok(Flood.stage(g.saga)==Flood.SPAN+Flood.window(g.saga),"east gate raised first"):return
		for i in 195:advance()
		if not ok(not Flood.stage(g.saga) and not g.saga.ready(),"counterweight resets if late"):return
		await act169(0,"west")
		if not ok(Flood.stage(g.saga)==Flood.window(g.saga),"west gate raised first"):return
		await view159("flood169-west")
		await transfer169()
		await act169(1,"overflow")
	else:
		await act169(2,"rope")
		if not ok(Flood.stage(g.saga)==Flood.RAFT,"unmoor without auto-moving"):return
		var start:Vector2=w.center(7)+Flood.OFFSETS[2]
		await along169(start)
		await along169(start+Vector2(6,0))
		var middle:=Flood.stage(g.saga)
		if not ok(middle>Flood.RAFT+8 and middle<Flood.LANDED-8,"raft follows on the water "+str(middle)):return
		await along169(start+Vector2(6,-3))
		if not ok(absf(w.pos().y-start.y)>Flood.reach(g.saga) and Flood.stage(g.saga)<Flood.LANDED-8,"step beyond the tow line "+str([middle,Flood.stage(g.saga),w.pos()])):return
		middle=Flood.stage(g.saga)
		await along169(start+Vector2(13,-3))
		if not ok(Flood.stage(g.saga)==middle,"no movement on dry land "+str([middle,Flood.stage(g.saga)])):return
		await act169(3,"without-raft")
		if not ok(Flood.stage(g.saga)==middle and not g.saga.ready(),"no shortcut over dry land"):return
		await transfer169()
		if not failed.is_empty():return
		var boat:Vector2=start+Vector2((middle-Flood.RAFT)*.5,0.)
		if not ok(l.saga_world_point()==Flood.target(w) and Flood.target(w).distance_to(boat)<.1,"guide finds the moored raft"):return
		await along169(boat)
		await view159("flood169-tow")
		await along169(w.center(7)+Flood.OFFSETS[3])
		if not ok(Flood.stage(g.saga)==Flood.LANDED and not g.saga.ready() and w.focus==Flood.SITES[3],"must secure the rope "+str([Flood.stage(g.saga),w.focus])):return
		await press("world_use")
	if not failed.is_empty():return
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.encounter()[0]=="read" and g.saga.witness.history.get(676)==[7,"city",side] and not Flood.stage(g.saga),"water resolved by action "+str([g.page,g.notice,Flood.stage(g.saga),g.saga.main_count])):return
	var where:Vector2=w.pos()
	var due:int=g.town.data.silver+g.saga.silver(169)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==170 and g.town.data.silver==due and where.distance_to(w.pos())<.1,"reward once, no relocation"):return
	for key in ["saga_next","saga_close"]:await press(key)
	await transfer169()
	await act169(3,"return"+str(side))
	if not failed.is_empty():return
	await view159("flood169-return"+str(side))
	var dock:Dictionary=w.objs[Flood.SITES[2]]
	if not ok(dock.residents.position.x>15. and dock.boat.visible==bool(side) and g.notice==Flood.AFTER[side],"flood changed on return "+g.notice):return
	ok(g.saga.current()==170 and g.town.data.silver==due and g.page=="" and w.travel_target==null,"still at Frontier without another reward")
