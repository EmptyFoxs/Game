extends "landfall34.gd"

# One new adventurer. Every trip begins at the preceding world gate. The
# stick runs on land and in the boat, the public guide handles street paths.
# No direct entries, position writes, combat overrides or unlock fixtures.
const PATH=[0,28,1,33,5,8,10,20,35,3,7,31,26,24,32,9,4,21,30,14,13,29,12,22,23,15,16,27,6,11,17,25,19,34,18,2]
const ROOMS=["forge","temple","castle","market","cellar","house","inn"]
var services:={}
var shapes:={}
var max_reach:=0.
var clearance:=INF
var max_faces:=[0,0,0]
var arrivals:=0
var reloads:=0
var departures:=0
var first:=0
var last:=36
var archive:=""
var streets:=0

# Capture at the same field position, with the same camera, shadow mode,
# simulation time and weather. Only the player's graphics profile changes.
func _gate_pair(id:int,q:int):
	if capture_dir.is_empty() or DisplayServer.get_name()=="headless":return
	root.disable_3d=false
	g.hud.queue_redraw()
	for i in 2:
		await process_frame
		await RenderingServer.frame_post_draw
	var frame:=root.get_texture().get_image()
	var label:="gate-%02d-q%d.webp"%[id,q]
	ok(frame.save_webp(capture_dir.path_join(label),false,.93)==OK,"capture "+label)
	root.disable_3d=true
	snapshots+=1

func _check_gate(id:int,node:MeshInstance3D,q:int):
	var mesh:=node.mesh
	var data:=mesh.surface_get_arrays(0)
	var triangles:int=mesh.surface_get_array_index_len(0)/3
	if not ok(mesh.get_surface_count()==1 and triangles<=[2500,1400,2400][q],"door budget "+str([id,q,triangles])):return
	max_faces[q]=maxi(max_faces[q],triangles)
	if q==0:return
	var vertices:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var shape:=hash(vertices)
	ok(not shapes.has(shape),"local gate profile "+str(id))
	shapes[shape]=true
	var valid:=true
	var reach:=0.
	var opening:=INF
	for i in vertices.size():
		var point:Vector3=node.transform*vertices[i]
		var normal:Vector3=data[Mesh.ARRAY_NORMAL][i]
		var offset:=point-node.position
		var d:=Vector2(offset.x,offset.z-clampf(roundf(offset.z),-1.,1.)).length()
		reach=maxf(reach,d)
		opening=minf(opening,Vector2(point.x,point.z).length())
		if not point.is_finite() or not normal.is_normalized() or data[Mesh.ARRAY_TEX_UV][i].x==4.:valid=false
	clearance=minf(clearance,opening)
	max_reach=maxf(max_reach,reach)
	ok(mesh.get_aabb().position.y<0. and mesh.get_aabb().end.y<5.1,"seated gatehouse")
	ok(valid and opening>=1.42 and reach<1.32,"inside original pillars "+str([id,q,reach,opening]))

func _front(id:int,door:Dictionary,photo:bool):
	var node:MeshInstance3D=door.node.get_node_or_null("Watchgate34")
	if not ok(node and node.is_visible_in_tree() and node.material_override==w.places._material,"field gate visible"):return
	var original:=node.mesh
	var pivot:=node.global_transform
	var blocks:Array=w.chunks[w.data.CELLS[id]].solid.duplicate()
	var start:Vector2=w.pos()
	var moment:float=w.travel_time
	var camera:Transform3D=g.camera.global_transform
	if photo:await _gate_pair(id,3)
	await press("pause")
	await press("settings16")
	for q in 4:
		await press("quality")
		if not failed.is_empty():return
		if not ok(g.detail_quality()==q and node.global_transform==pivot and g.sun.shadow_enabled,"independent shadow mode"):return
		if q<3:_check_gate(id,node,q)
		else:ok(original==node.mesh,"cached ultra")
		if q==0 and photo:
			await press("settings16_back")
			await press("resume")
			if not ok(camera==g.camera.global_transform and w.pos()==start and w.travel_time==moment,"unchanged camera, position and clock"):return
			await _gate_pair(id,0)
			await press("pause")
			await press("settings16")
	await press("settings16_back")
	await press("resume")
	ok(w.pos()==start and blocks==w.chunks[w.data.CELLS[id]].solid and w.focus==door.key,"route and solids unchanged")

func _hall_detail(id:int)->bool:
	var path:="Pigments34/Indigo" if id==0 else ("Signs34/Trade" if id in [1,4,7,10,15] else "Halls34/Carving")
	var model:MeshInstance3D=l.root.get_node_or_null(path)
	return model!=null and model.mesh!=null and model.is_visible_in_tree()

