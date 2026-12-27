extends SceneTree
# Measure the current hand-off on one continuous map, outside combat.
# STEP reports the single-tick vertical change of the pelvis, not terrain
# height or movement of the collision body. Keep it visible until the
# mounting animation replaces the instantaneous switch between seats.

var g
var errors:=0
var crossings:=0
var stepheight:=0.
var wheelgap:=0.
var bitgap:=0.

func _initialize():
	OS.set_environment("ECHO_QA","1")
	run.call_deferred()

func check(ok:bool,label:String):
	if ok:return
	if errors<6:push_error(label)
	errors+=1

func drive(mount:int,hull:int,hz:int):
	var w=g.wild
	var s=g.stable
	s.saddle=mount
	s.ship=hull
	s.levels[mount]=2
	s.levels[3+hull]=2
	g.move_dir=Vector2.ZERO
	w.enter(Vector2(-244,16))
	var root_at_start=w.root
	var was:bool=w.sail()
	check(was,"start afloat")
	var r:Skeleton3D=g.hero._rig
	var switches:=0
	var prev:Vector3
	var step:=0.
	for j in 2*hz:
		g.move_dir=Vector2.RIGHT if j<.8*hz else Vector2.LEFT
		g.step(1./hz)
		var wet:bool=w.sail()
		var at:Vector3=r.global_transform*r.get_bone_global_pose(g.hero._hips).origin
		if wet!=was:
			switches+=1
			crossings+=1
			step=maxf(step,absf(at.y-prev.y))
			was=wet
		prev=at
		check(w.root==root_at_start and g.page=="","same map")
		check(g.hero._seated and not g.hero.stepped,"footfall in saddle or boat")
		check(w.sea.boat.visible==wet and s.is_mounted()!=wet,"one seat")
		if not wet and s.steed==null:
			check(false,"no steed")
			break
		for side in [-1.,1.]:
			var joint:=r.find_bone("handslot.r" if side>0 else "handslot.l")
			var palm:Vector3=r.global_transform*r.get_bone_global_pose(joint).origin
			if wet:
				var wheel:Vector3=w.sea.vessel.helm.global_transform*Vector3(.21*side,0,0)
				wheelgap=maxf(wheelgap,wheel.distance_to(palm))
			else:
				var b=s.steed
				var rein:Vector3=b.body.global_transform*(b.SEAT+Vector3(.15*side,.31,-.52))
				bitgap=maxf(bitgap,rein.distance_to(palm))
	check(switches==2 and w.sail(),"shoreline flip")
	stepheight=maxf(stepheight,step)
	check(step<=1.04 and is_finite(step),"greater seat drop than in dev7")
	print("STEP ",mount," ",hull," hz ",hz," height ",step)

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://crossing_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	for kind in [1,2]:
		for hull in 3:
			for hz in [30,60,120]:
				drive(kind,hull,hz)
	check(crossings==36 and wheelgap<.001 and bitgap<.001,"hand-off or grip")
	g.queue_free()
	await process_frame
	print("CROSSED ",crossings," height ",stepheight," wheel ",wheelgap," rein ",bitgap," errors ",errors)
	quit(int(errors>0))
