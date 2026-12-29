extends "arsenal.gd"

# Main world, actual attack controller, separate deterministic placements
# for a gate portrait, a bridge cast and a normal field view. No save import.
var folder:=OS.get_environment("TALES34_SHOTS")
var count:=0
var key:=""
var probes:=[]
var peak_torso:=0
var budget:={}

func shot(label:String):
	if folder=="" or DisplayServer.get_name()=="headless":return
	root.disable_3d=false
	for frame in 2:
		await process_frame
		await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	check(img!=null and not img.is_empty(),"empty frame")
	if img and not img.is_empty():
		var path:=folder.path_join("yoke-%s-%s.webp"%[key,label])
		check(img.save_webp(path,false,.96)==OK,path)
		count+=1
	root.disable_3d=true

func portrait(label:String,focus:Vector3,offset:Vector3):
	var target:Vector3=game.hero.global_transform*focus
	game.camera.fov=32.
	game.camera.global_position=target+game.hero.global_basis*offset
	game.camera.look_at(target)
	await shot(label)

func inspect_skin(a):
	var garment:MeshInstance3D=a.sculpt24.detail
	var mesh:=garment.mesh
	var triangles:int=mesh.surface_get_array_index_len(0)/3
	peak_torso=maxi(peak_torso,triangles)
	check(mesh.get_surface_count()==1 and triangles<24000,"one skinned surface, up to 24k triangles")
	var v:=mesh.surface_get_arrays(0)
	var skin:=garment.skin
	var side:={}
	probes.clear()
	for i in v[0].size():
		var w:float=v[Mesh.ARRAY_WEIGHTS][4*i+1]
		if w<.0001:continue
		var chest:int=v[Mesh.ARRAY_BONES][4*i]
		var arm:int=v[Mesh.ARRAY_BONES][4*i+1]
		var tag:=skin.get_bind_name(arm)
		check(tag in [&"upperarm.r",&"upperarm.l"] and skin.get_bind_name(chest)==&"chest","only bind shoulder panels")
		check(w<.47 and absf(w+v[Mesh.ARRAY_WEIGHTS][4*i]-1.)<.001,"normalized shirt weights")
		var p:Vector3=v[0][i]
		check(p.is_finite() and v[Mesh.ARRAY_NORMAL][i].is_normalized(),"finite shirt coordinates")
		side[tag]=side.get(tag,0)+1
		if tag==&"upperarm.r" and w>.36:
			probes.append([skin.get_bind_pose(chest)*p,skin.get_bind_pose(arm)*p,w])
	check(side.get(&"upperarm.l",0)>140 and side.get(&"upperarm.r",0)>140 and not probes.is_empty(),"articulated on both sides")

func count_chest(item:MeshInstance3D)->int:
	var n:=0
	for surface in item.mesh.get_surface_count():
		var v:=item.mesh.surface_get_arrays(surface)
		var ids:PackedInt32Array=v[Mesh.ARRAY_INDEX]
		if ids.size()<=3:continue
		for k in range(0,ids.size(),3):
			if item.skin.get_bind_name(v[Mesh.ARRAY_BONES][ids[k]*4])==&"chest":n+=1
	return n

func switch(q:int):
	var a=game.hero
	var before:PackedVector3Array=a.blade_points()
	game.quality=q
	game.display16.reset()
	game.tune_rendering()
	check(q==game.detail_quality() and before==a.blade_points(),"quality must preserve hand sockets")
	var raw:MeshInstance3D=a._parts[0]
	var old:=raw.get_parent().get_node_or_null("CourtMantle")
	var fitted:=q>=2
	check((old!=null and old.visible)==(q==1),"only standard retains the original shoulder shell")
	check((count_chest(raw)==0)==fitted,"old chest restored on both fallback tiers")
	check((count_chest(a._detail)<100)==fitted,"old fringe restored on both fallback tiers")
	check(is_instance_valid(a.sculpt24.detail)==fitted and is_instance_valid(a.cape28)==fitted,"live wardrobe")
	var faces:=0
	var draws:=0
	for part in a._parts:
		if part.visible:
			for i in part.mesh.get_surface_count():
				draws+=1
				faces+=part.mesh.surface_get_array_index_len(i)/3
	budget[q]=[draws,faces]
	if fitted:
		check(draws<=17 and faces<95000,"field costume triangle budget")
		inspect_skin(a)

