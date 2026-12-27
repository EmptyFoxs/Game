extends SceneTree
# Sample every render pose including the free arc. Test both grip points
# only when the rider has actually taken the new support.
var g
var errors:=0
var crossings:=0
var stepheight:=0.
var peak_speed:=0.
var peak_hand:=0.
var active:=0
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
	var race:=([30,60,120].find(hz)+hull)%3
	var job:=(mount+hull)%3
	g.display16.adaptive=false
	g.quality=(race+hull+mount)%4
	g.display16.shadow_mode=race
	g.display16.reset()
	g.tune_rendering()
	g.build.race=race
	g.build.job=job
	g.hero.outfit(race,job,job)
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
	var hands:={}
	var previous:=0.
	var arcs:=0
	for j in ceili(2.4*hz):
		g.move_dir=Vector2.RIGHT if j<.8*hz else Vector2.LEFT
		g.step(1./hz)
		var wet:bool=w.sail()
		var at:Vector3=r.global_transform*r.get_bone_global_pose(g.hero._hips).origin
		if wet!=was:
			switches+=1
			crossings+=1
			was=wet
		if j>0:step=maxf(step,absf(at.y-prev.y))
		var phase:float=s.transfer.phase
		check(phase>=0. and phase<=1. and absf(phase-previous)<=1./(.5*hz)+.00001,"phase jump")
		check((phase<=previous if wet else phase>=previous),"wrong direction")
		previous=phase
		if s.transfer.moving():
			arcs+=1
			active+=1
		else:
			check(phase==float(not wet),"wrong seat")
		if not wet and phase<.42:
			check(g.xz(at).distance_to(g.xz(s.steed.mount.position))>.77,"passing through horse")
		prev=at
		check(w.root==root_at_start and g.page=="","same map")
		check(g.hero._seated and not g.hero.stepped,"footfall in saddle or boat")
		var visible_mount:bool=s.steed!=null and s.steed.mount.visible
		check(w.sea.boat.visible!=visible_mount and s.is_mounted()!=wet,"one visible support")
		var leaving:bool=phase>=.7 if wet else phase<.3
		check(w.sea.boat.visible==(wet!=leaving),"retain push-off support")
		if not wet:check(w.sea.wake.vertices==0 and not w.sea.wake.visible and w.sea.spray.multimesh.visible_instance_count==0,"foam on shore")
		if not wet and s.steed==null:
			check(false,"no steed")
			break
		for side in [-1.,1.]:
			var joint:=r.find_bone("handslot.r" if side>0 else "handslot.l")
			var palm:Vector3=r.global_transform*r.get_bone_global_pose(joint).origin
			if hands.has(side):
				var shift:float=hands[side].distance_to(palm)
				if s.transfer.moving():peak_hand=maxf(peak_hand,shift)
			hands[side]=palm
			if s.transfer.moving():continue
			if wet:
				var wheel:Vector3=w.sea.vessel.helm.global_transform*Vector3(.21*side,0,0)
				wheelgap=maxf(wheelgap,wheel.distance_to(palm))
			else:
				var b=s.steed
				var rein:Vector3=b.body.global_transform*(b.SEAT+Vector3(.15*side,.31,-.52))
				bitgap=maxf(bitgap,rein.distance_to(palm))
	check(switches==2 and w.sail(),"shoreline flip")
	check(arcs==2*(roundi(hz*.5)-1) and previous==0.,"transfer length")
	stepheight=maxf(stepheight,step)
	peak_speed=maxf(peak_speed,step*hz)
	check(step*hz<6.7 and is_finite(step),"pelvis snap")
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
	check(peak_hand<.39,"free hand jump")
	var path=g.stable.transfer
	path.clear()
	for j in 9:path.advance(1./60.,true,false)
	var start:float=path.blend
	for j in 5:path.advance(1./60.,false,false)
	check(path.blend>0. and path.blend<start,"reverse before landing")
	path.advance(0.,true,true)
	check(not path.moving() and path.blend==1.,"reset at map entry")
	g.queue_free()
	await process_frame
	print("CROSSED ",crossings," height ",stepheight," wheel ",wheelgap," rein ",bitgap," m/s ",peak_speed," hand ",peak_hand," transfer poses ",active," errors ",errors)
	quit(int(errors>0))
