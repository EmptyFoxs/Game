extends SceneTree

var g
var s
var m
var w
var errors:=[]
var checks:=0
const SEA:=Vector2(-420.,16.)

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		errors.append(label)
		push_error(label)

func steps(n:int):
	for i in n:g.step(1./60.)

func surfaces():
	g.quest_taken=true
	g.spawn_stage(1)
	g.panel("")
	var p:=Vector2(0.,10.)
	g.hero.position=g.floor_pos(p)
	for hz in [30,60,120]:
		var dt:float=1./hz
		var previous:=0.
		var kick:=0.
		for floor_type in ["dust","water","oil","ice"]:
			g.elements.enter()
			if floor_type!="dust":
				g.elements.spill("oil" if floor_type=="oil" else "water",p,2.)
				if floor_type=="ice":g.elements._change(g.elements.pools[0],"ice",4.)
			var tag:=" %s @%d"%[floor_type,hz]
			m.reset()
			g.hero.position=g.floor_pos(p)
			m.walk(Vector2.RIGHT,5.,.3,true)
			var stop:=0.
			for i in hz:stop+=m.walk(Vector2.ZERO,5.,dt,true).x
			check(stop>previous and stop<.60 and m.velocity.is_zero_approx(),"bounded slide"+tag)
			check(absf(stop-.1125/m.grip(p))<.001,"stable brake distance"+tag)
			check(is_equal_approx(m.grip(p+Vector2.RIGHT*3.),1.),"local traction"+tag)
			previous=stop
			m.recoil=Vector2.RIGHT*5.
			for i in hz:m.tick(dt)
			var shift:float=g.hero.position.x
			check(shift>kick and shift<1. and m.recoil.is_zero_approx(),"bounded knockback"+tag)
			kick=shift
	g.elements.enter()

func contact():
	var foe=g.foes[0]
	foe.kind="knight"
	foe.shove=Vector2(-5.,.37)
	foe.pressure=0.
	m.reset()
	g.armor_bonus=0.
	g.state="idle"
	g.face=Vector2.RIGHT
	m.transfer(g.hero,foe.node,Vector2.RIGHT)
	var push:float=-m.recoil.x
	check(push>0. and foe.shove.x> -5. and is_equal_approx(foe.shove.y,.37),"closing impulse preserves tangent")
	check(is_equal_approx(-5./.92,m.recoil.x/.84+foe.shove.x/.92),"conserve normal momentum")
	m.reset()
	foe.shove=Vector2.LEFT*5.
	g.state="block"
	m.transfer(foe.node,g.hero,Vector2.LEFT)
	check(-m.recoil.x<push*.6 and foe.pressure>.25,"front brace")
	m.reset()
	foe.shove=Vector2.LEFT*5.
	g.face=Vector2.LEFT
	m.transfer(g.hero,foe.node,Vector2.RIGHT)
	check(is_equal_approx(-m.recoil.x,push),"rear contact bypasses guard")
	m.reset()
	foe.shove=Vector2.LEFT*5.
	g.state="dodge"
	m.transfer(g.hero,foe.node,Vector2.RIGHT)
	check(m.recoil.is_zero_approx(),"dodge protected")
	g.state="idle"
	m.recoil=Vector2.RIGHT*5.
	foe.shove=Vector2.ZERO
	foe.kind="boss"
	m.transfer(g.hero,foe.node,Vector2.RIGHT)
	check(foe.shove.is_zero_approx() and m.recoil.x<=0.,"boss anchors")
	m.reset()
	m.velocity=Vector2.RIGHT*7.
	foe.kind="knight"
	m.transfer(g.hero,foe.node,Vector2.RIGHT)
	check(foe.shove.is_zero_approx(),"running cannot body-stun")

func boots():
	w.enter(w.START)
	g.move_dir=Vector2.DOWN
	steps(60)
	check(is_instance_valid(s.footprints),"boot marks exist")
	if not is_instance_valid(s.footprints):return
	check(s.footprints.stamps>=2 and s.footprints.multimesh.visible_instance_count<=s.footprints.COUNT,"footsteps tied to stride")
	g.move_dir=Vector2.ZERO
	steps(128)
	check(s.footprints.multimesh.visible_instance_count==0,"settled footprints fade")
	var wet:float=w.climate._wet
	var snow:float=w.climate._snow
	w.climate._wet=1.
	w.climate._snow=0.
	var wet_grip:float=m.grip(w.pos())
	w.climate._wet=0.
	w.climate._snow=1.
	check(m.grip(w.pos())<wet_grip and wet_grip<1.,"weather affects shoe grip")
	w.climate._wet=wet
	w.climate._snow=snow
	s.saddle=1
	s.levels[1]=1
	s.tick(0.)
	check(s.is_mounted() and s.footprints.stamps==0,"no footfalls while riding")

