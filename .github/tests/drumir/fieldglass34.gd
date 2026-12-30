extends "coppice34.gd"

# Continue the comparison on the nineteen districts not yet framed.
# Candidates are dry, past the road verge and far enough from solid meshes
# to allow an ordinary stick approach. The two images use one simulation time.
func offsets()->PackedVector2Array:
	var points:=PackedVector2Array()
	for x in range(-15,16,3):
		for y in range(-15,16,3):points.append(Vector2(x,y))
	return points

func pick_field(id:int)->Vector2:
	var hub:Vector2i=w.data.CELLS[id]
	var nearby:Array[Vector2i]=[Vector2i.ZERO]
	for ring in [1,2,3]:
		for x in range(-ring,ring+1):
			for y in range(-ring,ring+1):
				if maxi(absi(x),absi(y))==ring:nearby.append(Vector2i(x,y))
	for shift in nearby:
		var key:=hub+shift
		var center:Vector2=Vector2(key)*w.CELL
		if w.region(center)!=id:continue
		w.enter(center)
		var stamp_id:int=w.SEED+(key.x+27)*901+(key.y+27)*82117
		var pack:Dictionary=w.scenery.pasture.recent.get(stamp_id,{})
		if pack.is_empty() or pack.fill.size()<10:continue
		for offset in offsets():
			if cause(offset,pack)!="open" or Road.distance(offset,pack.key[7],pack.key[8],pack.key[5])<11.:continue
			var at:=center+offset
			if not w.inside(at) or not w.valid(at,.48) or w.region(at)!=id:continue
			var axes:=0
			for direction:Vector2i in DIR:
				var toward:=at+Vector2(direction)*2.7
				if w.clear(at,toward,.41) and w.data.land(toward):axes+=1
			if axes==0:continue
			var plants:=0
			var distant:=0
			for j in ceili(.5*pack.fill.size()):
				var origin:Vector3=pack.fill[j].origin
				var d:=offset.distance_to(Vector2(origin.x,origin.z))
				if d<=11.:plants+=1
				if d>=6. and d<=11.:distant+=1
			if plants>=5 and distant>=3:
				# evicting a cache entry is allowed when streaming, but the
				# comparison must be made with the camera's centre tile loaded.
				probe.before.clear()
				w.scenery.pasture.recent.clear()
				w.enter(at)
				await process_frame
				if w.data.land(w.pos()) and w.pos().distance_to(at)<.25 and w.scenery.pasture.recent.has(stamp_id):return at
				break
	return Vector2.INF

func run():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://fieldglass34_%d.cfg"%Time.get_ticks_usec()
	await start()
	for key in ["class0","next","next","enter","world_open"]:await press(key)
	g.muted=true
	g.display16.adaptive=false
	probe=Previous.new()
	regions=[]
	for id in 36:
		if id not in AREAS:regions.append(id)
	extra_views=[]
	projection_gain=1.15
	caption="FIELDGLASS34"
	stamp="fieldglass"
	soil_switch="coppice34"
	shape_budget()
	_meshes()
	w.scenery.pasture.patches=probe
	w.scenery.pasture.recent.clear()
	lenses={}
	grade(1)
	for id in regions:
		if SHOW.has(id):continue
		var at:Vector2=await pick_field(id)
		verify(at.is_finite(),"find entrance to field "+str(id))
		if not at.is_finite():break
		lenses[id]=at
		await _showcase(id)
	verify(lenses.size()==19 and pair_count==19 and field_metres>10.,"nineteen independent approaches")
	if not OS.get_environment("TALES34_SHOTS").is_empty() and DisplayServer.get_name()!="headless":
		verify(pictures==38,"all paired frames")
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print(caption," ",checks," checks ",pair_count," pairs ",field_metres," metres ",pictures," pictures ",failures)
	quit(int(not failures.is_empty()))
