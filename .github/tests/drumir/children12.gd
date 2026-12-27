extends "pier28.gd"
## The walk, choices and save reload live in pier28. Here use those same
## on-site touch controls, with both morning states and speech disabled.
const BADGE=Vector3(.088,.253,.143)

func _wrist(rig:Skeleton3D)->Transform3D:
	return rig.get_bone_global_pose(1).affine_inverse()*rig.get_bone_global_pose(10)

func _check_face(rig:Skeleton3D):
	var at:Vector3=rig.global_transform*(rig.get_bone_global_pose(2)*Vector3(0,.104,.093))
	var uv:Vector2=g.camera.unproject_position(at)/root.get_visible_rect().size
	verify(uv.x>.052 and uv.x<.55 and uv.y>.072 and uv.y<.73,"face clear of dialogue "+str(uv))

func _poses(quality:int,answer:int):
	var b=port.boy
	verify(b._paired==(answer==2) and b._badge.visible==b._paired and b._brooch.visible==b._paired,"both pins or neither")
	verify(b._dowel.visible==(answer==1),"no duplicate first swallow")
	verify(b._coat.mesh!=b._child_coat.mesh,"separate silhouettes")
	var near:Mesh=b._coat.mesh
	var near_nina:Mesh=b._child_coat.mesh
	var far:Vector2=b.SPOT+Vector2(18.,0.)
	b.tick(.125,far,false,3,true)
	for pair in [[near,b._coat.mesh],[near_nina,b._child_coat.mesh]]:
		verify(pair[1].surface_get_array_index_len(0)*3<pair[0].surface_get_array_index_len(0),"distant triangle budget")
	b.tick(.125,far+Vector2(26.,0.),false,3,true)
	verify(not b.actor.visible and not b.nina.visible,"out of range")
	b.tick(.125,w.pos(),true,3,true)
	verify(b.actor.visible and b.nina.visible and b._coat.mesh==near and b._child_coat.mesh==near_nina,"both outfits restored")
	var peak:=0.
	var yaw:=[0.,0.]
	var eyes:=[1.,1.]
	var speech:=[0.,0.]
	var response:=Vector3.ZERO
	for delivered in [false,true]:
		b.begin_line()
		for frame in 373:
			b.tick(1./60.,w.pos(),true,3,true,delivered)
			var i:=0
			for rig:Skeleton3D in [b._rig,b._sister]:
				var wrist:=rig.get_bone_pose_rotation(10)
				peak=maxf(peak,rad_to_deg((wrist*Vector3.DOWN).angle_to(Vector3.DOWN)))
				var head:=rig.get_bone_pose_rotation(2)
				yaw[i]=maxf(yaw[i],absf(head.get_euler().y))
				eyes[i]=minf(eyes[i],rig.get_bone_pose_scale(3).y)
				speech[i]=maxf(speech[i],rig.get_bone_pose_scale(4).y)
				var arm:=rig.get_bone_global_pose(8).origin
				verify(absf(arm.distance_to(rig.get_bone_global_pose(10).origin)-.199)<.0001,"wrist attached")
				if frame in [27,88,148,201,269]:_check_face(rig)
				if frame==201 and answer==2:
					var tip:=_wrist(rig)*Vector3(-.006,-.09,.012)
					verify(tip.distance_to(BADGE)<.052,"points to carved bird "+str(tip))
				i+=1
			if frame==26:verify(_wrist(b._sister).origin.y>.58,"eyes shaded")
			if frame==84:verify(_wrist(b._sister).origin.z>.405,"points down the pier")
			if frame==134:
				var finger0:Quaternion=b._rig.get_bone_pose_rotation(11)
				var finger3:Quaternion=b._rig.get_bone_pose_rotation(14)
				verify(finger0.angle_to(finger3)>1.,"count fingers independently")
			if frame==201 and answer==1:verify(_wrist(b._rig).origin.x>.5,"other answer shows sleeve")
			if frame==269:
				var p:Vector3=_wrist(b._rig).origin
				if delivered:verify(p.distance_to(response)>.32 and _wrist(b._sister).origin.z>.405,"both respond to keepsake")
				else:response=p
	for i in 2:
		verify(yaw[i]>.39 and eyes[i]<.1 and speech[i]>.93,"head turns, blinks and speaks without audio "+str([i,yaw,eyes,speech]))
	verify(peak<65.,"no reversed wrist "+str(peak))
	print("CHILDREN12 quality=",quality," choice=",answer," peak wrist=",snappedf(peak,.1)," triangles=",near.surface_get_array_index_len(0)/3,"/",near_nina.surface_get_array_index_len(0)/3)

func run():
	root.size=Vector2i(640,360)
	path="user://children12_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.display16.adaptive=false
	g.draft.preset()
	g.command("enter")
	g.muted=true
	await press("world_open")
	tick(6)
	w.enter(LADS)
	port=a.pier
	port.repair=3
	port.found=true
	port.update(w,0.)
	verify(not is_instance_valid(port.boy.nina),"no lookout before sunrise")
	port.paid=true
	for quality in 4:
		g.quality=quality
		root.size=Vector2i(800,360) if quality%2 else Vector2i(640,360)
		for answer in [1,2]:
			port.answer=answer
			port.update(w,0.)
			await approach(14)
			if not failures.is_empty():break
			_poses(quality,answer)
			await press("wander28_back")
			verify(g.hero.visible,"return to walking")
			if not failures.is_empty():break
		if not failures.is_empty():break
	await finish()
	terrain.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("CHILDREN12 ",checks," checks, failures ",failures)
	quit(int(not failures.is_empty()))
