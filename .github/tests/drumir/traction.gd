extends SceneTree

# Keep the test slope independent of the biome placement and terrain seed.
# The entire movement loop still samples it through the game's floor_pos.
class Ramp:
	extends "res://wild/terrain/relief.gd"
	var grade:=Vector2.ZERO
	func elevation(p:Vector2)->float:
		return grade.dot(p)

var g
var s
var w
var errors:=[]
var checks:=0
const SEA:=Vector2(-420,16)

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,name:String):
	checks+=1
	if not ok:
		errors.append(name)
		push_error(name)

func steps(n:int):
	for i in n:g.step(1./60.)

func grip():
	for side in [-1,1]:
		var hand:int=g.hero._rig.find_bone("handslot.r" if side==1 else "handslot.l")
		var palm:Vector3=g.hero._rig.global_transform*g.hero._rig.get_bone_global_pose(hand).origin
		var handle:Vector3=w.sea.vessel.helm.global_transform*Vector3(.21*side,0,0)
		check(palm.distance_to(handle)<.06,"Grip during a turn %d"%side)
	var seat:Vector3=g.hero._model.global_transform*Vector3(0,.812,0)
	check(seat.distance_to(w.sea.boat.transform*s.Ship.SEAT)<.002,"Seat stays on deck")

func slopes():
	w.enter(w.START)
	var actual=w.scenery.relief
	var ramp:=Ramp.new()
	w.scenery.relief=ramp
	for id in [0,1,2]:
		s.saddle=id
		s.levels[id]=2 if id else 0
		g.hero.position=g.floor_pos(w.START)
		g.aim(g.hero,Vector2.RIGHT)
		s.tick(0.)
		ramp.grade=Vector2.ZERO
		var flat:float=s.cruising(Vector2.RIGHT)
		var previous:float=flat
		for incline in [0.,.01,.04,.16,.33,.56,1.45]:
			ramp.grade=Vector2(incline,0)
			var up:float=s.cruising(Vector2.RIGHT)
			var down:float=s.cruising(Vector2.LEFT)
			var across:float=s.cruising(Vector2.UP)
			check(up<=previous+.0001 and up>=flat*.8849,"Bounded climb %d / %.2f"%[id,incline])
			check(down>=up-.0001 and down<=flat+.0001,"No speed boost on descent")
			check(absf(across-flat)<.0001,"Constant pace along a contour")
			if incline<=.01:check(is_equal_approx(up,flat),"Flat ground pace preserved")
			elif incline>=.16:check(up<flat*.98,"Climb affects pace")
			previous=up
		ramp.grade=Vector2(.19,0.)
		s.tick(0.)
		if id>0:
			var model=s.steed
			check(model.body.rotation.x>.08 and model.body.rotation.x<.18,"Mount follows slope")
			var toe:Vector3=model.legs[0][5].position
			var rear:Vector3=model.legs[2][5].position
			check(toe.y>rear.y+.13,"Hooves on both sides of slope")
			var seat:Vector3=g.hero._model.global_transform*Vector3(0,.812,0)
			check(seat.distance_to(model.body.global_transform*model.SEAT)<.002,"Saddle follows torso")
		for hz in [30,60,120]:
			g.motion.reset()
			var d:=Vector2.ZERO
			var v:float=s.cruising(Vector2.RIGHT)
			for j in hz:d+=g.motion.walk(Vector2.RIGHT,v,1./hz,true)
			var ramp_sec:=.185 if id>0 else .074
			check(is_equal_approx(d.y,0.) and absf(d.x-v*(1.-.5*ramp_sec))<.001,"No second acceleration %d"%hz)
			for j in hz:g.motion.walk(Vector2.ZERO,v,1./hz,true)
			check(g.motion.velocity.is_zero_approx(),"No slide after release")
	# No navigation changes. A short walk must still stop at the destination.
	g.move_dir=Vector2.ZERO
	var goal:Vector2=w.START+Vector2(.68,0.)
	g.destination=goal
	steps(30)
	check(g.destination==null and w.pos().distance_to(goal)<.101,"Precise short destination")
	check(absf(g.hero.position.y-ramp.elevation(w.pos()))<.001,"Height retained on land")
	w.scenery.relief=actual

func sea():
	w.enter(SEA)
	var vessel=w.sea.vessel
	check(is_equal_approx(s.cruising(Vector2.RIGHT),7.2),"Original water pace")
	g.move_dir=Vector2.UP
	steps(64)
	check(absf(vessel.steering)<.015 and absf(vessel.heel)<.015,"Straight course")
	g.move_dir=Vector2.RIGHT
	steps(18)
	check(vessel.steering<-.18 and vessel.heel>.02 and vessel.heel<=.106,"Right turn banks the hull")
	grip()
	steps(72)
	check(absf(vessel.heel)<.006 and absf(vessel.steering)<.005,"Bank damps out")
	g.move_dir=Vector2.UP
	steps(18)
	check(vessel.steering>.18 and vessel.heel<-.02 and vessel.heel>=-.106,"Left turn banks the hull")
	grip()
	g.move_dir=Vector2.ZERO
	steps(12)
	var at:Vector2=w.pos()
	var before:Basis=w.sea.boat.basis
	steps(32)
	check(w.pos().is_equal_approx(at) and not before.is_equal_approx(w.sea.boat.basis),"Swell does not displace player")
	check(absf(g.hero.position.y)<.0001,"Deck is separate from the terrain")
	# Check the rotational response at different fixed timesteps.
	var samples:=[]
	for hz in [30,60,120]:
		vessel.dock()
		vessel.motion(0.,true,SEA,Vector2.UP)
		for j in hz:vessel.motion(1./hz,true,SEA,Vector2.UP.rotated(float(j+1)/hz))
		samples.append(vessel.heel)
	check(absf(samples[0]-samples[2])<.002 and samples[2]>.03,"Time-based roll response")
	w.enter(Vector2(-244,16))
	g.move_dir=Vector2.RIGHT
	steps(28)
	check(not w.sail() and is_equal_approx(g.hero.position.y,g.floor_pos(w.pos()).y),"Land with ground height")
	check(w.sea.vessel.heel==0. and w.sea.vessel.course.is_zero_approx(),"Discard bank ashore")
	g.move_dir=Vector2.LEFT
	# Time the half-second hand-off from the actual shoreline, not from
	# stick reversal. At tick 50 the rider is still reaching for the rim.
	var boarded:=-1
	for j in 55:
		steps(1)
		if w.sail() and boarded<0:boarded=j
		if j==49:check(w.sail() and g.hero.position.y==0. and g.hero._seated,"Board and resume")
		if boarded>=0:
			var remaining:=maxf(0.,1.-float(j-boarded+1)/30.)
			check(absf(s.transfer.phase-remaining)<.0001 and not g.hero.stepped,"continuous boarding")
			if remaining==0.:grip()
	check(boarded>=0 and boarded<=25 and not s.transfer.moving(),"grip restored within 30 ticks of launch")
	grip()
	check(w.sea.style.get_shader_parameter("hull_span").x>0.,"Restore wake after reboarding")

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://traction_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	s=g.stable
	w=g.wild
	slopes()
	sea()
	for path in [g.save_path,g.save_path+".profiles"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	g.queue_free()
	await process_frame
	print("TRACTION ",checks," checks, ",errors.size()," failures")
	quit(1 if not errors.is_empty() else 0)