func steer(surface:int):
	var reference:=Vector2.ZERO
	for hz in [30,45,60,90,120,144]:
		var dt:float=1./hz
		var tag:=" %d @%d"%[surface,hz]
		s.momentum=1.
		m.reset()
		m.walk(Vector2.UP,7.,.32,true)
		var d:=Vector2.ZERO
		for i in hz:
			d+=m.walk(Vector2.RIGHT,7.,dt,true)
			if i==0:check(m.mode==surface and absf(m.helm.angle_to(Vector2.UP))<.32,"finite helm speed"+tag)
		if hz==30:reference=d
		else:check(reference.distance_to(d)<.005,"repeatable one-second 90 degree turn"+tag)
		check(d.x>4. and d.y<-.31 and absf(d.y)<1.9 and m.velocity.distance_to(Vector2.RIGHT*7.)<.001,"tight turn completes"+tag)
		m.steer(Vector2(.1,.0),Vector2(.0,.0))
		check(s.momentum<.001 and m.velocity.is_zero_approx(),"no banked charge after collision"+tag)
		s.momentum=1.
		m.velocity=Vector2(3.,4.)
		m.steer(m.velocity*dt,Vector2(0.,4.)*dt)
		check(is_equal_approx(s.momentum,.8) and m.velocity.distance_to(Vector2(0.,4.))<.001,"glancing contact keeps tangent"+tag)
		m.walk(Vector2.LEFT,7.,dt,false)
		check(m.helm.is_zero_approx() and m.velocity.is_zero_approx(),"route overrides helm"+tag)
	s.tick(0.)

# Also simulate the full input -> terrain -> collision -> transport loop,
# so a tick-rate regression can be caught outside the isolated solver.
func drive_actual():
	for model in [0,1,3,5]:
		var start:Vector2=w.START if model<3 else SEA
		s.saddle=model if model<3 else 0
		s.ship=model-3 if model>=3 else 0
		s.levels[model]=1
		w.enter(start)
		var reference:=Vector2.ZERO
		for hz in [30,60,90,120]:
			m.reset()
			g.state="idle"
			g.hero.position=g.floor_pos(start)
			s.tick(0.)
			w.sea.update(g,w.pos(),model>=3,0.)
			var dt:float=1./hz
			for axis in [Vector2.DOWN,Vector2.RIGHT,Vector2.ZERO]:
				g.move_dir=axis
				for i in hz:
					g.update_hero(dt)
					w.sea.update(g,w.pos(),model>=3,dt)
					s.tick(dt)
			var tag:=" %d @%d"%[model,hz]
			var end:Vector2=w.pos()
			check(end.distance_to(start)>5. and m.velocity.is_zero_approx(),"stop after steering"+tag)
			if hz==30:reference=end
			else:check(reference.distance_to(end)<(.15 if model<3 else .06),"full path consistency"+tag)

func sea():
	g.quality=1
	for hull in 3:
		s.ship=hull
		s.levels[hull+3]=2
		w.enter(SEA)
		steer(2)
		g.move_dir=Vector2.RIGHT
		steps(142)
		var spray=w.sea.spray
		check(spray.oars>=2 and spray.stamps>spray.oars,"blade crossings and bow spray "+str(hull))
		check(spray.multimesh.visible_instance_count>0 and spray.multimesh.visible_instance_count<=spray.CAP,"bounded splash pool")
		g.move_dir=Vector2.DOWN
		steps(22)
		var wake=w.sea.wake
		check(wake.loads.size()==wake.track.size() and wake.loads[0]>.19,"turn displaces foam to port")
		var old:float=wake.loads[0]
		steps(28)
		check(wake.loads.has(old),"old foam retains the hull load")
		g.move_dir=Vector2.ZERO
		steps(83)
		check(spray.multimesh.visible_instance_count==0,"calm water after stopping")
		g.hero.position+=Vector3.RIGHT*5.
		w.sea.update(g,w.pos(),true,1./60.)
		check(spray.stamps==0 and spray.previous.size()==2 and wake.loads.is_empty(),"teleport discards old blade path")
		w.sea.update(g,w.pos(),false,1./60.)
		check(spray.previous.is_empty() and spray.multimesh.visible_instance_count==0,"landing resets spray")

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://motion20_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	s=g.stable
	m=g.motion
	w=g.wild
	surfaces()
	contact()
	boots()
	steer(1)
	sea()
	drive_actual()
	for path in [g.save_path,g.save_path+".profiles"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	g.queue_free()
	await process_frame
	print("MOTION20 ",checks," checks, ",errors.size()," failures ",errors)
	quit(1 if not errors.is_empty() else 0)