func _restart(id:int,room:String):
	if not failed.is_empty():return
	var pos:Vector2=l._pos()
	var known:Dictionary=w.known.duplicate()
	var xp:int=g.town.data.xp
	var purse:int=g.town.data.silver
	var flasks:int=g.potions
	await press("pause")
	await press("title")
	if not ok(g.page=="title" and FileAccess.file_exists(save),"title saved"):return
	await retire()
	await launch()
	await press("continue")
	if not failed.is_empty():return
	ok(l.active and l.kind==room and l.region==id and l.origin=="world" and l._pos().distance_to(pos)<.06,"room after reload "+str(id)+room)
	ok(g.page=="" and g.potions==flasks and g.town.data.xp==xp and g.town.data.silver==purse and w.known==known,"preserved inventory and map")
	reloads+=1

func _building(id:int,k:String,photo:bool):
	if not failed.is_empty():return
	var key:="%02d-%s"%[id,k]
	await venue(k)
	if not ok(l.active and l.region==id and l.kind==k and l.origin=="world" and l.sites.has(k) and not w.active,"inside "+key):return
	if k=="inn":
		if not ok(_hall_detail(id),"inn dressing "+key):return
	else:
		var layer=l.root.get_node_or_null("Thresholds34")
		if not ok(layer and layer.region==id and layer.room==k and layer.is_visible_in_tree(),"missing local dressing "+key):return
	if ROOMS.find(k)==id%7:
		await _restart(id,k)
		if photo:await take("inside-"+key)
	await venue(k)
	if not ok(g.page=="life" and g.life.page==k and g.life.city==id and l.near(k),"in reach of service "+key):return
	await press("life_back")
	await venue("exit")
	if not ok(l.active and l.kind=="city" and l.region==id and l.near(k) and l.origin=="world","correct threshold "+key):return
	if not ok(not services.has(key),"unique service "+key):return
	services[key]=true

func _street(id:int):
	# Change only the preset, with an actual tap sequence, at the very
	# same place on the street after talking to the resident.
	var at:Vector2=l._pos()
	var point:Transform3D=g.camera.global_transform
	var steps_before:=local_steps
	await take("street-%02d-q3"%id)
	point=g.camera.global_transform
	for q in 4:
		if q in [0,1]:
			await press("pause")
			await press("settings16")
		await press("quality")
		if not ok(g.detail_quality()==q and g.sun.shadow_enabled,"street shadows"):return
		if q in [0,3]:
			await press("settings16_back")
			await press("resume")
			if not ok(g.camera.global_transform==point and l._pos()==at and steps_before==local_steps,"street did not move"):return
			if q==0:
				if capture_dir.is_empty() or DisplayServer.get_name()=="headless":continue
				root.disable_3d=false
				g.hud.queue_redraw()
				for frame in 2:
					await process_frame
					await RenderingServer.frame_post_draw
				var img:=root.get_texture().get_image()
				ok(img.save_webp(capture_dir.path_join("street-%02d-q0.webp"%id),false,.93)==OK,"street retro")
				root.disable_3d=true
				snapshots+=1

