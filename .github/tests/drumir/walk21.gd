extends SceneTree

var g
var m
var checks:=0
var failures:=0
func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")
func check(test:bool,what:String):
	checks+=1
	if not test:
		failures+=1
		push_error(what)

func footwork(hz:int)->Vector2:
	var dt:=1./hz
	var label:=" @%d"%hz
	m.reset()
	g.hero.position=Vector3(0.,0.,10.)
	m.walk(Vector2.UP,5.,.3,true)
	var dist:=Vector2.ZERO
	var top:=0.
	var slowest:=5.
	for i in hz:
		var step:Vector2=m.walk(Vector2.RIGHT,5.,dt,true)
		dist+=step
		top=maxf(top,m.velocity.length())
		slowest=minf(slowest,m.velocity.length())
		if i==0:check(step.x>0. and step.y<0.,"arc"+label)
	check(slowest<4.8 and top<5.001 and dist.y<-.1,"plant, no boost"+label)
	check(absf(m.velocity.x-5.)<.001 and absf(m.velocity.y)<.001,"turn completed"+label)
	for i in hz:
		var d:Vector2=m.walk(Vector2.LEFT,5.,dt,true)
		check(absf(d.y)<.00001,"no sideways reversal"+label)
	g.hero.rotation.y=0.
	m.reset()
	for i in hz:
		var old:float=g.hero.rotation.y
		m.turn_body(g.hero,Vector2.DOWN,dt,4.7)
		check(absf(angle_difference(old,g.hero.rotation.y))<18.6*dt,"yaw cap"+label)
	check(absf(absf(g.hero.rotation.y)-PI)<.001,"finished pivot"+label)
	m.reset()
	var left:=2.87
	var early:=0.
	var late:=0.
	for i in hz*2:
		var step:Vector2=m.route_step(Vector2.RIGHT,4.7,dt,left)
		if i==0:early=step.x/dt
		if left<.13 and step.x>0.:late=step.x/dt
		left-=step.x
		check(left>=-.00001,"no route overshoot"+label)
	check(left<.00001 and early<2. and late<3.2 and m.route_speed==0.,"ease in, stop at marker"+label)
	var start:Vector2=m.brace_step(Vector2.RIGHT,3.2,dt)
	check(start.x>0. and start.x<1.6*dt,"shield step"+label)
	for i in hz:m.brace_step(Vector2.ZERO,3.2,dt)
	check(m.planted==Vector2.ZERO,"shield stops"+label)
	return dist

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://walk21_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	m=g.motion
	var last:=0.
	for i in 121:
		var amount:float=m.analog(float(i))
		check(amount>=last and amount<=1. and amount-last<.022,"touch continuity")
		last=amount
	check(m.analog(10.)==0. and m.analog(50.)<.45 and m.analog(88.)==1.,"dead zone and walk")
	g.town.visit("guard")
	for i in 240:
		if g.page=="":g.step(1./60.)
	check(g.page=="talk" and g.town.speaker=="guard","city arrival")
	g.quest_taken=true
	g.spawn_stage(1)
	g.panel("")
	var ref:=footwork(30)
	for hz in [45,60,90,120,144]:
		check(footwork(hz).distance_to(ref)<.012,"consistent arc %d"%hz)
	g.queue_free()
	await process_frame
	await process_frame
	print("WALK21 ",checks," checks, ",failures," failures")
	quit(int(failures>0))
