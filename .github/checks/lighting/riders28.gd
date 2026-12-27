extends "heroes28.gd"

# This script is run on both revisions. Never use a visual bone for the
# camera, since that would cancel out changes to posture in the comparison.
const MOUNTS:=["","horse","stag"]
const RIDGES:=[Vector2.ZERO,Vector2(266.,3.),Vector2(109.,-363.)]
const UPHILL:=[Vector2.ZERO,Vector2(.994577,.103999),Vector2(.916323,.400440)]
var shot:=OS.get_environment("RIDER_FILM")
var baseline:=OS.get_environment("SAMPLE")=="before"
var gap:=0.

func record(label:String):
	var env=g.camera.environment if g.camera.environment else g.get_world_3d().environment
	print("PAIR28 ",label," ",JSON.stringify([str(g.hero.global_transform),str(g.camera.global_transform),g.camera.fov,g.sun.light_energy,str(g.sun.rotation),env.tonemap_exposure,env.tonemap_white,g.detail_quality(),g.display16.shadow_mode,g.wild.sail()]))
	check(g.detail_quality()==3 and g.display16.shadow_mode==2,"quality "+label)
	check(g.hero.is_visible_in_tree() and g.hero._seated and not g.hero.stepped,"rider "+label)

func snap(label:String,focus:Vector3,offset:Vector3):
	var target:Vector3=g.hero.global_transform*focus
	g.camera.global_position=target+g.hero.global_basis*offset
	g.camera.look_at(target)
	for i in 3:
		await process_frame
		if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
	record(label)
	print("RIDER28 ",label," ",g.wild.pos()," ",g.hero.global_basis," ",g.camera.transform)
	if folder!="" and DisplayServer.get_name()!="headless":
		var pic:=root.get_texture().get_image()
		check(pic.get_size()==Vector2i(1152,648),"resolution")
		check(pic.save_png(folder+"/"+label+".png")==OK,"save frame")
	count+=1

func setup(kind:int):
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

func course(kind:int):
	setup(kind)
	var w=g.wild
	var s=g.stable
	w.enter(Vector2(-4.,6.))
	g.tune_rendering()
	var label:String=MOUNTS[kind]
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
		contact+=verify_mount(label)
		if i==30:await snap(label+"-road",Vector3(0,1.44,-.12),Vector3(4.66,.85,-3.52))
		if i==70:
			check(absf(b.bend)>.05,"no bend")
			await snap(label+"-turn",Vector3(0,1.49,-.12),Vector3(5.76,1.45,-.37))
		if i==80:await snap(label+"-hands",Vector3(0,1.91,-.55),Vector3(2.53,.44,-.73))
		if i==144:
			check(b.weight<.001,"no rest")
			await snap(label+"-rest",Vector3(0,1.42,-.03),Vector3(4.4,1.31,4.03))
	check(contact>50 and initial.distance_to(w.pos())>4.,label+" insufficient travel")
	await finish()

func verify_mount(label:String)->int:
	var w=g.wild
	var b=g.stable.steed
	var contact:=0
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
			var miss:=absf(hoof.y-.1-float(w.scenery.elevation(g.xz(hoof))))
			gap=maxf(gap,miss)
			# dev7 clamps footholds to ±29 cm even on steeper hills.
			# Log the original gap for comparison. Always check the road.
			var limit:=.013 if baseline and label=="stag-climb" else .001
			check(miss<limit,label+" lost ground")
			contact+=1
	return contact

func finish():
	g.queue_free()
	await process_frame
	await process_frame

func movie(target:Vector3,offset:Vector3):
	# Keep the view clear of the pier and the outcrops on the snowy ridge.
	check(g.wild.clear(g.wild.pos(),g.xz(target+offset),.27),"blocked camera "+str(count))
	g.camera.global_position=target+offset
	g.camera.look_at(target)
	await process_frame
	record("%04d"%count)
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		if folder!="":
			var pic:=root.get_texture().get_image()
			check(pic.get_size()==Vector2i(960,540),"film resolution")
			check(pic.save_png(folder+"/%04d.png"%count)==OK,"save film")
	count+=1

