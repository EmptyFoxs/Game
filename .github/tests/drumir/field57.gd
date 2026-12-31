extends "field56.gd"

# DEV56 (39a62b0) on the same fieldglass approaches. Count both occupied
# 8 cm samples and separate 96 cm plots between 6 and 11 metres. This is
# projected geometry before wind, shading, per-piece scaling or occlusion.
const FAR57:={
	8:[[2571,194],[8447,299],[15938,334]],
	13:[[2753,147],[7179,244],[9948,277]]
}

func sample57(id:int,q:int):
	survey56(id,q)
	if id==8 and q==1:
		var row=w.chunks[w.cell(w.pos())].root.get_node("Road34_fern")
		var centre:Vector3=row.global_transform*row.get_aabb().get_center()
		var distance:=centre.distance_to(g.camera.global_position)
		print("FIELD57 fern batch ",distance," range ",row.visibility_range_end)
		verify(row.visibility_range_end>=distance and row.visibility_range_end<=48.,"Wild Forest fern batch in view")
	var far:=0
	var patches:={}
	for y in WIDTH:
		for x in WIDTH:
			if not cover55[y*WIDTH+x]:continue
			var offset:=Vector2(x+.5-WIDTH*.5,y+.5-WIDTH*.5)*.08
			if offset.length_squared()<36. or offset.length_squared()>121.:continue
			far+=1
			patches[Vector2i(x/12,y/12)]=true
	if q:
		var ref:Array=FAR57[id][q-1]
		verify(far>ref[0]*1.4 and patches.size()>ref[1],"far coverage and distribution %d q%d"%[id,q])
	else:
		verify(not far and patches.is_empty(),"Retro far ring")
	print("FIELD57 ",id," q",q," far ",far," plots ",patches.size())

func run():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://field57_%d.cfg"%Time.get_ticks_usec()
	var maker:=preload("res://bank34/scree34.gd").new()
	for q in [1,2,3]:
		rooted56(maker.create("bracken",q),"bracken")
		rooted56(maker.make("saxifrage",q),"saxifrage")
		rooted56(maker.create("chalk",q),"chalk")
	await start()
	for key in ["class0","next","next","enter","world_open"]:await press(key)
	g.muted=true
	g.display16.adaptive=false
	for id in [8,13]:
		# Same two starts and final twenty thumbstick frames as fieldglass34.
		w.enter(Vector2(585,159) if id==8 else Vector2(-639,-111))
		await process_frame
		verify(w.region(w.pos())==id,"camera region")
		for j in posmod(4-g.zoom_mode,g.ZOOM.size()):g.command("zoom")
		g.update_camera(2.)
		var from:Vector2=w.pos()
		for j in 20:
			if j%4==0:drive(Vector2.RIGHT if id==8 else Vector2.LEFT)
			var prev:Vector2=w.pos()
			g.step(DT)
			verify(w.pos().distance_to(prev)<.47 and g.page=="","walk without jumps")
		drive(Vector2.ZERO)
		g.update_camera(2.)
		print("FIELD57 ",id," camera ",w.pos()," metres ",from.distance_to(w.pos()))
		verify(g.hud.touch and w.pos().distance_to(SPOTS56[id])<.01,"same fieldglass lens")
		var pose:Transform3D=g.camera.global_transform
		g.hud.visible=false
		for q in [0,1,2,3]:
			g.quality=q
			g.display16.shadow_mode=1
			g.tune_rendering()
			verify(g.detail_quality()==q and g.sun.shadow_enabled,"fixed shadows")
			sample57(id,q)
			if q:await photo("field57-%02d-q%d"%[id,q])
		verify(g.camera.global_transform==pose,"fixed camera across profiles")
		g.hud.visible=true
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("FIELD57 ",checks," checks ",failures.size()," failures ",failures.slice(0,3))
	quit(int(not failures.is_empty()))