func sample()->PackedVector3Array:
	var rig:Skeleton3D=game.hero._rig
	var rel:=rig.get_bone_global_pose(rig.find_bone("chest")).affine_inverse()*rig.get_bone_global_pose(rig.find_bone("upperarm.r"))
	var out:=PackedVector3Array()
	for p in probes:out.append(p[0].lerp(rel*p[1],p[2]))
	return out

func trial(job:int):
	key="mage" if job==1 else "duelist"
	seed(117)
	game=load("res://world.tscn").instantiate()
	game.save_path="user://yoke_%d.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.sound.set_enabled(false)
	game.draft.job=job
	game.draft.preset()
	game.draft.race=0
	game.draft.dye=job
	game.command("enter")
	game.display16.adaptive=false
	game.display16.shadow_mode=2
	game.quality=3
	game.display16.reset()
	game.hud.get_parent().hide()
	game.town.last_position=Vector2(18.,1.25)
	game.spawn_stage(0,true)
	game.watch.elapsed=528.-game.wild.travel_time
	game.watch.tick(.001)
	game.tune_rendering()
	for i in 48:game.hero.pose(HZ,"idle",0.)
	check(game.hero._job==job and game.in_city,"portrait at gate")
	var fov:float=game.camera.fov
	await portrait("front",Vector3(.06,1.42,-.11),Vector3(1.69,.325,-1.96))
	game.quest_taken=true
	game.spawn_stage(1)
	game.hero.position=Vector3(-.34,0,5.22)
	game.tune_rendering()
	game.begin_swing(game.xz(game.hero.position).direction_to(game.xz(game.foes[0].node.position)))
	var dt:float=game.length_sec/72.
	switch(3)
	var first:=sample()
	var prev:=first
	var move:=0.
	var jump:=0.
	var release:=false
	for i in 96:
		game.step(dt)
		if game.hero_hit.done:release=true
		if i==30:
			var saved:=sample()
			for q in [2,0,1,3]:switch(q)
			check(saved==sample(),"switch mid-swing")
		var at:=sample()
		for k in at.size():
			move=maxf(move,at[k].distance_to(first[k]))
			jump=maxf(jump,at[k].distance_to(prev[k]))
		prev=at
		if i in [18,39,62]:
			await portrait("swing%02d"%i,Vector3(.38,1.30,-.39),Vector3(2.25,.19,-.39))
		if i==41:
			game.hud.get_parent().show()
			game.camera.fov=fov
			game.update_camera(1.)
			await shot("battle")
			game.hud.get_parent().hide()
	check(release and game.state=="idle","released and returned")
	check(move>.006 and move<.29 and jump<.075,"sleeve bends relative to chest, no popping")
	var w=game.wild
	w.enter(w.center(0)+w.START)
	game.camera.fov=fov
	game.hud.get_parent().show()
	game.tune_rendering()
	for step in 24:game.step(HZ)
	game.update_camera(1.)
	check(w.active and game.hero._job==job,"entered world with correct loadout")
	switch(3)
	await shot("field")
	print("YOKE34 ",key," travel ",move," m, peak step ",jump," m, visible surfaces/triangles by q ",budget)
	game.queue_free()
	await process_frame
	await process_frame

func start():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	for job in [1,2]:await trial(job)
	print("YOKE34 ",checks," checks, peak silhouette ",peak_torso,", ",count," frames, failures ",failures)
	quit(int(failures>0))