# Live terrain on Gnoll Hill and the snowy ridge near Silver Fortress.
# Separate entry points make the across-slope and uphill tests independent.
func ridge(kind:int,across:bool):
	setup(kind)
	var w=g.wild
	var s=g.stable
	var label:String=MOUNTS[kind]+("-slope" if across else "-climb")
	var up:Vector2=UPHILL[kind].normalized()
	var d:=up.rotated(PI*.5) if across else up
	var start:Vector2=RIDGES[kind]-d*5.6
	w.enter(start)
	g.tune_rendering()
	var z:float=g.hero.position.y
	var contact:=0
	var span:=0.
	var frame:=51 if kind==1 else 47
	for i in (86 if not shot.is_empty() else frame+1):
		g.move_dir=d
		g.step(DT)
		if not s.is_mounted() or not s.steed:
			check(false,label+" not mounted")
			break
		contact+=verify_mount(label)
		var grade:float=s.incline(w.pos(),up)
		span=maxf(span,grade)
		if i==frame:
			print("SLOPE28 ",label," ",w.pos()," grade ",grade," speed ",s.steed.speed)
			check(grade>.2 and s.steed.speed>6.15,label+" insufficient grade or speed")
			if shot.is_empty():
				if across:await snap(label,Vector3(0,1.42,-.10),Vector3(2.17,1.81,-6.18))
				else:await snap(label,Vector3(0,1.37,-.15),Vector3(6.71,1.23,-.89))
		if not shot.is_empty() and i>=14:
			var t:=smoothstep(14.,85.,float(i))
			var lead:=Vector3(d.x,0.,d.y)
			var side:=lead.cross(Vector3.UP)
			var arm:=side*6.66+Vector3.UP*lerpf(1.52,1.02,t)+lead*lerpf(-1.50,-2.21 if kind==2 else .68,t)
			await movie(g.hero.global_position+Vector3.UP*1.36+lead*.27,arm)
	check(contact>12 and start.distance_to(w.pos())>4. and span>.2,label+" course")
	if not across:check(g.hero.position.y-z>1.,label+" climb")
	await finish()

# No cut at the hand-off. Look from the water side of the pilings,
# tracking only the planar collision body, including during the U-turn.
func shore(kind:int):
	setup(kind)
	var w=g.wild
	g.stable.levels[3]=2
	w.enter(Vector2(-244.,16.))
	g.tune_rendering()
	var map=w.root
	var wet:bool=w.sail()
	check(wet,"start afloat")
	var changes:=[]
	var last:=Vector3.ZERO
	var delta_y:=0.
	var rig:Skeleton3D=g.hero._rig
	for i in 138:
		g.move_dir=Vector2.RIGHT if i<48 else Vector2.LEFT
		g.step(DT)
		if wet!=w.sail():
			wet=w.sail()
			changes.append(i)
		check(w.root==map and g.page=="","map changed")
		var hip:Vector3=rig.global_transform*rig.get_bone_global_pose(g.hero._hips).origin
		if i>0:delta_y=maxf(delta_y,absf(hip.y-last.y))
		last=hip
		await movie(g.hero.global_position+Vector3.UP*1.25,Vector3(-1.93,1.95,-6.48))
	print("CROSS28 ",shot," shore steps ",changes," max vertical step ",delta_y)
	check(changes.size()==2 and wet and changes[1]<=108,"incomplete transition")
	await finish()

func run():
	if shot.is_empty():
		for kind in [1,2]:
			await course(kind)
			await ridge(kind,false)
			await ridge(kind,true)
		check(count==12,"missing views")
		print("RIDERS28 ",count," errors ",errors)
	elif shot in ["horse","stag"]:
		var kind:=MOUNTS.find(shot)
		await ridge(kind,false)
		await shore(kind)
		check(count==210,"film length")
		print("FILM28 ",shot," ",count," errors ",errors)
	else:check(false,"unknown shot")
	print("FOOTHOLD28 ",gap)
	quit(int(errors>0))
