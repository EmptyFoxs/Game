extends "entries34.gd"

# Separate short starts outside the 36 gates, grouped by W1..W6. Between
# gate and return no direct scene changes, map commands or position writes.
# entries34 covers the continuous overland and sea itinerary separately.
const DISTRICTS=[0,1,4,7,10,15, 2,3,5,6,8,9, 11,12,13,14,16,17,
	18,19,20,27,28,29, 21,22,23,24,25,26, 30,31,32,33,34,35]
var body_taps:=0
var repeats:=0
var street_m:=0.
var max_offset:=0.
var outside_old:=0
var routes:={}

func _profile_copy(door:Vector2):
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"read saved room"):return
	var codec:=Transfer.new()
	var copy:=codec.decode(codec.encode(cfg))
	if not ok(copy!=null,"portable room save"):return
	var sample:=preload("res://journey/locations.gd").new()
	sample.setup(g)
	sample.read_save(copy)
	ok(sample.doorstep.distance_to(door)<.01,"doorstep in transfer")
	copy.erase_section_key("district","door_x")
	copy.erase_section_key("district","door_z")
	sample.read_save(copy)
	ok(not sample.doorstep.is_finite(),"no stale doorway for older saves")
	copy.set_value("district","door_x",500.)
	copy.set_value("district","door_z",1.)
	sample.read_save(copy)
	ok(not sample.doorstep.is_finite(),"discard malformed doorway")

# Capture the last *street* step before crossing a threshold, independently
# of the saved doorway. This rules out returning to the fixed site centre.
func _threshold(k:String)->Vector2:
	await press("guide_open")
	for i in 5:
		if g.hud.zones.has("guide_walk:"+k) or not g.hud.zones.has("guide_next"):break
		await press("guide_next")
	await press("guide_walk:"+k)
	var before:Vector2=l._pos()
	for i in 1100:
		if not failed.is_empty() or l.kind!="city" or g.page!="":break
		before=l._pos()
		g.step(1./60.)
		local_steps+=1
		if l.kind=="city":
			var d:=before.distance_to(l._pos())
			if not ok(d<.3,"street discontinuity "+k):break
			street_m+=d
	g.update_camera(1.)
	await process_frame
	return before

func _counter(id:int,k:String,photo:bool):
	var key:="%02d-%s"%[id,k]
	if not ok(l.sites.has(k) and l.sites[k].has("subject34"),"visible target "+key):return
	var actor:Node3D=l.sites[k].subject34
	var goal:Vector2=l.sites[k].pos
	finger(true)
	for i in 36:
		steer(goal,false)
		g.step(1./60.)
		local_steps+=1
	finger(false)
	g.update_camera(2.)
	for i in 3:await process_frame
	if photo:await take("counter-"+key)
	# Aim at the worker or furniture, not the service label or approach
	# marker. A tap here must start an actual walk, not a remote purchase.
	var point:=actor.global_position+Vector3.UP*(.72 if k in ["house","cellar"] else 1.16)
	var hit:Vector2=g.camera.unproject_position(point)
	if not ok(actor.is_visible_in_tree() and g.camera.is_position_in_frustum(point) and Rect2(Vector2.ZERO,g.hud.size).has_point(hit),"on screen "+key):return
	for name in g.hud.zones:
		if not ok(not g.hud.zones[name].has_point(hit),"control obscures "+key+" "+name):return
	if not ok(not l.near(k,1.34) and l.target=="" and g.page=="","begin outside auto-arrival "+key):return
	var old:Vector2=g.camera.unproject_position(g.floor_pos(goal,1.))
	var delta:=hit.distance_to(old)
	if delta>53.:outside_old+=1
	max_offset=maxf(max_offset,delta)
	for down in [true,false]:
		var touch:=InputEventScreenTouch.new()
		touch.index=2
		touch.pressed=down
		touch.position=hit
		g.hud._input(touch)
	taps+=1
	body_taps+=1
	if not ok(g.page=="" and l.target==k,"walk to "+key):return
	for i in 140:
		if g.page!="":break
		var before:Vector2=l._pos()
		g.step(1./60.)
		local_steps+=1
		if not ok(l._pos().distance_to(before)<.3 and l.valid(l._pos(),.345),"walkable counter "+key):return
	if not ok(g.page=="life" and g.life.city==id and g.life.page==k and l.near(k) and l._pos().y>goal.y,"service at the counter "+key):return
	await press("life_back")

