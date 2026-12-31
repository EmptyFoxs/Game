extends "field60.gd"

# Replay the same procedural scatter twice with the streamed quest footprints.
# Only vegetation at the edge of the path may differ from DEV60.
class Survey61:
	extends "res://wild/scenery.gd"
	var legacy:=false
	var moved:=0
	var dropped:=0
	var intrusions:=0
	var banks:={}
	func _forest_bank61(p:Vector2,width:float)->Vector2:
		if legacy:return p
		var q:=super._forest_bank61(p,width)
		if not q.is_finite():
			dropped+=1
			return q
		if Roads.distance(q,road_bits,road_edges,false)<.94+1.1*width-.001:
			intrusions+=1
		if q!=p:
			moved+=1
			banks[signf(q.y-p.y)]=true
		return q

func scatter61():
	var probe:=Survey61.new()
	probe.biome_at=w.scenery.biome_at
	probe.is_land=w.scenery.is_land
	for x in [12,13]:
		var stamp:int=w.SEED+(x+27)*901+30*82117
		var entry:Dictionary=w.scenery.pasture.recent.get(stamp,{})
		verify(not entry.is_empty(),"streamed forest cell %d"%x)
		if entry.is_empty():continue
		var args:Array=entry.key
		verify(args[3]==8 and not args[5],"west forest approach")
		var blocks:=[]
		for before in [true,false]:
			probe.legacy=before
			var tile:=Node3D.new()
			tile.position=Vector3(x*48,0,144)
			var current:=probe.build(args[4],stamp,tile,false,args[9],8,g.locals.DEPTH)
			if before:blocks=current
			else:
				verify(current==blocks and not current.is_empty(),"unchanged blockers")
				verify(probe.deck34==args[11],"unchanged bridges")
			tile.free()
	print("FIELD61 moved ",probe.moved," omitted ",probe.dropped," intrusions ",probe.intrusions)
	verify(probe.moved>=30 and not probe.dropped,"reuse original plants")
	verify(probe.banks.has(1.) and probe.banks.has(-1.),"both banks retain cover")
	verify(not probe.intrusions,"clear tread")

func crossing61(edge:float):
	var k:=Vector2i(roundi((edge-24.)/48.),3)
	var west:Vector4=w.scenery.roads.edges(k)
	var east:Vector4=w.scenery.roads.edges(k+Vector2i.RIGHT)
	verify(is_equal_approx(west.x,east.y),"shared winding path")
	w.enter(Vector2(edge-1.6,144.+west.x))
	await process_frame
	g.update_camera(2.)
	var origin:Vector2=w.pos()
	for j in 44:
		if j%4==0:drive(Vector2.RIGHT)
		var prev:Vector2=w.pos()
		g.step(DT)
		verify(w.pos().distance_to(prev)<.47 and g.page=="","no jumps or automatic transition")
	drive(Vector2.ZERO)
	g.update_camera(2.)
	print("FIELD61 crossing ",edge," ",origin," -> ",w.pos())
	verify(g.hud.touch and w.cell(origin)==k and w.cell(w.pos())==k+Vector2i.RIGHT,"walk across seam by touch")
	for cell in [k,k+Vector2i.RIGHT]:
		var mat:ShaderMaterial=w.chunks[cell].root.get_node("Soil").material_override
		var side:=Road.E if cell==k else Road.W
		var ends:int=mat.get_shader_parameter("trail_ends61")
		verify(mat.get_shader_parameter("links34") & side!=0 and ends & side==0,"full Retro road through shared edge")
		if cell==Vector2i(12,3):
			verify(ends==Road.N,"fade only toward Forest Castle")

func run():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://field61_%d.cfg"%Time.get_ticks_usec()
	await start()
	for key in ["class0","next","next","enter","world_open"]:await press(key)
	g.muted=true
	g.display16.adaptive=false
	for j in posmod(4-g.zoom_mode,g.ZOOM.size()):g.command("zoom")
	var roads=w.scenery.roads
	for x in [590.,606.,635.,652.]:
		var k:Vector2i=w.cell(Vector2(x,144.))
		var ed:Vector4=roads.edges(k)
		var point:=Vector2(x,144.+Road.bend(x-48*k.x,ed.x if x>=48*k.x else ed.y,k.x==14))
		w.enter(point)
		await process_frame
		g.update_camera(2.)
		verify(w.region(w.pos())==8,"forest path")
		if x==606.:scatter61()
		var pose:Transform3D=g.camera.global_transform
		g.hud.visible=false
		for q in [0,1,2,3]:
			profile59(q,1)
			var chunk=w.chunks[k].root
			var floor_mat:ShaderMaterial=chunk.get_node("Soil").material_override
			verify(floor_mat.get_shader_parameter("craft24")==q,"ground profile")
			if k.x!=14:
				verify(chunk.get_node("Road34_fern").visible==(q!=0),"no extra Retro batches")
			await photo("side%d-q%d-wide"%[int(x),q])
		verify(g.camera.global_transform==pose,"same camera across profiles")
		g.hud.visible=true
	profile59(0,0)
	await crossing61(600.)
	profile59(0,2)
	await crossing61(648.)
	g.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("FIELD61 ",checks," checks ",failures.size()," failures ",failures.slice(0,4))
	quit(int(not failures.is_empty()))
