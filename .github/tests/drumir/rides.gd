extends SceneTree

const SEA:=Vector2(-420.,16.)
var g
var w
var s
var m
var checks:=0
var errors:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		errors+=1
		push_error(label)

func steps(n:int):
	for i in n:g.step(1./60.)

func handling(surface:int):
	var v:float=[5.12,7.35,9.1][surface]
	var ramp:float=m.DRIVE[surface]
	var brake:float=m.STOP[surface]
	var skid:float=m.SIDE[surface]
	# A one-second 90 degree turn loses lateral velocity over the
	# rated time for the hull. Forward acceleration stays independent.
	if surface==2:skid/=[1.,.905,.810][s.ship]
	for hz in [30,60,120]:
		var tag:=" / %d @%d"%[surface,hz]
		var dt:float=1./hz
		m.reset()
		var d:=Vector2.ZERO
		for i in hz:d+=m.walk(Vector2.UP,v,dt,true)
		check(m.mode==surface and absf(d.y+v*(1.-ramp*.5))<.001,"Straight distance"+tag)
		d=Vector2.ZERO
		for i in hz:
			d+=m.walk(Vector2.RIGHT,v,dt,true)
			check(m.velocity.length()<v+.001,"No diagonal boost"+tag)
		if surface==0:
			# On foot the new plant-and-turn model traces an arc, not a
			# coasting hull. Reference path at 5.12 m/s, integrated at
			# 240 Hz with 13–21 rad/s and a 33% maximum corner slowdown.
			check(d.distance_to(Vector2(4.889935,-.332367))<.001,"Foot arc"+tag)
		else:
			check(absf(d.y+v*.5*skid)<.001 and absf(d.x-v*(1.-ramp*.5))<.001,"Bounded turn"+tag)
		d=Vector2.ZERO
		for i in hz:d+=m.walk(Vector2.LEFT,v,dt,true)
		check(absf(d.x+v*(1.-1.5*brake-.5*ramp))<.001,"Brake before reversing"+tag)
		d=Vector2.ZERO
		for i in hz:d+=m.walk(Vector2.ZERO,v,dt,true)
		check(absf(d.x+v*.5*brake)<.001 and m.velocity.is_zero_approx(),"Controlled stop"+tag)
		for i in hz:m.walk(Vector2(.15,.2),v,dt,true)
		check(m.velocity.distance_to(Vector2(.15,.2)*v)<.001,"Fine stick control"+tag)
		m.steer(m.velocity*dt,Vector2.ZERO)
		check(m.velocity.is_zero_approx(),"No stored thrust against an obstacle"+tag)
		m.walk(Vector2.UP,v,dt,true)
		d=m.walk(Vector2.RIGHT*.4,v,dt,false)
		check(d.distance_to(Vector2.RIGHT*.4*v*dt)<.00001 and m.velocity==Vector2.ZERO,"Exact automatic waypoint"+tag)
		m.reset()

