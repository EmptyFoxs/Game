extends SceneTree
var g
var errors:=[]
var checks:=0
func check(ok:bool,label:String):
	checks+=1
	if not ok:errors.append(label)
func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func setup(job:=0):
	g.build.job=job
	g.build.preset()
	g.quest_taken=true
	g.spawn_stage(1)
	g.panel("")
	g.hero.position=Vector3(0.,0.,1.)
	g.grace=0.
	g.aim(g.hero,Vector2.UP)
	g.face=Vector2.UP
	g.hero.pose(.03,"idle",.1)
	var f=g.foes[0]
	f.node.position=Vector3(0.,0.,-2.)
	f.maximum=400
	f.hp=400
	return f

func shot(f):
	g.arrows.append({"p":Vector2(0,.4),"dir":Vector2.DOWN,"speed":12.,"reflected":false,"h":1.2,"life":1.6,"source":f})
	g.update_arrows(1./30.)

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://impact15_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.draft.preset()
	g.command("enter")
	g.sound.set_enabled(false)
	for hz in [30,60,120]:
		var dt:float=1./hz
		var f=setup()
		g.action(2,Vector2.RIGHT)
		g.take_hit(22.,f)
		check(g.hp==g.max_hp and g.impact.slow>0. and g.counter_time>0.,"perfect dodge")
		var clock:=0.
		for i in hz:clock+=g.impact.tick(dt)
		check(clock>.83 and clock<.88 and g.impact.slow==0.,"elapsed "+str(clock))
		f=setup()
		g.state="dodge"
		g.phase=.62
		g.invulnerable=.1
		g.take_hit(22.,f)
		check(g.counter_time==0. and g.impact.slow==0.,"late dodge")
		f=setup()
		var a=g.spawn_enemy("archer",0,-3)
		g.action(1,Vector2.UP)
		shot(a)
		check(g.arrows.size()==1 and g.arrows[0].reflected and g.impact.shafts.is_empty(),"reflect")
		g.arrows.clear()
		g.phase=.8
		shot(a)
		check(g.arrows.is_empty() and g.impact.shafts.size()==1 and g.hp<g.max_hp,"late guard")
		if not g.impact.shafts.is_empty():
			var pin=g.impact.shafts[0].node
			check(pin.get_parent()==g.hero._rig and pin.bone_idx==g.hero._shield,"attachment")
		for i in hz*6:g.impact.tick(dt)
		check(g.impact.shafts.is_empty(),"shaft expires")
		f=setup()
		f.style="sigil"
		f.wind=f.duration*.8
		g.damage_foe(f,20.,Vector2.UP)
		check(f.wind>0.,"weak glancing hit")
		f.wind=f.duration*.41
		g.damage_foe(f,20.,Vector2.UP)
		check(f.wind==0. and f.stun>0.,"ritual interrupted")
		f=setup(1)
		var before:float=g.mana
		g.begin_swing(Vector2.UP)
		g.take_hit(9.,f,true)
		check(g.state=="idle" and not g.cast and g.mana==before and g.history.is_empty(),"clean interruption")
		f=setup()
		f.node.position=Vector3(2.60,0.,0.)
		g.damage_foe(f,20.,Vector2.RIGHT,true)
		g.update_foe(f,dt)
		check(f.dead and f.has("fall") and f.fall.edge,"rail fall")
		for i in hz:g.update_foe(f,dt)
		check(f.node.position.y< -2. and f.node.position.x>3.1,"falling arc")
		f=setup()
		f.node.position=Vector3(2.60,0.,0.)
		g.damage_foe(f,20.,Vector2.LEFT,true)
		g.update_foe(f,dt)
		check(not f.dead and f.node.position.x<2.6,"inward impulse")
		f=setup()
		g.damage_foe(f,500.,Vector2.RIGHT,true)
		check(f.has("fall") and not f.fall.edge and f.fall.joints.size()>=2,"driven limbs")
		for i in hz:
			g.update_foe(f,dt)
			check(f.node.position.is_finite() and f.node.position.y>=0.,"ground")
		check(f.node.position.x>.3 and f.node.position.y<.01,"landing")
		f=setup()
		f.kind="boss"
		f.node.position=Vector3(2.6,0,0)
		f.shove=Vector2.RIGHT*6.
		g.update_foe(f,dt)
		check(not f.dead,"boss anchored")
	print("IMPACT15 ",checks," checks, ",errors)
	quit(int(not errors.is_empty()))
