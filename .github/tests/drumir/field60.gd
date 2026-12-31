extends "field59.gd"

# Reuse the approach by touch, camera, plant budgets and Arkh checks.
var last_finish60:ShaderMaterial

func sample57(id:int,q:int):
	super.sample57(id,q)
	var chunk=w.chunks[w.cell(w.pos())].root
	var fern=chunk.get_node("Road34_fern") if id==8 else chunk.find_children("Road34_*","MultiMeshInstance3D",true,false)[0]
	verify(fern.material_override.get_shader_parameter("forest60")==(id==8),"local forest response")
	if last_finish60:
		verify(last_finish60.get_shader_parameter("canopy60")==0.,"release the previous finish")
		last_finish60=null
	if id==13 or q<2:
		verify(w.scenery._forest_finish60==null,"no new finish in Arkh or low profiles")
		return
	var finish:ShaderMaterial=g.hero.sculpt24.detail.material_override
	verify(finish==w.scenery._forest_finish60 and finish.get_shader_parameter("canopy60")>.9,"hero finish after profile switch")
	last_finish60=finish
	for kind in ["Birch","Spruce"]:
		var row=chunk.get_node(kind)
		var mat:ShaderMaterial=row.material_override
		verify(mat.get_shader_parameter("forest60") and not mat.get_shader_parameter("karst59"),"local tree material")
		verify(row.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_ON,"solid forest shadows")
		var foot:Vector3=mat.get_shader_parameter("hero59")
		verify(foot.distance_to(g.hero.global_position)<.12,"forest follows the walker")

func photo(label:String):
	if not label.begins_with("field57-08-"):
		await super.photo(label)
		return
	var title:=label.replace("field57","field60")
	# field59 also takes a Retro frame for labels ending in q3. Keep
	# this pair on the same tier until both images have been read.
	await super.photo(title+"-lit" if g.detail_quality()>=2 else title)
	if g.detail_quality()<2:return
	if DisplayServer.get_name()!="headless" and not OS.get_environment("TALES34_SHOTS").is_empty():
		await reflection60(title)
	if title.ends_with("q3"):
		profile59(0,1)
		await super.photo("field60-08-q0")
		profile59(3,1)

func reflection60(title:String):
	var frame:=root.get_texture().get_image()
	var pose:Transform3D=g.camera.global_transform
	var finish:ShaderMaterial=g.hero.sculpt24.detail.material_override
	var daylight:float=finish.get_shader_parameter("canopy60")
	finish.set_shader_parameter("canopy60",0.)
	await super.photo(title+"-control")
	finish.set_shader_parameter("canopy60",daylight)
	var control:=root.get_texture().get_image()
	var uv:Vector2=g.camera.unproject_position(g.hero.global_position+Vector3.UP)/g.hud.size
	var anchor:=Vector2i(uv*Vector2(frame.get_size()))
	var radius:=roundi(frame.get_height()*.07)
	var lit:=0
	for y in range(-radius,radius):
		for x in range(-radius,radius):
			var p:=anchor+Vector2i(x,y)
			if frame.get_pixelv(p).get_luminance()-control.get_pixelv(p).get_luminance()>.1:lit+=1
	print("FIELD60 ",title," at ",anchor," lifted ",lit)
	verify(pose==g.camera.global_transform and g.sun.shadow_enabled,"same forest lens and shadows")
	verify(lit>radius*radius*.08,"readable distant armour")

# An existing spruce at (589.18,149.92) crosses the camera-to-chest
# segment from this nearby point. Leave its shadow on in both frames.
func crown60(q:int):
	var title:="field60-spruce-q%d"%q
	var row=w.chunks[w.cell(w.pos())].root.get_node("Spruce")
	var pose:Transform3D=g.camera.global_transform
	await super.photo(title+"-view")
	var frame:=root.get_texture().get_image()
	var previous:int=row.cast_shadow
	row.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	await super.photo(title+"-control")
	var control:=root.get_texture().get_image()
	# Branches BEHIND the hero are visible between the cape and sword.
	# Derive the actual silhouette independently of those background pixels.
	var parts:={}
	for part in g.hero.find_children("*","GeometryInstance3D",true,false):
		if not part.is_visible_in_tree():continue
		parts[part]=part.cast_shadow
		part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	await super.photo(title+"-background")
	var background:=root.get_texture().get_image()
	for part in parts:part.cast_shadow=parts[part]
	row.cast_shadow=previous
	var uv:Vector2=g.camera.unproject_position(g.hero.global_position+Vector3.UP)/g.hud.size
	var anchor:=Vector2i(uv*Vector2(frame.get_size()))
	var radius:=roundi(frame.get_height()*.07)
	var centre:=0
	var silhouette:=0
	var obscured:=0
	var outer:=0
	for y in range(-3*radius,3*radius):
		for x in range(-3*radius,3*radius):
			var p:=anchor+Vector2i(x,y)
			var a:=frame.get_pixelv(p)
			var b:=control.get_pixelv(p)
			var changed:=absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b)>=.15
			if x*x+y*y>radius*radius:
				if changed:outer+=1
				continue
			if changed:centre+=1
			var c:=background.get_pixelv(p)
			if absf(c.r-b.r)+absf(c.g-b.g)+absf(c.b-b.b)<.24:continue
			silhouette+=1
			if changed:obscured+=1
	print("FIELD60 ",title," centre ",centre," outer ",outer," obscured ",obscured," of ",silhouette)
	verify(g.camera.global_transform==pose and g.sun.shadow_enabled,"same spruce lens and shadows")
	verify(silhouette>radius*radius*.25 and obscured<silhouette*.05 and outer>radius*radius,"clear hero framed by spruce")

func finish():
	if DisplayServer.get_name()!="headless" and not OS.get_environment("TALES34_SHOTS").is_empty():
		w.enter(Vector2(588.2188,148.2299))
		await process_frame
		g.update_camera(2.)
		g.hud.visible=false
		for q in [2,3]:
			profile59(q,1)
			await crown60(q)
		g.hud.visible=true
	await super.finish()
