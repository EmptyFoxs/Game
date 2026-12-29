extends "range34.gd"

# Campaign up to the north camp, then three separate open-world starts.
# Do not step the simulation between the three shots in a comparison.
const SEEDS:=[0,19,26]
var bridge_metres:=0.
var field_metres:=0.
var triplets:=0
var frames:=[0,0,0,0]

func grade(q:int):
	g.quality=q
	g.display16.shadow_mode=1
	g.tune_rendering()
	verify(g.detail_quality()==q and g.sun.shadow_enabled,"constant shadows")

func shoulders(simple,detail):
	verify(simple.runners==detail.runners,"same runners across all profiles")
	var counts:=PackedInt32Array([0,0,0,0])
	var previous:=[6.99,6.99]
	var gap:=0.
	for p:Vector2 in simple.runners:
		var dx:=p.x-Trail.center_x(p.y)
		var edge:=int(dx>0.)
		verify(absf(dx)>=1.179 and absf(dx)<=1.461 and Trail.distance_m(p)>=1.08,"roots outside every walking lane")
		verify(p.distance_squared_to(Vector2(simple.PIT.x,simple.PIT.z))>=simple.PIT_GAP_SQ,"clear of campfire")
		counts[edge+2*int(p.y<0.)]+=1
		if p.y<0.:
			gap=maxf(gap,-p.y-previous[edge])
			previous[edge]=-p.y
	for count in counts:verify(count>25,"two planted edges per bank")
	for stop:float in previous:gap=maxf(gap,23.09-stop)
	verify(gap<.28,"no bare strip on the northern approach")
	print("WOODLINE34 runners ",counts," maximum north interval ",gap)

func edges():
	var detail=g.abbey.get_node("Riverbank34")
	var simple=g.abbey.get_node("Brink34")
	grade(3)
	grade(1)
	shoulders(simple,detail)
	verify(simple.woodline==detail.woodline and simple.woodline.size()==46,"same fringe across all profiles")
	var n:=0
	for p in simple.woodline:
		verify(Trail.distance_m(p)>1.85 and not g.in_bounds(p),"keep routes clear "+str(p))
		for fire in g.abbey.BRAZIERS:verify(p.distance_to(fire)>.52,"no torch overlap "+str(p))
	for tier in [1,2,3]:
		grade(tier)
		var layer=simple if tier==1 else detail
		var roots:PackedVector2Array=simple.feet if tier==1 else detail.verge_points
		var mesh_names:=["June","October","Wayside"] if tier==1 else ["MeadowSouth","MeadowNorth"]
		if tier==3:mesh_names.append_array(["UltraSouth","UltraNorth"])
		var triangles:=0
		for id in mesh_names:
			var batch=layer.get_node(id)
			verify(not batch.cast_shadow and batch.is_visible_in_tree(),"active non-shadowing fringe")
			triangles+=int(batch.mesh.surface_get_array_index_len(0)/3)
			if id=="Wayside":continue
			var clear:=true
			for v:Vector3 in batch.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				if v.y<.025 or v.y>1.:continue
				if Vector2(v.x,v.z).distance_squared_to(Vector2(simple.PIT.x,simple.PIT.z))<.55:
					clear=false
					break
			verify(clear,"leaves through coals "+id)
		verify(triangles<(22000 if tier==1 else 90000),"phone budget")
		for p in roots:
			if p.distance_squared_to(Vector2(simple.PIT.x,simple.PIT.z))<simple.PIT_GAP_SQ:
				verify(false,"growth through hearth")
				break
		# New windows span the outermost 60 cm of turf, out to
		# 11.13 m from centre. Keep gate areas in the measurement.
		var blank:=0
		var least:=999
		var arms:PackedVector2Array=roots+layer.woodline
		for bank in [1,-1]:
			var rim:=9.12 if bank>0 else 11.13
			for sign_x in [-1,1]:
				for i in (7 if bank>0 else 9):
					var count:=0
					var extra:=0
					for p in arms:
						if p.y*bank<6.5+2.*i or p.y*bank>=8.5+2.*i:continue
						if rim-p.x*sign_x>=.6:continue
						count+=1
						if p in layer.woodline:extra+=1
					if count==extra:blank+=1
					n+=1
					least=mini(least,count)
					verify(count>0,"bare outer verge "+str([tier,sign_x,bank,i]))
		print("WOODLINE34 tier ",tier," colonies ",layer.woodline.size()," base gaps ",blank," final minimum ",least," triangles ",triangles)
	verify(n==96,"both banks and edges in each tier")
	grade(0)
	verify(not detail.is_visible_in_tree() and not simple.get_node("Wayside").is_visible_in_tree() and not simple.get_node("June").is_visible_in_tree(),"retro")
	grade(1)

func in_shot(foot:Vector3)->bool:
	if not g.camera.is_position_in_frustum(foot):return false
	var uv:Vector2=g.camera.unproject_position(foot)/g.hud.size
	return Rect2(.03,.04,.94,.92).has_point(uv)

