extends SceneTree
# Read the ankle after all pose corrections. A stationary character root
# used to mask 40 cm of horizontal drift during the idle crossfade.
const Actor=preload("res://actors/actor.gd")
const Resident=preload("res://folk/npc.gd")
var checks:=0
var failures:=0
var samples:=0
var worst:=0.
var bottom:=0.
var active:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	run.call_deferred()

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		if failures<=15:push_error(label)

func ramp(p:Vector2)->float:
	return .13*p.x-.10*p.y

func foot(a,i:int)->Vector3:
	var id:int=a._bones[9+3*i] if a is Resident else a._legs[i][2]
	return a._rig.global_transform*a._rig.get_bone_global_pose(id).origin

func advance(a,dt:float,speed:float,yaw:float):
	var npc:=a is Resident
	a.rotation.y+=yaw*dt
	a.position+=a.basis.z*(speed if npc else -speed)*dt
	if npc:
		a.walking(speed>0.)
		a._process(dt)
	else:
		if a.ground_height.is_valid():
			a.position.y=ramp(Vector2(a.position.x,a.position.z))
		a.pose(dt,"run" if speed>0. else "idle",0.)

func stop(a,hz:int,curved:bool):
	var npc:=a is Resident
	var label:String="%s @%d curve=%s"%[a.role if npc else a._loadout,hz,curved]
	var dt:=1./hz
	var speed:=1.32 if npc else 3.42
	var turning:=1.4 if curved else 0.
	a.position=Vector3.ZERO
	a.rotation.y=0.
	if not npc:a.ground_height=ramp if curved else Callable()
	advance(a,0.,0.,0.)
	for i in roundi(hz*.75):advance(a,dt,speed,turning)
	if curved and not npc:check(a._corner_force>.35,label+" leans into arc")
	var search:=hz
	while not a._planted.has(true) and search>0:
		advance(a,dt,speed,turning)
		search-=1
	var side:int=a._planted.find(true)
	check(side>=0,label+" contact")
	if side<0:return
	var center:Vector3=a.position
	var anchor:=foot(a,side)
	var phase:float=a._phase if npc else a._stride_phase
	var pos:=0.
	var neg:=0.
	var peak:=0.
	var slip:=0.
	var floor_error:=0.
	var y0:float=(.098 if npc else .119)*a._rig.global_basis.y.length()
	for k in ceili(hz*.39):
		advance(a,dt,0.,0.)
		if k==0:check(a._settle.support==side,label+" support inherited")
		if a._settle.support<0:break
		active+=1
		var loaded:=foot(a,side)
		if a._settle.progress<.46:
			slip=maxf(slip,Vector2(anchor.x-loaded.x,anchor.z-loaded.z).length())
			samples+=1
		for i in 2:
			var p:=foot(a,i)
			var floor_y:=ramp(Vector2(p.x,p.z)) if curved and not npc else 0.
			floor_error=minf(floor_error,p.y-y0-floor_y)
			if i==side:peak=maxf(peak,p.y-y0-floor_y)
		pos=maxf(pos,a._settle.load)
		neg=minf(neg,a._settle.load)
		check(a.position==center and (npc or not a.stepped),label+" no movement or footprints")
	check(pos>.86 and neg<-.86,label+" weight transfer")
	check(a._settle.support<0,label+" settled")
	check(phase==(a._phase if npc else a._stride_phase),label+" no clock drift")
	worst=maxf(worst,slip)
	bottom=minf(bottom,floor_error)
	check(slip<.002,label+" planted drift "+str(slip))
	check(floor_error>-.006,label+" ground penetration "+str(floor_error))
	if not npc and not curved and hz==60 and a._kind=="hero":
		check(peak>.05,label+" last foot clears road")

func interrupt(a):
	var npc:=a is Resident
	for i in 46:advance(a,1./60.,1.4,0.)
	advance(a,1./60.,0.,0.)
	check(a._settle.support>=0,"interruption precondition")
	if npc:
		advance(a,1./60.,1.4,0.)
		check(a._settle.support<0,"resume walking")
	else:
		a.pose(1./60.,"attack",.42,0,a._job==1)
		check(a._state=="attack" and a._settle.support<0 and a.blade_points()[1].is_finite(),"attack overrides stop")

func flight(a,hz:int):
	a.ground_height=Callable()
	var dt:=1./hz
	advance(a,0.,0.,0.)
	var airborne:=false
	for k in hz:
		advance(a,dt,4.76,0.)
		if k>hz/3 and not a._planted.has(true):
			airborne=true
			break
	check(airborne,"running flight")
	for i in ceili(.09*hz):advance(a,dt,0.,0.)
	var y0:float=a.global_position.y+.119*a._rig.global_basis.y.length()
	check(absf(minf(foot(a,0).y,foot(a,1).y)-y0)<.003,"landing after sprint")
	a.position+=20.*Vector3.RIGHT
	advance(a,dt,0.,0.)
	check(a._settle.support<0,"relocation cancels step")

func city():
	var g=load("res://world.tscn").instantiate()
	g.save_path="user://footing33_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	g.spawn_stage(0,true)
	g.panel("")
	g.move_dir=Vector2.UP
	var start:Vector3=g.hero.position
	for i in 30:g.step(1./60.)
	check(start.distance_to(g.hero.position)>1.8,"real movement in town")
	g.move_dir=Vector2.ZERO
	var capture:=false
	var anchor:=Vector3.ZERO
	for i in 32:
		g.step(1./60.)
		if not capture and g.hero._settle.support>=0:
			capture=true
			anchor=g.hero.position
		if capture:check(g.hero.position==anchor and not g.hero.stepped,"release stick")
	check(capture and g.hero._settle.support<0,"settled in town")
	g.queue_free()
	await process_frame
	await process_frame

func run():
	for k in ["hero","mage","duelist","knight","archer","boss","hermit","citizen","merchant","guard","smith"]:
		var a=Actor.new() if Actor.MODELS.has(k) else Resident.new()
		root.add_child(a)
		a.setup(k)
		a.set_process(false)
		if k in Actor.PROFESSIONS:
			var job:=Actor.PROFESSIONS.find(k)
			a.outfit(job,job,0)
		for hz in [30,60,120]:
			stop(a,hz,false)
			stop(a,hz,true)
			if not a is Resident:flight(a,hz)
		interrupt(a)
		a.free()
	await city()
	print("FOOTING33 ",checks," checks, ",active," poses, ",samples," support samples, drift ",worst," m, ground ",bottom," m, ",failures," failures")
	quit(int(failures>0))
