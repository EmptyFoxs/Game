extends "field62.gd"

# Replay each streamed cell with its actual quest footprints. Gather the
# appended transforms rather than counting candidate plants before culling.
class Survey63:
	extends "res://wild/scenery.gd"
	var legacy:=false
	var plants:=[]
	var banks:={}
	var intrusions:=0
	var pages:=0
	func _turn_verge63(seed_id:int):
		if legacy:return
		var counts:={}
		for key in _instances:counts[key]=_instances[key].size()
		super._turn_verge63(seed_id)
		pages=_instances.size()-counts.size()
		for key in _instances:
			for i in range(counts.get(key,0),_instances[key].size()):
				var pose:Transform3D=_instances[key][i]
				plants.append([key,pose])
				var p:=Vector2(pose.origin.x,pose.origin.z)
				var size:=pose.basis.get_scale().x
				var bend:=Roads.bend(p.x,road_edges.x if p.x>=0. else road_edges.y,false)
				banks[signf(p.y-bend)]=true
				if not _on_land(p) or not _clear_bank61(p,size):intrusions+=1
				if _area==8 and absf(p.y-_river(p.x))<1.78:intrusions+=1
				if _area==10:
					var offset:=_world+p-relief.geo.anchors[10]
					if absf(offset.y-relief.channel(offset.x))<2.68+size:intrusions+=1
				if Roads.distance(p,road_bits,road_edges,false)<1.+1.13*size-.001:intrusions+=1

func scatter63(col:int):
	var stamp:int=w.SEED+(col+27)*901+33*82117
	var entry:Dictionary=w.scenery.pasture.recent.get(stamp,{})
	verify(not entry.is_empty(),"streamed westbound cell %d"%col)
	if entry.is_empty():return
	var args:Array=entry.key
	verify(args[3]==(8 if col==14 else 10) and not args[5],"forest to wash")
	var probe:=Survey63.new()
	probe.biome_at=w.scenery.biome_at
	probe.is_land=w.scenery.is_land
	var retro:=[]
	for q in [0,3]:
		probe.quality=q
		probe.plants=[]
		probe.banks.clear()
		probe.intrusions=0
		var blocks:=[]
		for before in [true,false]:
			probe.legacy=before
			var tile:=Node3D.new()
			tile.position=Vector3(col*48,0,288)
			var current:=probe.build(args[4],stamp,tile,false,args[9],args[3],g.locals.DEPTH)
			if before:blocks=current
			else:
				verify(current==blocks,"unchanged blockers")
				verify(probe.deck34==args[11],"unchanged bridges")
			tile.free()
		print("FIELD63 col ",col," quality ",q," plants ",probe.plants.size()," intrusions ",probe.intrusions," new batches ",probe.pages)
		verify(probe.pages<=(0 if col==14 else 1),"at most one additional dry batch")
		verify(probe.plants.size()>=12,"sustained verge")
		verify(probe.banks.has(1.) and probe.banks.has(-1.),"both shoulders")
		verify(not probe.intrusions,"clear quests, trail, river and bridge")
		if q==0:retro=probe.plants
		else:verify(retro==probe.plants,"identical verge on reload across profiles")

# One placement at the last DEV62 checkpoint. Take the bend by touch,
# crossing from the forest to the wash and through the freight cable.
func traverse63():
	var roads=w.scenery.roads
	var first:Vector4=roads.edges(Vector2i(14,6))
	w.enter(Vector2(672.+Road.bend(-20.,first.w,false),268.))
	await process_frame
	g.update_camera(2.)
	var start_at:Vector2=w.pos()
	var largest:=0.
	var ticks:=0
	var west:=false
	var seen:={}
	for j in 2200:
		if j%4==0:
			var target:=Vector2(672.,288.)
			if w.pos().y>=286.4:west=true
			if west:
				target.x=w.pos().x-2.6
				var k:Vector2i=w.cell(target)
				var ed:Vector4=roads.edges(k)
				target.y+=Road.bend(target.x-48*k.x,ed.x if target.x>=48*k.x else ed.y,k.x==11)
			drive(w.approach(w.pos(),target,.41))
		var prev:Vector2=w.pos()
		g.step(DT)
		g.update_camera(DT)
		ticks+=1
		largest=maxf(largest,w.pos().distance_to(prev))
		seen[w.cell(w.pos())]=true
		if w.pos().x<=550. or g.page!="":break
	drive(Vector2.ZERO)
	print("FIELD63 traverse ",start_at," -> ",w.pos()," steps ",ticks," max ",largest," page ",g.page," cells ",seen)
	verify(g.hud.touch and largest<.47 and g.page=="" and w.pos().x<=550.,"continuous west walk")
	for col in [14,13,12,11]:verify(seen.has(Vector2i(col,6)),"crossed cell %d"%col)

func run():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://field63_%d.cfg"%Time.get_ticks_usec()
	await start()
	for key in ["class0","next","next","enter","world_open"]:await press(key)
	g.muted=true
	g.display16.adaptive=false
	for j in posmod(4-g.zoom_mode,g.ZOOM.size()):g.command("zoom")
	var roads=w.scenery.roads
	var samples:=[Vector2(672.,218.),Vector2(672.,268.),Vector2(672.,280.)]
	for x in [666.,657.,648.,637.,624.,610.,600.,586.,568.,550.]:
		samples.append(Vector2(x,288.))
	for sample:Vector2 in samples:
		var k:Vector2i=w.cell(sample)
		var ed:Vector4=roads.edges(k)
		var p:Vector2=sample-Vector2(k)*48.
		if sample.y<288.:p.x=Road.bend(p.y,ed.z if p.y>=0. else ed.w,false)
		else:p.y=Road.bend(p.x,ed.x if p.x>=0. else ed.y,k.x==11)
		var point:=Vector2(k)*48.+p
		w.enter(point)
		await process_frame
		g.update_camera(2.)
		if sample.y==268. or sample.x in [624.,586.]:scatter63(k.x)
		verify(w.region(w.pos())==(8 if sample.y<288. else 10),"road crosses the forest boundary")
		var pose:Transform3D=g.camera.global_transform
		g.hud.visible=false
		for q in [0,3]:
			profile59(q,1)
			await photo("turn%d-%d-q%d-wide"%[int(sample.x),int(sample.y),q])
		verify(g.camera.global_transform==pose,"same camera across profiles")
		g.hud.visible=true
	# Reuse the occlusion control at DEV60's known spruce, with the
	# original camera, before the walking tests change the hero's pose.
	if DisplayServer.get_name()!="headless" and not OS.get_environment("TALES34_SHOTS").is_empty():
		w.enter(Vector2(588.2188,148.2299))
		await process_frame
		g.update_camera(2.)
		g.hud.visible=false
		for q in [2,3]:
			profile59(q,1)
			await crown60(q)
		g.hud.visible=true
	profile59(0,0)
	await traverse63()
	profile59(3,2)
	await traverse63()
	g.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("FIELD63 ",checks," checks ",failures.size()," failures ",failures.slice(0,4))
	quit(int(not failures.is_empty()))
