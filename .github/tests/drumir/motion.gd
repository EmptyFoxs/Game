extends SceneTree
var g
var checks:=0
var failures:=[]
func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")
func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures.append(label)
		push_error(label)
func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://motion_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	g.spawn_stage(0)
	g.panel("")
	g.grace=0.
	var m=g.motion
	var f=g.spawn_enemy("knight",0.,0.)
	var other=g.spawn_enemy("archer",1.,0.)
	for hz in [30,60,120]:
		m.reset()
		var dt:float=1./hz
		var distance:=0.
		for i in hz:distance+=m.walk(Vector2.RIGHT,5.,dt,true).x
		check(absf(distance-4.815)<.001,"acceleration %d"%hz)
		var drift:=0.
		for i in hz:drift+=m.walk(Vector2.ZERO,5.,dt,true).x
		check(absf(drift-.1125)<.001 and m.velocity==Vector2.ZERO,"stop %d"%hz)
		f.node.position=Vector3.ZERO
		f.shove=Vector2.RIGHT*4.
		for i in hz:m.foe(f,dt)
		check(absf(f.node.position.x-.4)<.001,"impulse %d"%hz)
		f.node.position=Vector3(2.62,0,0)
		f.shove=Vector2(5.,2.)
		for i in hz:m.foe(f,dt)
		check(f.node.position.x<=2.656 and f.node.position.z>.04,"slide %d"%hz)
		check(f.stun>0,"wall stun")
		g.hero.position=Vector3.ZERO
		m.kick(Vector2.LEFT,true,false)
		for i in hz:m.tick(dt)
		check(g.hero.position.x>.43 and g.hero.position.x<.8,"recoil %d"%hz)
	f.shove=Vector2(4.,.7)
	other.shove=Vector2.ZERO
	m.transfer(f.node,other.node,Vector2.RIGHT)
	check(f.shove.x<other.shove.x and is_equal_approx(f.shove.x/.92+other.shove.x/1.22,4./.92) and is_equal_approx(f.shove.y,.7),"transfer")
	f.breach=0.
	f.pressure=0.
	f.brace=0.
	f.hp=500.
	f.maximum=500.
	m.hit(f,10.,true)
	m.hit(f,10.,true)
	check(f.breach>0. and f.stun>.8,"balance broken")
	check(is_equal_approx(m.hit(f,20.,false),27.),"follow up")
	check(is_equal_approx(m.hit(f,20.,false),20.),"only once")
	m.kick(Vector2.RIGHT,true,false)
	m.walk(Vector2.LEFT,5.,.04,true)
	g.reset_combat()
	check(m.velocity==Vector2.ZERO and m.recoil==Vector2.ZERO,"clean transition")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.queue_free()
	await process_frame
	print("MOTION ",checks," checks ",failures.size()," failures")
	quit(0 if failures.is_empty() else 1)
