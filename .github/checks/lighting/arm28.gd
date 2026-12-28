extends "moves28.gd"
## Take all three views without advancing the simulation. Frame numbers
## start after the 72-frame portrait in wrist28.gd, including its side lens.
const RACES:=["human","elf","dwarf"]
const PHASES:=[101,107,111,126]

func capture(race:int,tick:int,view:String,pose:Array):
	var key:="%s-%d-%s"%[RACES[race],tick,view]
	for i in 2:
		await process_frame
		if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
	var env=g.camera.environment if g.camera.environment else g.get_world_3d().environment
	var setup:=[str(g.camera.global_transform),g.camera.fov,g.sun.light_energy,str(g.sun.rotation),env.tonemap_exposure,env.tonemap_white,g.detail_quality(),g.display16.shadow_mode]
	print("ARMVIEW ",key," ",JSON.stringify([setup,pose]))
	if DisplayServer.get_name()!="headless":
		var image:=root.get_texture().get_image()
		check(image.get_size()==Vector2i(1152,648),"size "+key)
		check(image.save_webp(folder+"/"+key+".webp",true,.94)==OK,"save "+key)
	count+=1

func views(race:int,tick:int):
	var rig:Skeleton3D=g.hero._rig
	var actor:Transform3D=g.hero.global_transform
	var base:=actor.affine_inverse()*rig.global_transform
	var upper:=base*rig.get_bone_global_pose(rig.find_bone("upperarm.r"))
	var lower:=base*rig.get_bone_global_pose(rig.find_bone("lowerarm.r"))
	var wrist:=base*rig.get_bone_global_pose(rig.find_bone("wrist.r"))
	var slot:=base*rig.get_bone_global_pose(rig.find_bone("handslot.r"))
	var arm:=lower.origin-upper.origin
	var fore:=wrist.origin-lower.origin
	var pose:=[-arm.y,-fore.y,rad_to_deg(arm.angle_to(Vector3.DOWN)),rad_to_deg((-arm).angle_to(fore)),slot.basis.y.normalized().z,g.phase,g.hero_hit.done]
	check(g.hero._race==race and g.hero._job==1 and g.state=="attack","cast "+str(tick))
	var camera:Transform3D=g.camera.global_transform
	await capture(race,tick,"game",pose)
	# Match the lens from the player report. Only the height changes
	# with stature. Do not follow the wrist or refit to the new pose.
	var h:float=g.hero.STATURE[race].y
	var center:=actor*Vector3(.38,1.22*h,-.47)
	g.camera.global_position=center+actor.basis*Vector3(1.84,.19,-.39)
	g.camera.look_at(center)
	await capture(race,tick,"side",pose)
	center=actor*Vector3(.22,1.31*h,-.28)
	g.camera.global_position=center+actor.basis*Vector3(.84,.24,-1.93)
	g.camera.look_at(center)
	await capture(race,tick,"front",pose)
	g.camera.global_transform=camera

func sequence():
	g.quest_taken=true
	for race in 3:
		seed(117)
		g.build.race=race
		g.watch.elapsed=528.
		g.spawn_stage(1)
		g.hero.position=Vector3(-.34,0,5.22)
		g.zoom_to=.66
		g.lens=.66
		g.tune_rendering()
		g.update_camera(1.)
		g.begin_swing(g.xz(g.hero.position).direction_to(g.xz(g.foes[0].node.position)))
		var dt:float=g.length_sec/72.
		var release:=-1
		for tick in range(72,168):
			g.step(dt)
			g.update_camera(dt)
			if g.hero_hit.done and release<0:release=tick
			if tick in PHASES:await views(race,tick)
		check(release==111 and g.state=="idle","release and recovery "+RACES[race])
	check(count==36,"capture count")