func count_scene(tier:int,province:int)->Vector3i:
	var tally:=Vector3i.ZERO
	if province<0:
		var detail=g.abbey.get_node("Riverbank34")
		var simple=g.abbey.get_node("Brink34")
		var roots:PackedVector2Array=simple.feet if tier==1 else detail.verge_points
		for p in roots:
			if in_shot(Vector3(p.x,0.,p.y)):tally.x+=1
		for p in simple.woodline:
			if in_shot(Vector3(p.x,0.,p.y)):tally.y+=1
		for p in simple.runners:
			if in_shot(Vector3(p.x,.16,p.y)):tally.z+=1
		verify(tally.z>0,"shoulder in campaign view")
		return tally
	for k in w.chunks:
		var key:int=w.SEED+(k.x+27)*901+(k.y+27)*82117
		if not w.scenery.pasture.recent.has(key):continue
		var data:Dictionary=w.scenery.pasture.recent[key]
		if data.key[3]!=province:continue
		var rows:Array=w.chunks[k].root.find_children("Road34_*","MultiMeshInstance3D",true,false)
		rows.append_array(w.chunks[k].root.find_children("Outwash34","MultiMeshInstance3D",true,false))
		for row in rows:
			var extra:bool=row.name=="Outwash34"
			var group:Array=data.fill if extra else data.draw[String(row.name).trim_prefix("Road34_")]
			var limit:int=row.multimesh.visible_instance_count
			for i in limit:
				var foot:Vector3=row.global_transform*group[i].origin
				var distance:float=foot.distance_to(g.hero.position)
				if distance>13. or not in_shot(foot):continue
				tally.x+=1
				if extra:tally.y+=1
				if distance>6.:tally.z+=1
	return tally

func compare(tag:String,province:int,clean:bool):
	g.update_camera(2.)
	var pose:Transform3D=g.camera.global_transform
	var foot:Vector2=w.pos()
	var lenses:=[]
	var last:=Vector3i.ZERO
	g.hud.visible=not clean
	for tier in [1,2,3]:
		grade(tier)
		var seen:=count_scene(tier,province)
		lenses.append(seen)
		frames[tier]+=seen.y
		verify(seen.x>=last.x and seen.y>=last.y,"same lens and nested cover "+tag)
		verify(seen.x>0 and seen.y>0,"growth in camera "+tag)
		if province>=0:verify(seen.z>0,"distant field "+tag)
		last=seen
		await photo("woodline-"+tag+"-"+str(tier))
		verify(w.pos()==foot and g.camera.global_transform==pose,"fixed actor and view "+tag)
	g.hud.show()
	print("WOODLINE34 ",tag," here ",foot," HUD ",not clean," frustum (base, colonies, runners) or (all, extra, beyond 6m) ",lenses)
	triplets+=1
	grade(1)

func bank_walk():
	await enter_trail(0)
	await press("meet")
	tick(390)
	await press("accept")
	fight(0)
	verify(g.page=="perks","crossing ready")
	if g.page!="perks":return
	await press("gift0")
	edges()
	for j in posmod(4-g.zoom_mode,g.ZOOM.size()):g.command("zoom")
	for i in Trail.WALK.size():
		var target:Vector2=Trail.WALK[i]
		for j in 235:
			var from:Vector2=w.pos()
			if from.distance_to(target)<.4 or g.hp<=0 or g.page!="":break
			if j%4==0:
				g.update_camera(DT*4.)
				drive(from.direction_to(target))
				if g.hp<g.max_hp*.61 and g.cooldown[4]<=0.:skill(4)
			g.step(DT)
			var step_len:float=from.distance_to(w.pos())
			bridge_metres+=step_len
			verify(step_len<.52 and not w.active and g.in_bounds(w.pos(),.345),"campaign motion")
		drive(Vector2.ZERO)
		verify(g.page=="" and g.hp>0 and w.pos().distance_to(target)<.45,"reach "+str(target))
		if i in [0,1,5,7]:await compare("trail-%d"%i,-1,i in [0,7])
		if not failures.is_empty():return
	for q in [1,2,3]:verify(frames[q]>0,"outer edge in campaign camera")
	await press("pause")
	await press("home")
	await press("world_open")
	verify(w.active,"continent")

func field_walk(id:int):
	var target:Vector2=LOOK[id]
	w.enter(target)
	await process_frame
	var here:Vector2=w.pos()
	for j in posmod(4-g.zoom_mode,g.ZOOM.size()):g.command("zoom")
	g.update_camera(2.)
	var axis:=Vector2.ZERO
	for d:Vector2i in DIR:
		var dest:=here+Vector2(d)*2.7
		if w.clear(here,dest,.41) and w.data.land(dest):
			axis=Vector2(d)
			break
	verify(not axis.is_zero_approx() and here.distance_to(target)<3.,"field start "+str(id))
	for frame in 20:
		if frame%4==0:drive(axis)
		var before:Vector2=w.pos()
		g.step(DT)
		verify(before.distance_to(w.pos())<.47 and g.page=="","phone input")
	drive(Vector2.ZERO)
	var metres:=here.distance_to(w.pos())
	verify(metres>.44 and w.data.land(w.pos()) and g.hud.touch,"walk on land")
	field_metres+=metres
	await compare("area-%02d"%id,id,id==19)

func run():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://woodline34_%d.cfg"%Time.get_ticks_usec()
	await start()
	for key in ["class0","next","next","enter"]:await press(key)
	g.muted=true
	g.display16.adaptive=false
	await bank_walk()
	if failures.is_empty():
		for id in SEEDS:await field_walk(id)
	verify(triplets==7 and bridge_metres>35.,"four crossing and three field views")
	if not OS.get_environment("TALES34_SHOTS").is_empty() and DisplayServer.get_name()!="headless":
		verify(pictures==21,"complete profile sets")
	print("WOODLINE34 ",bridge_metres," m in campaign, ",field_metres," m after three field starts")
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("WOODLINE34 ",checks," checks ",pictures," shots ",failures," failures")
	quit(int(not failures.is_empty()))