func _town(index:int):
	var id:int=PATH[index]
	var key:="door"+str(id)
	var stop:Vector2=w.center(id)+l.DOOR
	var origin:Vector2=w.pos()
	var start_steps:=local_steps
	var start_walk:=length_m
	print("ENTRIES34 leg #",index," from ",origin," to ",stop," ",key)
	# Saltmarsh. Take the boardwalk between the two posts, then
	# approach along the wall. A diagonal across the two large rocks
	# makes the local steering reverse near the western shoulder.
	if id==9:
		await _leg(w.center(9)+Vector2(0.,15.),.88)
		await _leg(w.center(9)+Vector2(0.,4.),.78)
	# Take the open southern road around the mining camp before turning
	# north-east to Copper Bay. The north side is a cul-de-sac.
	if id==22:
		await _leg(w.center(12)+Vector2(0.,22.),1.42)
		await _leg(w.center(12)+Vector2(31.,21.),1.42)
	await _leg(stop,.77)
	if not failed.is_empty():return
	if not ok(w.active and w.focus==key and w.objs.has(key) and not w.sail(),"walk to "+key):return
	var door:Dictionary=w.objs[key]
	if not ok(door.node.is_visible_in_tree() and door.area==id and w.pos().distance_to(door.pos)<w.DIST,"visible "+key):return
	await _front(id,door,true)
	if not failed.is_empty():return
	await press("world_use")
	if not ok(l.active and not w.active and l.region==id and l.kind=="city" and l.origin=="world","external door "+key):return
	if not ok(_hall_detail(id) and l.root.get_node("Thresholds34").doors.size()==12,"quarter and twelve façades "+key):return
	arrivals+=1
	await venue("landmark")
	if not ok(l.guide=="landmark" and g.page=="district" and l.near("landmark"),"monument "+key):return
	labels.append(l.sites.landmark.title)
	await press("guide_back")
	await venue("citizen2")
	if not ok(g.page=="life" and g.life.page=="citizen" and g.life.city==id and g.life.greeting==l.sites.citizen2.say and not g.life.greeting.is_empty(),"street conversation "+key):return
	await press("life_back")
	streets+=1
	await _street(id)
	for k in ROOMS:
		await _building(id,k,true)
		if not failed.is_empty():return
	await venue("exit")
	if not ok(w.active and not l.active and w.region(w.pos())==id and w.visited(id) and w.pos().distance_to(stop)<w.DIST,"back to "+key):return
	departures+=1
	print("ENTRIES34 done #",index," ",id," ",labels[-1]," road ",snappedf(length_m-start_walk,.01)," steps ",local_steps-start_steps," total services ",services.size()," gates ",departures," reloads ",reloads," hp ",g.hp," sec ",int(Time.get_ticks_msec()/1000))
	if not archive.is_empty():
		ok(DirAccess.copy_absolute(ProjectSettings.globalize_path(save),archive.path_join("gate-%02d.cfg"%(index+1)))==OK,"checkpoint")

func _journey():
	if first==0:
		for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume","world_open"]:await press(key)
		if not ok(w.active and w.pos().distance_to(w.START)<.5,"new adventure"):return
	else:
		await press("continue")
		if not ok(w.active and w.pos().distance_to(w.center(PATH[first-1])+l.DOOR)<w.DIST,"journey resumed"):return
		for i in first:
			if not ok(w.visited(PATH[i]),"missing earlier discovery"):return
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	for index in range(first,last):
		if not failed.is_empty():return
		await _town(index)
	if not failed.is_empty():return
	var towns:=last-first
	ok(arrivals==towns and departures==towns and streets==towns and reloads==towns and services.size()==towns*7,"all gates and thresholds")
	ok(shapes.size()==towns*2,"individual gate meshes")
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":
		var expected:=5*towns
		ok(snapshots==expected,"capture count")
	if last==36:
		for i in 36:ok(w.visited(i),"map retained "+str(i))
		await _leg(w.center(0),1.)
		if not ok(w.focus=="v0_3","return from last gate"):return
		await press("world_use")
		if not ok(g.in_city and not w.active and not l.active,"home"):return
		await reopen(false)
		for i in 36:ok(w.visited(i),"visited "+str(i)+" after returning home")
	complete=failed.is_empty()

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	capture_dir=OS.get_environment("TALES34_SHOTS")
	archive=OS.get_environment("ENTRIES34_SAVES")
	first=int(OS.get_environment("ENTRIES34_FROM"))
	if OS.has_environment("ENTRIES34_TO"):last=int(OS.get_environment("ENTRIES34_TO"))
	save="user://entries34_%d.cfg"%Time.get_ticks_usec()
	scene=load("res://world.tscn")
	if first<0 or first>=last or last>PATH.size():
		printerr("ENTRIES34 invalid range")
		quit(1)
		return
	if first>0:
		if archive.is_empty() or DirAccess.copy_absolute(archive.path_join("gate-%02d.cfg"%first),ProjectSettings.globalize_path(save))!=OK:
			printerr("ENTRIES34 requires an earlier gameplay save")
			quit(1)
			return
	await launch()
	print("ENTRIES34 range ",first,"..",last," viewport ",root.size," logical ",g.hud.size)
	await _journey()
	print("ENTRIES34 max gate triangles ",max_faces," shapes ",shapes.size()," clearance ",clearance," reach ",max_reach)
	var full:=first==0 and last==36 and complete and failed.is_empty()
	print("ENTRIES34 full ",full," checks ",count," meters ",snappedf(length_m,.01)," steps ",frames," sea ",water_steps," land ",dry_steps," maximum step ",worst," local steps ",local_steps," taps ",taps," arrivals ",arrivals," returns ",departures," services ",services.size()," room restarts ",reloads," captures ",snapshots," sec ",int(Time.get_ticks_msec()/1000)," failed ",failed)
	await retire()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	quit(int(not complete or not failed.is_empty()))
