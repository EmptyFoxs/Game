extends SceneTree
# The same script runs against both exports. Use a fixed lens, light and
# actor-local composition, never bounds fitted to the mesh under test.
const JOBS:=["guard","mage","duelist"]
const DT:=1./60.
var folder:=OS.get_environment("SHOT_OUTPUT")
var g
var count:=0
var errors:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	run.call_deferred()

func check(ok:bool,label:String):
	if ok:return
	push_error(label)
	errors+=1

func take(view:String,focus:Vector3,arm:Vector3,study:=false):
	var key:String=JOBS[g.build.job]+"-"+view
	var centre:Vector3=g.hero.global_transform*focus
	g.camera.global_position=centre+g.hero.global_basis*arm
	g.camera.look_at(centre)
	for i in 3:
		await process_frame
		if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
	var env=g.camera.environment if g.camera.environment else g.get_world_3d().environment
	print("WRIST28 " if study else "PAIR28 ",key," ",JSON.stringify([str(g.camera.transform),g.camera.fov,g.sun.light_energy,str(g.sun.rotation),env.tonemap_exposure,env.tonemap_white,g.detail_quality(),g.display16.shadow_mode]))
	framing(key,view)
	check(g.hero.is_visible_in_tree() and g.hero._job==g.build.job and g.hero._race==g.build.race,"hero "+key)
	check(g.hero.cape28!=null and g.detail_quality()==3 and g.display16.shadow_mode==2,"detail "+key)
	if folder!="" and DisplayServer.get_name()!="headless":
		var image:=root.get_texture().get_image()
		check(image.get_size()==Vector2i(1152,648),"size "+key)
		check(image.save_png(folder+"/"+key+".png")==OK,"save "+key)
	if not study:count+=1

func gates():
	g.town.last_position=Vector2(18.,1.25)
	for race in 3:
		g.build.race=race
		g.spawn_stage(0,true)
		g.watch.elapsed=528.
		g.watch.tick(.001)
		g.tune_rendering()
		check(g.in_city and g.town.can_stand(g.xz(g.hero.position),.36),"city gate")
		for i in 48:g.hero.pose(DT,"idle",0.)
		if race==0:
			await take("gate",Vector3(.08,1.19,-.12),Vector3(2.52,.78,-4.46))
			await take("grip",Vector3(.38,1.15,-.245),Vector3(.95,.405,-.45))
			# Two more fixed cameras for reviewing forearm alignment on
			# the same frame. Never recenter on the corrected wrist.
			if g.build.job==1:
				await take("profile",Vector3(.42,1.205,-.12),Vector3(.91,.06,.065),true)
				await take("above",Vector3(.42,1.205,-.12),Vector3(.70,.83,-.18),true)
		else:
			var height:float=g.hero.STATURE[race].y
			await take("elf" if race==1 else "dwarf",Vector3(.013,1.515*height,-.10),Vector3(.97,.38,-2.19)*height)
	g.build.race=0

func strike():
	# Use the live attack controller with the starter kit. Each class
	# reaches the contact window on a different tick.
	g.quest_taken=true
	g.watch.elapsed=528.
	g.spawn_stage(1)
	g.hero.position=Vector3(-.34,0,5.22)
	g.tune_rendering()
	g.begin_swing(g.xz(g.hero.position).direction_to(g.xz(g.foes[0].node.position)))
	for i in 36:
		g.step(DT)
		if g.phase>=.47:break
	check(g.state=="attack" and g.combo==0 and g.phase>=.47 and g.phase<.54,"first attack")
	print("STRIKE28 ",g.hero._loadout," ",g.phase," ",g.hero._clip," ",g.hero.blade_points())
	if not g.cast:check(g.hero_hit.victims.has(g.foes[0].node),"enemy contact")
	await take("strike",Vector3(0,1.19,-.91),Vector3(4.28,1.10,-.91))
	if g.build.job==1:
		for i in 6:
			if g.phase>=g.CAST_POINT:break
			g.step(DT)
		check(g.state=="attack" and g.hero_hit.done,"magic release")
		await take("release",Vector3(.4,1.225,-.69),Vector3(1.44,.15,-.30),true)

