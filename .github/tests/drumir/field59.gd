extends "field58.gd"

# Keep both original fieldglass cameras, touch approaches and geometry checks.
# Only the Arkh outcrops and ridges need the focal point on all four tiers.
const GAPS59:=[Vector2(-645.,-91.31581),Vector2(-649.,-102.2676)]
const START59:=[Vector2(-643.4692,-87.1658),Vector2(-647.4745,-98.1176)]

func inspect59():
	var shared:ShaderMaterial
	var count:=0
	for key in w.chunks:
		var chunk=w.chunks[key].root
		var rows=chunk.find_children("Outcrop_karst*","MultiMeshInstance3D",true,false)
		rows.append_array(chunk.find_children("Ridge","MultiMeshInstance3D",true,false))
		if w.region(Vector2(key)*w.CELL)!=13:continue
		for row in rows:
			var mat:ShaderMaterial=row.material_override
			if not shared:shared=mat
			verify(mat==shared and mat.get_shader_parameter("karst59"),"shared sight material")
			verify(row.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_ON,"solid shadow caster")
			count+=1
	verify(count>0,"rocks in the loaded Arkh cells")
	if not shared:return
	var foot:Vector3=shared.get_shader_parameter("hero59")
	print("FIELD59 rocks ",count," foot ",foot," actor ",g.hero.global_position)
	verify(foot.distance_to(g.hero.global_position)<.12,"sight line tracks the moving hero")

func sample57(id:int,q:int):
	super.sample57(id,q)
	if id==13:inspect59()
	var row=w.chunks[w.cell(w.pos())].root.find_children("Road34_*","MultiMeshInstance3D",true,false)[0]
	verify(not row.material_override.get_shader_parameter("karst59"),"grass remains independent")

func profile59(q:int,shadows:int):
	g.quality=q
	g.display16.shadow_mode=shadows
	g.tune_rendering()
	verify(g.detail_quality()==q and g.sun.shadow_enabled==(shadows>0),"independent shadows")

# In a rendered run, compare the hero with and without the occluding rock.
# Keep shadows, the background ridge, hero, HUD, light and camera unchanged.
func compare59(label:String):
	if DisplayServer.get_name()=="headless" or OS.get_environment("TALES34_SHOTS").is_empty():return
	var frame:=root.get_texture().get_image()
	var rock=w.chunks[w.cell(w.pos())].root.get_node("Outcrop_karst0")
	var pose:Transform3D=g.camera.global_transform
	var previous:int=rock.cast_shadow
	rock.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	await super.photo(label+"-control")
	rock.cast_shadow=previous
	var control:=root.get_texture().get_image()
	verify(pose==g.camera.global_transform,"matched reference camera")
	var uv:Vector2=g.camera.unproject_position(g.hero.global_position+Vector3.UP)/g.hud.size
	var anchor:=Vector2i(uv*Vector2(frame.get_size()))
	var changed:=0
	var centre:=0
	var radius:=roundi(frame.get_height()*.07)
	for y in range(-3*radius,3*radius):
		for x in range(-3*radius,3*radius):
			var p:=anchor+Vector2i(x,y)
			var a1:=frame.get_pixelv(p)
			var a2:=control.get_pixelv(p)
			if absf(a1.r-a2.r)+absf(a1.g-a2.g)+absf(a1.b-a2.b)<.15:continue
			changed+=1
			if x*x+y*y<=radius*radius:centre+=1
	print("FIELD59 ",label," centre ",anchor," delta ",centre," wider ",changed)
	verify(changed>radius*radius,"foreground rock visible outside silhouette")
	verify(centre<radius*radius*.08,"unobstructed hero")

func photo(label:String):
	var name:=label.replace("field57","field59")
	await super.photo(name)
	if name.begins_with("field59-13-"):await compare59(name)
	if name.ends_with("q3"):
		profile59(0,1)
		var retro:=name.trim_suffix("q3")+"q0"
		await super.photo(retro)
		if name.begins_with("field59-13-"):
			await compare59(retro)
			for shadows in [0,2]:
				profile59(0,shadows)
				inspect59()
				await super.photo(retro+"-s%d"%shadows)
		profile59(3,1)

# Distinct roots in visible batches, not a measurement of on-screen pixels.
func nearby59(spot:Vector2)->int:
	var found:=0
	for key in w.chunks:
		var chunk=w.chunks[key].root
		var rows=chunk.find_children("Road34_*","MultiMeshInstance3D",true,false)
		rows.append_array(chunk.find_children("Outwash34","MultiMeshInstance3D",true,false))
		for row in rows:
			if not row.is_visible_in_tree():continue
			var centre:Vector3=row.global_transform*row.get_aabb().get_center()
			if row.visibility_range_end>0. and centre.distance_to(g.camera.global_position)>row.visibility_range_end:continue
			# The headless renderer may return identity instance transforms.
			# Use the same source as the uploaded buffer and check the count.
			var stamp_id:int=w.SEED+(key.x+27)*901+(key.y+27)*82117
			var entry:Dictionary=w.scenery.pasture.recent[stamp_id]
			var kind:=String(row.name).trim_prefix("Road34_")
			var items:Array=entry.fill if kind=="Outwash34" else entry.draw[kind]
			verify(items.size()==row.multimesh.instance_count,"neighbouring batch size")
			for i in row.multimesh.visible_instance_count:
				var p:Vector3=row.global_transform*items[i].origin
				if Vector2(p.x,p.z).distance_to(spot)<=2.5:found+=1
	return found

func finish():
	for n in GAPS59.size():
		profile59(n,1)
		w.enter(START59[n])
		await process_frame
		g.update_camera(2.)
		var origin:Vector2=w.pos()
		for j in 20:
			if j%4==0:drive(Vector2.LEFT)
			tick(1)
		drive(Vector2.ZERO)
		g.update_camera(2.)
		verify(w.region(w.pos())==13 and w.pos().distance_to(origin)>.5,"adjacent camera on foot")
		inspect59()
		var pose:Transform3D=g.camera.global_transform
		var counts:=[]
		g.hud.visible=false
		for q in [0,1,2,3]:
			profile59(q,1)
			counts.append(nearby59(GAPS59[n]))
			await super.photo("field59-gap%d-q%d"%[n,q])
		g.hud.visible=true
		print("FIELD59 gap ",n," position ",w.pos()," roots ",counts)
		verify(counts[0]==0 and counts[1]>0 and counts[2]>=counts[1] and counts[3]>=counts[2],"Retro and neighbouring plots")
		verify(pose==g.camera.global_transform,"fixed adjacent camera")
	await super.finish()
