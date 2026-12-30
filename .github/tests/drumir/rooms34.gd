extends "halls34.gd"

const SPACES=["forge","temple","castle","market","cellar","house","inn"]
var served:=0
var returns:=0
var resets:=0
var max_faces:=0
var thresholds:=0
var local_marks:={}
var bay_profiles:={"forge":{},"cellar":{}}
var peak_bay:=0

func check_bays(id:int,k:String,layer):
	var stamps:=[]
	var first:=0 if k=="forge" else 2
	for slot in range(first,first+2):
		var prop:MeshInstance3D=l.root.get_node("TradeBay"+str(slot))
		var m:=prop.mesh
		var data=m.surface_get_arrays(0)
		var tris:int=m.surface_get_array_index_len(0)/3
		peak_bay=maxi(peak_bay,tris)
		verify(m.get_surface_count()==1 and tris>0 and tris<900,"trade bay faces "+str(tris))
		var verts:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
		var bins:=PackedInt32Array()
		bins.resize(14)
		var good:=true
		var bounds:=Rect2()
		for rect:Rect2 in l.data.walls:
			if rect.get_center().is_equal_approx(Vector2(prop.position.x,prop.position.z)):bounds=rect
		for i in verts.size():
			var p:Vector3=verts[i]
			var j:=clampi(int((p.x+1.)*7.),0,13)
			bins[j]=maxi(bins[j],roundi(p.y*6.))
			var world:=prop.transform*p
			if not bounds.has_point(Vector2(world.x,world.z)) or p.y<-.01 or p.y>3.15 or not data[Mesh.ARRAY_NORMAL][i].is_normalized():good=false
		verify(good,"trade bay within existing wall "+str(id)+k+str(slot))
		stamps.append(bins)
	var key:=str(stamps)
	verify(not bay_profiles[k].has(key),"repeated silhouette "+str(id)+k)
	bay_profiles[k][key]=id
	verify(layer.dust.r<.65 and layer.dust.g<.65 and layer.dust.b<.65,"low tier paving albedo")

func check_art(id:int,k:String):
	if k=="inn":return
	var layer=l.root.get_node_or_null("Thresholds34")
	verify(layer!=null and layer.visible and layer.region==id and layer.room==k,"active detail "+str(id)+k)
	if layer==null or not layer.detail:return
	thresholds+=1
	var model=layer.detail.mesh
	var faces:int=model.surface_get_array_index_len(0)/3
	max_faces=maxi(max_faces,faces)
	verify(faces>90 and faces<4700 and model.get_surface_count()==1,"one small local batch %s %d"%[k,faces])
	var box:AABB=model.get_aabb()
	verify(box.size.is_finite() and box.position.y>=-.08 and box.end.y<4.5,"bounded "+str(box))
	if k=="city":verify(layer.doors.size()==12,"twelve facades")
	else:
		var class_id:=["forge","cellar","market","house","temple","castle"].find(k)+1
		var material:ShaderMaterial=layer.floor_material
		verify(material.get_shader_parameter("work_floor")==class_id,"local wear "+k)
		var sign_id:String=layer.theme
		var mark:String=preload("res://districts/provenance34.gd").TYPES[sign_id]
		local_marks[mark]=true
		var data=model.surface_get_arrays(0)
		var clean:=true
		for n in data[Mesh.ARRAY_NORMAL]:
			if not n.is_finite() or not n.is_normalized():clean=false
		verify(clean,"finite normals "+k)
	if k in bay_profiles:check_bays(id,k,layer)
	if id%7!=SPACES.find(k) and k!="city":return
	var tint=layer.floor_material.get_shader_parameter("dust") if k!="city" else null
	for q in [0,1,2,3]:
		_switch(q)
		verify(layer.visible==(q>=2) and layer.detail.mesh==model,"quality toggles without mesh churn")
		if k!="city":verify(layer.floor_material.get_shader_parameter("dust")== (layer.dust if q<=1 else tint),"restore finish")

func check_route(id:int,k:String):
	var where:="%d/%s"%[id,k]
	await visit(k)
	if not failures.is_empty():return
	verify(l.region==id and l.kind==k and l.sites.has(k) and l.sites.has("exit"),where+" entry")
	if not failures.is_empty():return
	check_art(id,k)
	await _interact(k,"life")
	verify(g.life.city==id and g.life.page==k,where+" service")
	await button("life_back")
	served+=1
	if not failures.is_empty():return
	if id%7==SPACES.find(k):
		await shot("area-room-%02d-%s"%[id,k])
		var point:Vector2=l._pos()
		await button("pause")
		await button("title")
		await finish()
		await start()
		l=g.locals
		await button("continue")
		verify(l.kind==k and l.region==id and l._pos().distance_to(point)<.06,where+" checkpoint")
		resets+=1
	await visit("exit")
	verify(l.kind=="city" and l.near(k) and l.region==id,where+" return")
	returns+=1

func run():
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://rooms34_%d.cfg"%Time.get_ticks_usec()
	root.disable_3d=true
	await start()
	l=g.locals
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:
		await button(key)
	for id in 36:
		if not failures.is_empty():break
		# One starting point per district. No direct entry into the buildings.
		l.enter(id,"city")
		await process_frame
		check_art(id,"city")
		for k in SPACES:
			if not failures.is_empty():break
			await check_route(id,k)
		print("ROOMS34 district ",id," served ",served," resets ",resets)
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	verify(bay_profiles.forge.size()==36 and bay_profiles.cellar.size()==36,"distinct pairs in 72 rooms")
	print("ROOMS34 trade bays max faces ",peak_bay)
	verify(local_marks.size()==9,"nine regional signs")
	if not shots.is_empty() and DisplayServer.get_name()!="headless":verify(captured==72,"all 36 pairs")
	verify(thresholds==252 and returns==252 and served==252 and resets==36,"all 36 x 7 services, interiors, returns")
	print("ROOMS34 checks ",checks," max faces ",max_faces," served ",served," returns ",returns," restored ",resets," steps ",steps," taps ",taps," failures ",failures)
	quit(int(not failures.is_empty()))
