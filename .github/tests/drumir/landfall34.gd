extends "narrows34.gd"

# One continuous voyage. Only touch events, the marked atlas and the
# joystick move the party. No prepared landing, XP, kills or quest flags.
var sea_cells:={}
var revisit:=0
var stamp_shapes:=[]
var layer_shapes:=[]
var charts:=0
var medals:=[]

func advance():
	if not failed.is_empty():return
	super.advance()
	if w.sail():sea_cells[w.cell(w.pos())]=true
	if g.hp<g.max_hp*.68:recover()

func _leg(to:Vector2,r:=.89):
	if not failed.is_empty():return
	var aim:=to
	var origin:Vector2=w.pos()
	var last:=origin
	var sample:=origin
	var detour:=0
	var before:=frames
	finger(true)
	for i in 9500:
		if not failed.is_empty() or w.pos().distance_to(to)<r:break
		# The local grid can alternate between two sides of a trunk.
		# Commit the stick to one clear side, then re-plan. Keep the
		# independent 194-frame progress check below even on a detour.
		if i%66==65:
			if w.pos().distance_to(sample)<1.4 and w.pos().distance_to(to)>3.:
				var p:Vector2=w.pos()
				var heading:=p.direction_to(to)
				for a in [1.18,-1.18,1.57,-1.57,2.12,-2.12,PI]:
					var candidate:Vector2=p+heading.rotated(a)*3.6
					if w.clear(p,candidate,.37):
						aim=candidate
						detour=23
						break
			sample=w.pos()
		if detour>0 and w.pos().distance_to(aim)>.59:detour-=1
		elif detour>0 or i%12==0 or w.pos().distance_to(aim)<.51:
			detour=0
			aim=bearing(to) if w.pos().distance_to(to)>(4. if lamps.is_empty() else 24.) or not w.clear(w.pos(),to,.47) else to
		steer(aim,w.pos().distance_to(to)<2.72)
		advance()
		if i%45==0:await process_frame
		if i%194==193:
			if not ok(last.distance_to(w.pos())>1.,"stalled "+str(w.pos())+" heading for "+str(to)+" aim "+str(aim)):break
			last=w.pos()
	finger(false)
	if not failed.is_empty():return
	for j in 11:advance()
	print("LANDFALL34 ",to," at ",w.pos()," steps ",frames-before," hp ",int(g.hp)," lv ",g.town.level()," sea ",w.sail()," focus ",w.focus, " lamps ", t.voyage.count()," roses ",t.voyage.islets())
	ok(w.pos().distance_to(to)<r+.49,"arrival from "+str(origin)+" toward "+str(to)+" got "+str(w.pos()))

func _start_at(at:Vector2):
	await _leg(at,1.17)
	if not failed.is_empty():return
	ok(w.sail(),"water at "+str(at))

func _chart(i:int):
	if not failed.is_empty():return
	var here:Vector2=w.pos()
	await press("world_map")
	await press("chart_shoal")
	if not failed.is_empty():return
	var dest:Vector2=w.sea.shoals.signs[i]
	var start:int=w.sea.shoals.signs.find(w.atlas._point)
	ok(start>=0 and not t.voyage.found(start),"nearest unsurveyed rose")
	for k in posmod(i-start,10):await press("chart_right")
	if not failed.is_empty():return
	ok(w.atlas._point==dest and w.atlas._focus==w.atlas.Focus.SHOAL,"chart points to islet")
	for key in g.hud.zones:
		var b:Rect2=g.hud.zones[key]
		ok(Rect2(Vector2.ZERO,g.hud.size).encloses(b),"on screen "+key)
		for other in g.hud.zones:
			if other>key:ok(not b.intersects(g.hud.zones[other]),"overlap "+key+" "+other)
	if i in [0,7,4]:await _picture("chart-%02d"%i)
	await press("chart_mark")
	if not failed.is_empty():return
	ok(w.pos()==here and w.waypoint==dest and w.travel_target==null,"select without teleport")
	charts+=1