func _visit(id:int,k:String,reload_room:bool,photo:bool,gate:Vector2):
	var key:="%02d-%s"%[id,k]
	var front:Vector2=l.sites[k].pos
	var before:=await _threshold(k)
	if not ok(l.active and not w.active and l.origin=="world" and l.region==id and l.kind==k,"inside "+key):return
	var door:Vector2=l.doorstep
	if not ok(door.is_finite() and before.distance_to(door)<.13 and door.distance_to(front)>.5,"last street step "+key):return
	if reload_room:
		await _restart(id,k)
		if not failed.is_empty():return
		if not ok(l.doorstep.distance_to(door)<.01 and w.loc.distance_to(gate)<.04,"both doors remembered "+key):return
		_profile_copy(door)
	if not failed.is_empty():return
	await _counter(id,k,photo)
	if not failed.is_empty():return
	await venue("exit")
	if not ok(l.active and l.kind=="city" and l.region==id and l.near(k) and l._pos().distance_to(door)<.04,"exact street return "+key):return
	if photo:await take("threshold-"+key)
	if not ok(not services.has(key),"unique address "+key):return
	services[key]=true

func _district(index:int):
	var id:int=DISTRICTS[index]
	var gate:Vector2=w.center(id)+l.DOOR
	# Sole fixture in the route. Gameplay starts on the road to the gate.
	w.enter(gate+Vector2(0.,4.6))
	await process_frame
	if not ok(w.active and not w.sail() and w.pos().distance_to(gate)>w.DIST,"outside gate "+str(id)):return
	await _leg(gate,.78)
	if not failed.is_empty() or not ok(w.focus=="door"+str(id),"gate "+str(id)):return
	var street:Vector2=w.pos()
	await press("world_use")
	if not ok(l.active and not w.active and l.region==id and l.kind=="city" and l.origin=="world" and w.loc.distance_to(street)<.04,"city "+str(id)):return
	arrivals+=1
	var order:=[]
	for n in 7:
		var k:String=ROOMS[posmod(index+(1+index/7)*n,7)]
		order.append(k)
		await _visit(id,k,n==0,index%6==0 and n==0,street)
		if not failed.is_empty():return
	var route:=",".join(order)
	if not ok(not routes.has(route),"independent route "+route):return
	routes[route]=true
	if index%6==0:
		var before:=[g.town.data.xp,g.town.data.silver,g.potions,w.known.duplicate()]
		var k:String=order.front()
		await venue(k)
		if not failed.is_empty():return
		await _counter(id,k,false)
		if not failed.is_empty():return
		await venue("exit")
		if not ok(l.kind=="city" and l.near(k) and before==[g.town.data.xp,g.town.data.silver,g.potions,w.known],"no repeated rewards "+str(id)):return
		repeats+=1
	await venue("exit")
	if not ok(w.active and not l.active and w.pos().distance_to(street)<.04 and w.focus=="door"+str(id),"outside at same gate "+str(id)):return
	departures+=1
	print("COUNTERS34 district ",id," ",route," taps ",body_taps," reloads ",reloads," sec ",Time.get_ticks_msec()/1000)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	capture_dir=OS.get_environment("TALES34_SHOTS")
	first=int(OS.get_environment("COUNTERS34_FROM"))
	if OS.has_environment("COUNTERS34_TO"):last=int(OS.get_environment("COUNTERS34_TO"))
	if first<0 or first>=last or last>DISTRICTS.size():
		quit(1)
		return
	save="user://counters34_%d_%d.cfg"%[first,Time.get_ticks_usec()]
	scene=load("res://world.tscn")
	await launch()
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume","world_open"]:await press(key)
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	var expected:=0
	for index in range(first,last):
		if not failed.is_empty():break
		if index%6==0:expected+=1
		await _district(index)
	if failed.is_empty():
		var n:=last-first
		ok(routes.size()==n and arrivals==n and departures==n and reloads==n and services.size()==7*n,"all addresses and return gates")
		ok(repeats==expected and body_taps==7*n+expected and outside_old>=5*n,"mesh hits beyond old tap radius")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==2*expected,"capture count")
	print("COUNTERS34 ",first,"..",last," checks ",count," services ",services.size()," reloads ",reloads," gates ",departures," taps ",taps," direct ",body_taps," beyond ",outside_old," offset ",snappedf(max_offset,.1)," repeats ",repeats," street m ",snappedf(street_m,.01)," local steps ",local_steps," shots ",snapshots," failed ",failed)
	await retire()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	quit(int(not failed.is_empty()))
