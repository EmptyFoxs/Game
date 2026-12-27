extends "heroes28.gd"

# Baseline for the next pass on riding. Use the live heading, fixed world
# clock and the same camera relative to the saddle for both mounts.
func snap(label:String,focus:Vector3,offset:Vector3):
	var target:Vector3=g.hero.global_transform*focus
	g.camera.global_position=target+g.hero.global_basis*offset
	g.camera.look_at(target)
	for i in 3:
		await process_frame
		if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
	print("RIDER28 ",label," ",g.wild.pos()," ",g.hero.global_basis," ",g.camera.transform)
	if folder!="" and DisplayServer.get_name()!="headless":
		var pic:=root.get_texture().get_image()
		check(pic.get_size()==Vector2i(1152,648),"resolution")
		check(pic.save_png(folder+"/"+label+".png")==OK,"save frame")
	count+=1

func course(kind:int):
	seed(117)
	g=load("res://world.tscn").instantiate()
	g.save_path="user://riders28_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.job=2
	g.draft.preset()
	g.draft.race=0
	g.draft.dye=2
	g.command("enter")
	g.hud.get_parent().hide()
	g.display16.adaptive=false
	g.display16.shadow_mode=2
	g.quality=3
	g.display16.reset()
	var w=g.wild
	var s=g.stable
	s.levels[kind]=2
	s.saddle=kind
	g.watch.elapsed=48.
	w.travel_time=0.
	w.enter(Vector2(-4.,6.))
	g.tune_rendering()
	var label:="horse" if kind==1 else "stag"
	var contact:=0
	var initial:Vector2=w.pos()
	for i in 145:
		var t:=i*DT
		g.move_dir=Vector2.RIGHT.rotated(smoothstep(.54,1.46,t)*1.72) if t<1.58 else Vector2.ZERO
		g.step(DT)
		var b=s.steed
		if not s.is_mounted() or not b or not g.hero._seated:
			check(false,label+" lost mount at "+str(i))
			break
		var rig:Skeleton3D=g.hero._rig
		for k in 2:
			var side:=1. if k else -1.
			var slot:=rig.find_bone("handslot.r" if k else "handslot.l")
			var p:Vector3=rig.global_transform*rig.get_bone_global_pose(slot).origin
			var tip:Vector3=b.SEAT+Vector3(.15*side,.31,-.52)
			if DisplayServer.get_name()!="headless":
				tip=b.reins.get_instance_transform(k*5+4)*Vector3.UP
			check(p.distance_to(b.body.global_transform*tip)<.001,label+" lost reins")
		for k in 4:
			if b.planted[k]:
				var hoof:Vector3=b.legs[k][5].global_position
				check(absf(hoof.y-.1-w.scenery.elevation(g.xz(hoof)))<.001,label+" lost ground")
				contact+=1
		if i==30:await snap(label+"-road",Vector3(0,1.44,-.12),Vector3(4.66,.85,-3.52))
		if i==70:
			check(absf(b.bend)>.05,"no bend")
			await snap(label+"-turn",Vector3(0,1.49,-.12),Vector3(5.76,1.45,-.37))
		if i==80:await snap(label+"-hands",Vector3(0,1.91,-.55),Vector3(2.53,.44,-.73))
		if i==144:
			check(b.weight<.001,"no rest")
			await snap(label+"-rest",Vector3(0,1.42,-.03),Vector3(4.4,1.31,4.03))
	check(contact>50 and initial.distance_to(w.pos())>4.,label+" insufficient travel")
	g.queue_free()
	await process_frame
	await process_frame

func run():
	await course(1)
	await course(2)
	check(count==8,"missing views")
	print("RIDERS28 ",count," errors ",errors)
	quit(int(errors>0))
