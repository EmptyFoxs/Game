extends "world34.gd"
# The twelve settlements outside Places.CITIES. Distinct outdoor starts
# allow us to compare the same actual approach in each, not a simulated
# turntable or a claim that one hero walked the entire world in one trip.
const Places=preload("res://wild/places.gd")
const Outposts=preload("res://wild/places/outposts34.gd")
const Roads=preload("res://bank34/roads.gd")
const APPROACH:={
	1:[Vector2(0,-11),Vector2(1.98,-5.)],2:[Vector2(0,13),Vector2(2.038,7.6)],
	4:[Vector2(0,-14),Vector2(-2.41,-7.7)],6:[Vector2(0,-12),Vector2(-2.17,-7.1)],
	7:[Vector2(0,-19),Vector2(-1.07,-12.036)],8:[Vector2(0,13),Vector2(-2.095,4.5)],
	12:[Vector2(0,-13),Vector2(-2.05,-7.81)],13:[Vector2(0,13),Vector2(2.476,7.12)],
	15:[Vector2(0,-12),Vector2(1.78,-4.91)],17:[Vector2(0,12),Vector2(2.279,7.614)],
	19:[Vector2(0,-12),Vector2(1.9,-4.75)],20:[Vector2(0,-14),Vector2(-2.19,-8.47)]}
var faces:={}
var canopies:={}
var old_models:={}
var shots:=0
var metres:=0.
var peak:=[0,0,0,0]
var delta:=[0,0,0,0]
var missing:=[]
var reserve:=INF
var farthest:=0.
var nearest:=INF
var tests:=0
var returns:=0

func select_profile(q:int,shadow:int):
	g.quality=q
	g.display16.shadow_mode=shadow
	g.tune_rendering()
	verify(g.detail_quality()==q and g.sun.shadow_enabled==(shadow>0),"independent quality settings")

