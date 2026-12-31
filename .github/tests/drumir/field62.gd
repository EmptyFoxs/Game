extends "field61.gd"

# Replay each streamed cell with its actual quest footprints. Gather the
# appended transforms rather than counting candidate plants before culling.
class Survey62:
	extends "res://wild/scenery.gd"
	var legacy:=false
	var plants:=[]
	var banks:={}
	var intrusions:=0
	var pages:=0
	func _forest_verge62(seed_id:int):
		if legacy:return
		var counts:={}
		for key in _instances:counts[key]=_instances[key].size()
		super._forest_verge62(seed_id)
		pages=_instances.size()-counts.size()
		for key in _instances:
			for i in range(counts.get(key,0),_instances[key].size()):
				var pose:Transform3D=_instances[key][i]
				plants.append([key,pose])
				var p:=Vector2(pose.origin.x,pose.origin.z)
				var size:=pose.basis.get_scale().x
				var bend:=Roads.bend(p.y,road_edges.z if p.y>=0. else road_edges.w,false)
				banks[signf(p.x-bend)]=true
				if not _on_land(p) or not _clear_bank61(p,size) or absf(p.y-_river(p.x))<1.78:intrusions+=1
				if Roads.distance(p,road_bits,road_edges,false)<1.+1.13*size-.001:intrusions+=1

func scatter62(row:int):
	var stamp:int=w.SEED+41*901+(row+27)*82117
	var entry:Dictionary=w.scenery.pasture.recent.get(stamp,{})
	verify(not entry.is_empty(),"streamed south cell %d"%row)
	if entry.is_empty():return
	var args:Array=entry.key
	verify(args[3]==8 and not args[5],"southern forest approach")
	var probe:=Survey62.new()
	probe.biome_at=w.scenery.biome_at
	probe.is_land=w.scenery.is_land
	var retro:=[]
	for q in [0,3]:
		probe.quality=q
		probe.plants=[]
		probe.banks.clear()
		var blocks:=[]
		for before in [true,false]:
			probe.legacy=before
			var tile:=Node3D.new()
			tile.position=Vector3(672,0,row*48)
			var current:=probe.build(args[4],stamp,tile,false,args[9],8,g.locals.DEPTH)
			if before:blocks=current
			else:
				verify(current==blocks and not current.is_empty(),"unchanged blockers")
				verify(probe.deck34==args[11],"unchanged bridges")
			tile.free()
		print("FIELD62 row ",row," quality ",q," plants ",probe.plants.size()," intrusions ",probe.intrusions," new batches ",probe.pages)
		verify(not probe.pages,"reuse existing batches")
		verify(probe.banks.has(1.) and probe.banks.has(-1.),"both shoulders")
		verify(not probe.intrusions,"clear quests, trail, river and bridge")
		if q==0:retro=probe.plants
		else:verify(retro==probe.plants,"identical verge on reload across profiles")

func crossing62(edge:float):
	var k:=Vector2i(14,roundi((edge-24.)/48.))
	var north:Vector4=w.scenery.roads.edges(k)
	var south:Vector4=w.scenery.roads.edges(k+Vector2i.DOWN)
	verify(is_equal_approx(north.z,south.w),"shared winding path")
	w.enter(Vector2(672.+north.z,edge-1.6))
	await process_frame
	g.update_camera(2.)
	var origin:Vector2=w.pos()
	for j in 44:
		if j%4==0:drive(Vector2.DOWN)
		var prev:Vector2=w.pos()
		g.step(DT)
		verify(w.pos().distance_to(prev)<.47 and g.page=="","no jumps or automatic transition")
	drive(Vector2.ZERO)
	g.update_camera(2.)
	print("FIELD62 crossing ",edge," ",origin," -> ",w.pos())
	verify(g.hud.touch and w.cell(origin)==k and w.cell(w.pos())==k+Vector2i.DOWN,"walk across seam by touch")

# Keep the stick pressed between the three boundaries. There is one
# initial placement, then the player follows the turns entirely by input.
func traverse62():
	var roads=w.scenery.roads
	var first:Vector4=roads.edges(Vector2i(14,3))
	w.enter(Vector2(672.+first.z,166.4))
	await process_frame
	g.update_camera(2.)
	var start_at:Vector2=w.pos()
	var largest:=0.
	var ticks:=0
	for j in 1500:
		var aim:float=w.pos().y+2.6
		var k:Vector2i=w.cell(Vector2(672.,aim))
		var ed:Vector4=roads.edges(k)
		var turn:=Road.bend(aim-48*k.y,ed.z if aim>=48*k.y else ed.w,k.y==3)
		if j%4==0:drive(w.approach(w.pos(),Vector2(672.+turn,aim),.41))
		var prev:Vector2=w.pos()
		g.step(DT)
		g.update_camera(DT)
		ticks+=1
		largest=maxf(largest,w.pos().distance_to(prev))
		if j%200==199:print("TRACK ",j," ",w.pos()," ",w.blockers(w.pos(),1.5)," ",g.state," ",g.move_dir)
		if w.pos().y>=268. or g.page!="":break
	drive(Vector2.ZERO)
	print("FIELD62 traverse ",start_at," -> ",w.pos()," steps ",ticks," max ",largest," page ",g.page)
	verify(g.hud.touch and largest<.47 and g.page=="" and w.pos().y>=268.,"continuous south walk")

func run():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://field62_%d.cfg"%Time.get_ticks_usec()
	await start()
	for key in ["class0","next","next","enter","world_open"]:await press(key)
	g.muted=true
	g.display16.adaptive=false
	for j in posmod(4-g.zoom_mode,g.ZOOM.size()):g.command("zoom")
	var roads=w.scenery.roads
	for y in [172.,183.,195.,207.,218.,231.,249.,259.,268.]:
		var k:Vector2i=w.cell(Vector2(672.,y))
		var ed:Vector4=roads.edges(k)
		var point:=Vector2(672.+Road.bend(y-48*k.y,ed.z if y>=48*k.y else ed.w,k.y==3),y)
		w.enter(point)
		await process_frame
		g.update_camera(2.)
		verify(w.region(w.pos())==8,"forest trail")
		if y in [195.,231.,268.]:scatter62(k.y)
		var pose:Transform3D=g.camera.global_transform
		g.hud.visible=false
		for q in [0,3]:
			profile59(q,1)
			await photo("south%d-q%d-wide"%[int(y),q])
		verify(g.camera.global_transform==pose,"same camera across profiles")
		g.hud.visible=true
	profile59(0,0)
	await crossing62(168.)
	profile59(0,2)
	await crossing62(216.)
	profile59(3,1)
	await crossing62(264.)
	await traverse62()
	g.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("FIELD62 ",checks," checks ",failures.size()," failures ",failures.slice(0,4))
	quit(int(not failures.is_empty()))