func _rose(i:int):
	if not failed.is_empty():return
	var s=w.sea.shoals
	var water:Vector2=s.margins[i]+s.axis(i)*11.
	var point:Vector2=s.signs[i]
	await _chart(i)
	await _start_at(water)
	if not failed.is_empty():return
	if not ok(not t.voyage.found(i),"not noted before approach "+str(i)):return
	var old:int=t.voyage.islets()
	await _leg(point,1.31)
	if not failed.is_empty():return
	var holder=w.chunks[w.cell(point)].root.get_node("Islet34_"+str(i))
	var rim=holder.get_node("Tide34")
	_budget(holder)
	_budget(rim)
	var seal:=hash(holder.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
	ok(not medals.has(seal),"proper mark on the base rose")
	medals.append(seal)
	ok(holder.get_meta("noted") and t.voyage.recent==i and t.voyage.islets()==old+1,"one landing "+str(i))
	ok(not w.sail() and not w.sea.boat.visible and w.valid(w.pos(),.34),"dry ground")
	var shape:=hash(rim.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
	ok(not stamp_shapes.has(shape),"different remains")
	stamp_shapes.append(shape)
	await _picture("rose-%02d"%i)
	if i==0:
		for quality in [0,1,2,3]:
			for key in ["pause","settings16","quality","settings16_back","resume"]:await press(key)
			advance()
			ok(g.sun.shadow_enabled and holder.visible and rim.visible==(quality>0),"independent details "+str(quality))
			ok(hash(holder.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])==seal,"emblem survives preset")
	if i in [0,4,7]:await _reopen()
	await _leg(water)
	if not failed.is_empty():return
	ok(w.sail() and w.sea.boat.visible,"relaunch")
	if i in [0,8]:
		await _reopen()
		await _leg(point,1.31)
		if not failed.is_empty():return
		var mark=w.chunks[w.cell(point)].root.get_node("Islet34_"+str(i))
		ok(not w.sail() and mark.get_meta("noted") and t.voyage.islets()==old+1,"no duplicate on landing")
		revisit+=1
		await _leg(water)
	landed.append(i)

func _station(id:int):
	if not failed.is_empty():return
	var center:Vector2=w.center(id)
	await _start_at(center+Vector2(-57.,-6.))
	await _leg(center+Vector2(-18,0),1.5)
	if id in [23,26]:await _leg(center+Vector2(-1.82,0),1.3)
	await _leg(center+Vector2(0,-5.14))
	if not failed.is_empty():return
	var key:="beacon"+str(id)
	var holder=w.objs["t_"+key].node
	var signal_mesh=holder.get_node("Signal34")
	var old:=hash(signal_mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
	ok(not layer_shapes.has(old) and not t.lit(id),"new tower")
	layer_shapes.append(old)
	_budget(signal_mesh)
	await _picture("approach-%d"%id)
	match id:
		21:
			await _talk(key,["skiff"])
			await _reopen()
			await _talk("skiff",["pull"])
		22:
			await _talk(key,["gear_a"])
			await _reopen()
			await _talk(key,["gear_a","gear_b"])
		23:
			await _talk("prism_w",["prism"])
			await _reopen()
			await _talk("prism_e",["prism"])
			await _talk(key,["green"])
		25:
			await _talk(key,["echo","board_echo"])
			if not failed.is_empty():ok(not t.lit(25) and not w.packs.guardian_defeated(25),"wrong signal")
			await _talk(key,["horn_echo"])
			await _reopen()
			if not failed.is_empty():return
			ok(t.voyage.echo==2,"storm signal retained")
			await _leg(t.point(key),.83)
			await press("world_use")
			if not failed.is_empty():return
			await _picture("signal-25")
			await tap("lens_echo")
			await tap("board_echo")
			for k in 10:advance()
			ok(t.voyage.echo==4 and not w.packs.guardian_defeated(25),"pilot opened without hunting")
		24:
			await _talk(key,["garden"])
			await _talk("bloom",["pluck"])
			await _reopen()
			await _talk("dew",["water"])
			await _talk(key,["flower"])
		26:
			await _talk(key,["boats"])
	if not failed.is_empty():return
	await _leg(center+Vector2(0,-5.14))
	if not failed.is_empty():return
	var after=w.objs["t_"+key].node
	if id==25:
		var stamp:=hash(after.get_node("Signal34").mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
		ok(stamp!=old,"chimes over the arch")
		await _reopen()
		if not failed.is_empty():return
		after=w.objs["t_"+key].node
		ok(stamp==hash(after.get_node("Signal34").mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]),"remember the chimes")
		var purse:int=g.town.data.silver
		var pearls:int=g.gear.pearls
		await _talk(key,[])
		ok(g.gear.pearls==pearls and g.town.data.silver==purse,"no second reward")
		if not failed.is_empty():return
	_budget(after.get_node("Signal34"))
	ok(t.lit(id) and after.get_node("Burning").visible,"lit "+key)
	await _picture("lit-%d"%id)
	if id==26:
		await _reopen()
		await _leg(center+Vector2(0,17.),1.2)
		await _leg(center+Vector2(0,42.),1.3)
	else:await _leg(center+Vector2(-18,0),1.5)
	lamps.append(id)

func begin():
	for cmd in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume","world_open"]:await press(cmd)
	if not failed.is_empty():return
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await _talk("naya",["accept"])
	await _leg(Vector2(-88,45),2.)
	await _leg(Vector2(-246,155),3.)
	# Clear the north channel under sail. A diagonal from the marsh
	# cuts through a bramble pocket and then crosses the island before
	# reaching its western anchorage.
	await _start_at(Vector2(-392,148))
	await _start_at(Vector2(-483,181))
	await _station(21)
	await _leg(Vector2(-467,32),2.)
	await _rose(0)
	await _station(22)
	await _rose(1)
	await _station(23)
	await _rose(2)
	await _leg(Vector2(176,-514),2.)
	await _station(25)
	await _leg(Vector2(432,-514),3.)
	await _leg(Vector2(808,-469),3.)
	await _rose(7)
	await _leg(Vector2(899,415),2.)
	await _rose(8)
	await _rose(3)
	await _station(24)
	await _rose(6)
	await _rose(5)
	await _rose(9)
	await _rose(4)
	await _station(26)
	if not failed.is_empty():return
	await _talk("naya",[])
	await _reopen()
	if not failed.is_empty():return
	ok(sea_cells.size()>45 and g.town.level()>1 and length_m>7500. and foaming>500,"voyage across open waters")
	ok(t.voyage.outcome==2 and t.voyage.count()==6 and t.voyage.islets()==10,"all lamps and landfalls")
	ok(not w.packs.guardian_defeated(25) and not w.packs.guardian_defeated(26),"no invented victories")
	ok(revisit==2 and charts==10 and album.size()==26 and entries>=18 and launches>=18,"approach and relaunch")
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==album.size(),"captures")

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	capture_dir=OS.get_environment("WELLS34_SHOTS")
	save="user://landfall_%d.cfg"%Time.get_ticks_usec()
	scene=load("res://world.tscn")
	await launch()
	await begin()
	print("LANDFALL34 ",count," checks, ",frames," steps, ",snappedf(length_m,.1),"m, ",water_steps," sea, ",dry_steps," land, ",entries," landings, ",restored," reloads, ",snapshots," shots, peak ",tri," ",landed," ",lamps," failures ",failed)
	await retire()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	quit(int(not failed.is_empty()))