func saddle():
	var model=s.steed
	var prior:=[Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO]
	var held:=0
	var contact:=0
	for j in 96:
		var here:=Vector2(-4.+j*.093,6.)
		g.hero.position=g.floor_pos(here)
		g.aim(g.hero,Vector2.RIGHT)
		s.tick(1./60.)
		for k in 4:
			var hoof:Vector3=model.legs[k][5].global_position
			check(hoof.is_finite(),"Finite hoof position")
			if not model.planted[k]:
				prior[k]=Vector3.ZERO
				continue
			if prior[k]!=Vector3.ZERO:
				check(g.xz(hoof).distance_to(g.xz(prior[k]))<.001,"Hoof anchored during stance")
				held+=1
			prior[k]=hoof
			if absf(hoof.y-.1-g.floor_pos(g.xz(hoof)).y)<.001:contact+=1
	check(held>36 and contact>55,"Support through a stride")
	check(model.prints.stamps>4 and model.prints.multimesh.visible_instance_count<=model.prints.COUNT,"Hoofprints use a bounded pool")
	for k in 2:
		var first:Transform3D=model.reins.get_instance_transform(k*5)
		var last:Transform3D=model.reins.get_instance_transform(k*5+4)
		var side:=1. if k else -1.
		var bit:Vector3=model.neck.transform*Vector3(.152*side,.497,-.88)
		var grip:Vector3=model.SEAT+Vector3(.15*side,.31,-.52)
		if DisplayServer.get_name()!="headless":
			check(first.origin.distance_to(bit)<.001 and (last*Vector3.UP).distance_to(grip)<.001,"Rein follows moving bit and saddle")
	for j in 10:
		var forward:=Vector2.RIGHT.rotated((j+1)*.08)
		g.aim(g.hero,forward)
		g.hero.position+=Vector3(forward.x,0,forward.y)*.095
		s.tick(1./60.)
	check(model.bend>.4 and model.body.rotation.z<-.034 and model.neck.rotation.y<0.,"Mount leans into a bend")
	for j in 135:s.tick(1./60.)
	check(model.prints.multimesh.visible_instance_count==0 and model.weight<.01 and absf(model.bend)<.001,"Tracks fade and posture returns")
	var wet0:float=w.climate._wet
	w.climate._wet=1.
	m.reset()
	m.walk(Vector2.UP,7.,.3,true)
	var skid:=0.
	for j in 30:skid+=m.walk(Vector2.RIGHT,7.,1./60.,true).y
	check(-skid>7.*.5*m.SIDE[1] and -skid<.54,"Bounded loss of grip on wet ground")
	w.climate._wet=wet0

func vessel():
	var boat=w.sea.vessel
	var wake=w.sea.wake
	var clock:float=w.travel_time
	var calm:=0.
	var rough:=0.
	for j in 90:
		var t:=clock+j*.1
		var flat:Transform3D=boat.motion(.0,false,SEA,Vector2.UP,0.,t,0.)
		var storm:Transform3D=boat.motion(.0,false,SEA,Vector2.UP,1.,t,0.)
		check(storm.basis.is_finite() and absf(storm.origin.y)<.14,"No extreme displacement in a storm")
		calm+=flat.origin.y*flat.origin.y
		rough+=storm.origin.y*storm.origin.y
	check(rough>calm*1.4,"Storm raises waves")
	g.move_dir=Vector2.UP
	steps(64)
	check(wake.visible and wake.track.size()>=15 and wake.track.size()<=wake.MAX_ROWS,"Foam shed on course")
	var old:Vector4=wake.track[1]
	g.move_dir=Vector2.RIGHT
	steps(18)
	check(wake.track.has(old) and absf(wake.sides[0].dot(wake.sides[-1]))<.45,"Wake bends and retains former water positions")
	var stop_at:Vector2=w.pos()
	g.move_dir=Vector2.ZERO
	steps(16)
	check(wake.visible and w.pos().distance_to(stop_at)<.69,"Surface trail outlasts braking")
	var anchored:Vector2=w.pos()
	steps(115)
	check(not wake.visible and wake.track.is_empty() and w.pos().distance_to(anchored)<.001,"No trail or drift at anchor")
	g.move_dir=Vector2.RIGHT
	steps(20)
	g.hero.position+=Vector3.RIGHT*5.
	w.sea.update(g,w.pos(),true,1./60.)
	check(wake.track.is_empty(),"Teleport leaves no foam bridge")
	w.sea.update(g,w.pos(),false,1./60.)
	check(not wake.visible and boat.course.is_zero_approx(),"Docking clears wake and heading")

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://rides_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	s=g.stable
	m=g.motion
	w=g.wild
	w.enter(w.START)
	handling(0)
	for id in [1,2]:
		s.saddle=id
		s.levels[id]=2
		s.tick(0.)
		handling(1)
		saddle()
	for id in [0,1,2]:
		g.move_dir=Vector2.ZERO
		s.ship=id
		s.levels[3+id]=2
		w.enter(SEA)
		handling(2)
		vessel()
	for path in [g.save_path,g.save_path+".profiles"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	g.queue_free()
	await process_frame
	print("RIDES ",checks," checks, ",errors," failures")
	quit(1 if errors>0 else 0)