func helm():
	var w=g.wild
	g.watch.elapsed=48.
	w.travel_time=0.
	g.stable.ship=0
	w.enter(Vector2(-420.,16.))
	g.tune_rendering()
	for i in 110:
		g.move_dir=Vector2.UP.rotated(smoothstep(.9,3.5,i*DT)*2.67)*.83
		g.step(DT)
	check(w.sail() and g.hero._seated and absf(w.sea.vessel.heel)>.02 and w.sea.wake.track.size()>=12,"banked turn")
	print("HELM28 ",w.pos()," heel ",w.sea.vessel.heel," rows ",w.sea.wake.track.size())
	await take("helm",Vector3(0,.91,.11),Vector3(3.32,1.62,-1.59))

func run():
	for job in 3:
		seed(117)
		g=load("res://world.tscn").instantiate()
		g.save_path="user://heroes28_%d.cfg"%Time.get_ticks_usec()
		root.add_child(g)
		g.set_process(false)
		g.set_physics_process(false)
		g.sound.set_enabled(false)
		g.draft.job=job
		g.draft.preset()
		g.draft.race=0
		g.draft.dye=job
		g.command("enter")
		g.hud.get_parent().hide()
		g.display16.adaptive=false
		g.display16.shadow_mode=2
		g.quality=3
		g.display16.reset()
		g.tune_rendering()
		await gates()
		await strike()
		await helm()
		g.queue_free()
		await process_frame
		await process_frame
	check(count==18,"missing shots")
	print("HEROES28 ",count," errors ",errors)
	quit(int(errors>0))

# The three wide views must include all posed meshes, including the crest,
# cape and weapon tip. Use only indexed vertices: some original triangles
# are deliberately removed when the high-detail garments are fitted.
# Normalised 16:9 coordinates also work with the dummy headless viewport.
func framing(key:String,view:String):
	var projection:Transform3D=g.camera.global_transform.affine_inverse()
	var lens:=Vector2(9./16.,-1.)*(.5/tan(deg_to_rad(g.camera.fov*.5)))
	if view in ["elf","dwarf","grip","profile","above","release"]:
		var body:Skeleton3D=g.hero._rig
		var socket:int=body.find_bone("handslot.r" if view not in ["elf","dwarf"] else "head")
		var at:Vector3=projection*body.global_transform*body.get_bone_global_pose(socket).origin
		var target:=Vector2(.5,.5)+lens*Vector2(at.x,at.y)/(-at.z)
		check(at.z < -g.camera.near and Rect2(.17,.17,.66,.66).has_point(target),"close-up "+key)
		return
	var bounds:=Rect2(Vector2(.5,.5),Vector2.ZERO)
	var points:=0
	for item:MeshInstance3D in g.hero._parts:
		if not item.skin or not item.is_visible_in_tree():continue
		var rig:Skeleton3D=item.get_node(item.skeleton)
		var binds:Array[Transform3D]=[]
		for k in item.skin.get_bind_count():
			var id:=item.skin.get_bind_bone(k)
			if id<0:id=rig.find_bone(item.skin.get_bind_name(k))
			binds.append(projection*rig.global_transform*rig.get_bone_global_pose(id)*item.skin.get_bind_pose(k))
		for surface in item.mesh.get_surface_count():
			var a:=item.mesh.surface_get_arrays(surface)
			var vertices:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
			var bones:PackedInt32Array=a[Mesh.ARRAY_BONES]
			var weights:PackedFloat32Array=a[Mesh.ARRAY_WEIGHTS]
			var seen:=PackedByteArray()
			seen.resize(vertices.size())
			for i:int in a[Mesh.ARRAY_INDEX]:
				if seen[i]:continue
				seen[i]=1
				var p:=Vector3.ZERO
				for j in 4:
					var w:=weights[i*4+j]
					if w>0.:p+=binds[bones[i*4+j]]*vertices[i]*w
				if p.z >= -g.camera.near:
					check(false,"near clipping "+key)
					return
				bounds=bounds.expand(Vector2(.5,.5)+lens*Vector2(p.x,p.y)/(-p.z))
				points+=1
	print("FRAME28 ",key," ",points," points ",bounds)
	check(points>1000 and Rect2(.01,.01,.98,.98).encloses(bounds),"full silhouette "+key)