func profile(id:int,town,building,solids:Array):
	var lot:int=Outposts.LOT[id]
	var kind:String=Places.PLANS[id].split(" ")[lot]
	var radius:float=Places.RADIUS[kind]
	var contact:=false
	for obstacle:Vector3 in solids:
		var pos:Vector3=building.global_position
		if Vector2(pos.x-obstacle.x,pos.z-obstacle.y).length()<.002 and absf(obstacle.z-radius*building.scale.x)<.002:
			contact=true
			break
	verify(contact,"unchanged blocker "+str(id))
	var original:Mesh=building.original
	var baseline:int=original.surface_get_array_index_len(0)/3
	var shape:=hash(original.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
	if not old_models.has(shape):old_models[shape]=[]
	old_models[shape].append(id)
	var transform:Transform3D=building.global_transform
	var count:int=town.get_child_count()
	var before:=solids.duplicate(true)
	var shadow=building.cast_shadow
	var lower:Mesh
	var upper:Mesh
	for q in [0,1,2,3,0,3]:
		select_profile(q,(id+q)%3)
		verify(building.global_transform==transform and solids==before,"fixed foundation "+str(id))
		verify(building.material_override==town.get_node("Arrival").material_override,"same cutaway material")
		verify(town.get_child_count()==count and not building.get_child_count() and building.cast_shadow==shadow,"one draw and same shadow pass")
		var model:Mesh=building.mesh
		var amount:int=model.surface_get_array_index_len(0)/3
		peak[q]=maxi(peak[q],amount)
		delta[q]=maxi(delta[q],amount-baseline)
		verify(model.get_surface_count()==1 and amount<=(2000 if q==1 else 2700),"triangle budget "+str([id,q,amount]))
		if q==0:
			verify(model==original,"Retro model "+str(id))
			continue
		if q==3:
			verify(model==upper and model!=lower,"warm re-use "+str(id))
			continue
		if q==1:lower=model
		else:upper=model
		var data:=model.surface_get_arrays(0)
		var vertices:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
		var code:=hash(vertices)
		verify(not faces.has(code) and code!=shape,"unique topology "+str(id))
		faces[code]=id
		verify(model.get_aabb().end.y>3.65 and model.get_aabb().end.y<7. and model.get_aabb().position.y<.06,"ground and skyline")
		var finite:=true
		var reach:=0.
		var local_min:=INF
		var finish:={}
		var k:Vector2i=w.data.CELLS[id]
		var field:int=w.scenery.roads.cells[k]
		var edges:Vector4=w.scenery.roads.edges(k)
		for j in vertices.size():
			var point:=vertices[j]
			var world:Vector3=building.transform*point
			var normal:Vector3=data[Mesh.ARRAY_NORMAL][j]
			finite=finite and point.is_finite() and normal.is_finite() and absf(normal.length()-1.)<.01
			reach=maxf(reach,Vector2(point.x,point.z).length())
			local_min=minf(local_min,Roads.distance(Vector2(world.x,world.z),field,edges,true))
			finish[roundi(data[Mesh.ARRAY_TEX_UV][j].x)]=true
		reserve=minf(reserve,radius-reach)
		nearest=minf(nearest,local_min)
		verify(finite and reach<=radius+.0001,"no contact overhang "+str([id,q,reach,radius]))
		verify(local_min>1.34,"clear tread "+str([id,local_min]))
		verify(finish.size()>=3 and not finish.has(4),"materials without extra glow "+str(id))
		if q==2:
			var summit:=PackedVector3Array()
			for p in vertices:
				if p.y>2.81:summit.append(p)
			verify(summit.size()>33 and not canopies.has(hash(summit)),"distinct roof "+str(id))
			canopies[hash(summit)]=id
	return upper

func move(to:Vector2):
	for i in 270:
		var before:Vector2=w.pos()
		if before.distance_to(to)<.31:break
		if i%4==0:
			g.update_camera(DT*4.)
			drive(before.direction_to(to))
		g.step(DT)
		var dist:=before.distance_to(w.pos())
		metres+=dist
		verify(g.hp>0 and g.page=="" and dist<.52 and w.active,"touch walk")
	drive(Vector2.ZERO)
	for i in 8:g.step(DT)
	g.update_camera(2.)
	return w.pos().distance_to(to)<.68

func photo(label:String):
	var out:=OS.get_environment("TALES34_SHOTS")
	if out.is_empty() or DisplayServer.get_name()=="headless":return
	root.disable_3d=false
	g.hud.queue_redraw()
	for j in 2:
		await process_frame
		await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	verify(image.save_webp(out.path_join("outpost-"+label+".webp"),false,.93)==OK,"camera "+label)
	root.disable_3d=true
	shots+=1

func enter(id:int):
	var c:Vector2=w.data.center(id)
	var from:Vector2=c+APPROACH[id][0]
	var via:Vector2=c+APPROACH[id][1]
	w.enter(from)
	await process_frame
	var hub=w.chunks[w.data.CELLS[id]]
	var town=hub.root
	var building=town.get_node("Outpost34")
	verify(building.area==id and town.find_children("Outpost34","MeshInstance3D",true,false).size()==1,"one local site")
	var high:Mesh=profile(id,town,building,hub.solid)
	select_profile(3,1+(id%2))
	var zoom:=0 if id in [2,4,7,12,13,15,20] else 1
	for j in posmod(zoom-g.zoom_mode,g.ZOOM.size()):g.command("zoom")
	var start_at:Vector2=w.pos()
	g.update_camera(2.)
	var arrived:bool=move(via)
	var reference:Vector3=building.global_transform*building.mesh.get_aabb().get_center()
	var screen:Vector2=g.camera.unproject_position(reference)/g.hud.size
	var range_m:float=w.pos().distance_to(g.xz(reference))
	farthest=maxf(farthest,range_m)
	print("OUTPOST34 ",id," ",w.hub_name(id)," start ",start_at-c," approach ",w.pos()-c," target ",via-c," on screen ",screen," range ",snappedf(range_m,.01)," ready ",arrived)
	verify(arrived and w.valid(w.pos(),.34) and w.data.land(w.pos()) and g.hud.touch,"walk up "+str(id))
	verify(Rect2(.12,.118,.763,.694).has_point(screen) and g.camera.is_position_in_frustum(reference) and range_m<7.,"in frame "+str(id))
	var eye:Transform3D=g.camera.global_transform
	var anchor:Vector2=w.pos()
	building.mesh=building.original
	await photo("%02d-before"%id)
	building.mesh=high
	await photo("%02d-after"%id)
	verify(g.camera.global_transform==eye and w.pos()==anchor,"same view "+str(id))
	var back:bool=move(start_at)
	verify(back,"walk back "+str(id))
	if back:returns+=1
	tests+=1

func run():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://outposts34_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.draft.preset()
	g.command("enter")
	g.display16.adaptive=false
	select_profile(0,0)
	g.command("world_open")
	for id in 36:
		if id not in Places.CITIES:missing.append(id)
	verify(missing==Outposts.LOT.keys() and missing==APPROACH.keys(),"only the twelve non-civic sites")
	for id in missing:await enter(id)
	verify(faces.size()==24 and canopies.size()==12 and tests==12 and returns==12,"local facades and roofs")
	verify(old_models.get(2186158518,[]).size()==7,"seven identical previous tents")
	verify(metres>120.,"round trips")
	if not OS.get_environment("TALES34_SHOTS").is_empty() and DisplayServer.get_name()!="headless":
		verify(shots==24,"complete pairs")
	print("OUTPOST34 ",tests," entries ",returns," returns ",snappedf(metres,.01),"m, peak ",peak," delta ",delta,
		" min tread ",snappedf(nearest,.01)," reserve ",snappedf(reserve,.001)," farthest ",snappedf(farthest,.01))
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("OUTPOST34 ",checks," checks ",shots," shots ",failures.size()," failures")
	quit(int(not failures.is_empty()))
