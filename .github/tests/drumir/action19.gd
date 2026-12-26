extends SceneTree

var g
var h
var checks:=0
var errors:=[]
var cap:=OS.get_environment("CAPTURE")

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		errors.append(label)
		push_error(label)

func frames():
	h.queue_redraw()
	await process_frame
	await process_frame

func snap(label:String):
	if cap=="" or DisplayServer.get_name()=="headless":return
	await frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(cap+"/"+label+".png")

func scene(job:=0,range_m:=1.4):
	g.build.job=job
	g.build.preset()
	g.quest_taken=true
	g.spawn_stage(1)
	g.panel("")
	g.hero.position=Vector3(0.,0.,10.)
	g.face=Vector2.UP
	g.move_dir=Vector2.ZERO
	g.aim(g.hero,g.face)
	g.hero.pose(.03,"idle",0.)
	g.grace=0.
	g.invulnerable=0.
	g.mana=14.
	g.cooldown[2]=.87
	var f=g.foes[0]
	f.node.position=g.hero.position+Vector3.FORWARD*range_m
	f.hp=18.
	f.maximum=100.
	f.active=true
	for i in range(1,g.foes.size()):
		g.foes[i].node.position=Vector3(6.+i*.95,0.,12.)
	g.update_camera(2.)
	return f

func play(hz:int):
	for i in hz:g.update_hero(1./hz)

func finishers(race:int):
	g.build.race=race
	for job in 3:
		for hz in [30,60,120]:
			var reach:float=g.action19.REACH[job]
			for dist in [.722,1.27,reach-.01]:
				var f=scene(job,dist)
				var label:=" race %d job %d @%d d %.2f"%[race,job,hz,dist]
				var other=g.foes[1]
				other.node.position=g.hero.position+Vector3.RIGHT*1.64
				var health:float=other.hp
				var mana:float=g.mana
				var original:Vector3=g.hero.position
				check(is_same(g.action19.target(),f),"correct marked target"+label)
				check(g.action19.begin(f),"start"+label)
				check(not g.action19.begin(f),"no duplicate"+label)
				play(hz)
				check(f.dead,"hit"+label)
				check(other.hp==health,"single target"+label)
				check(g.history.is_empty(),"no lethal echo"+label)
				check(g.action19.cooldown>0. and g.state=="idle","recovery"+label)
				check(g.hero.position.distance_to(original)<=g.action19.FOLLOW[job]+.001,"no teleport"+label)
				if job==0:check(other.stun>0.,"shield"+label)
				if job==1:check(g.mana==mana+12.,"mana"+label)
				if job==2:check(g.cooldown[2]==0.,"roll"+label)

func real_combat():
	var fx
	for child in h.get_parent().get_children():
		if child.get_script()==g.Fx:fx=child
	var previous:int=g.quality
	for job in 3:
		var f=scene(job,2.1 if job>0 else 1.83)
		g.watch.sneaking=true
		f.cool=.47
		check(g.action19.begin(f) and not g.watch.sneaking,"begin breaks stealth")
		for i in 45:
			g.step(1./60.)
			if f.dead:break
		check(f.dead,"actual AI combat "+str(job))
		check(g.elements.aura.sparks.any(func(e):return e.kind=="finish"),"class effect "+str(job))
		g.elements.aura.step(.132)
		for quality in [0,2]:
			g.quality=quality
			fx._process(.016)
			var brush=fx.arcana
			check(brush.mesh.get_surface_count()==1 and not brush.drawing and brush.stroke_lane==0.,"one ribbons surface")
			if brush.mesh.get_surface_count()==1:
				var vertices=brush.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
				var valid:=true
				for point in vertices:
					if not point.is_finite():valid=false
				check(valid and vertices.size()>18,"bounded class effects")
		g.elements.aura.step(.6)
		check(g.elements.aura.sparks.is_empty(),"no stale class effects")
	g.quality=previous

func eligibility():
	var f=scene()
	f.hp=19.
	check(not g.action19.begin(f),"healthy")
	f.breach=.9
	check(g.action19.begin(f),"breach")
	g.take_hit(12.,f)
	check(not g.action19.executing() and g.state=="idle","interrupted by damage")
	play(60)
	check(f.hp==19,"no delayed hit")
	f=scene()
	f.kind="boss"
	check(not g.action19.begin(f),"boss")
	f.kind="knight"
	f.veiled=true
	check(not g.action19.begin(f),"hidden")
	f.veiled=false
	f.hp=28.01
	f.breach=.8
	check(not g.action19.begin(f),"breach ceiling")
	f=scene(2)
	g.action19.begin(f)
	g.action(1)
	play(60)
	check(f.hp==18.,"guard cancel")
	f=scene(1,4.2)
	var cover:Vector2=g.xz(g.hero.position)+Vector2.UP*2.08
	check(g.elements.props.spawn("fence",cover),"cover spawned")
	check(not g.action19.begin(f),"no execution through cover")
	g.elements.props.clear()
	var blocker=g.foes[1]
	blocker.node.position=g.hero.position+Vector3.FORWARD*1.75
	check(not g.action19.begin(f),"no ray through a second enemy")
	blocker.node.position+=Vector3.RIGHT*1.65
	check(g.action19.begin(f),"clear shot")
	f.node.position+=Vector3.FORWARD*3.
	play(60)
	check(f.hp==18. and g.mana==14.,"escaped target")
	var stale=f
	scene(0)
	check(not g.action19.begin(stale),"old target cleared")

func blade_cover():
	var f=scene(0,4.2)
	var props=g.elements.props
	var p:=Vector2(0.,7.86)
	check(props.spawn("door",p),"enemy cover")
	g.hero.position.z=p.y+.74
	f.node.position.z=p.y-.66
	f.reach=1.91
	f.dir=Vector2.DOWN
	var hp:float=g.hp
	for i in 4:
		f.connected=false
		f.arc25=.63
		f.blade=PackedVector3Array([g.hero.position+Vector3.UP,g.hero.position+Vector3.UP*1.1])
		g.incoming_sweep(f,.68)
		check(f.connected,"hostile strike "+str(i))
		if i<3:check(g.hp==hp,"cover absorbed strike "+str(i))
	check(props.items.is_empty() and g.hp<hp,"fourth hit went through the broken door")
	check(g.hero._hit_push.y>.9,"incoming kick on axis")
	g.hero.react_to_hit(true,Vector2.LEFT)
	var left:float=g.hero._hit_side
	g.hero.react_to_hit(true,Vector2.LEFT)
	check(g.hero._hit_side==left,"side consistent")
	var heavy:float=g.hero._strength
	g.hero.react_to_hit(true,Vector2.RIGHT,true)
	check(g.hero._hit_side==-left and g.hero._strength<heavy*.5,"shield absorbed opposite impact")
	f=scene(1,3.)
	g.action19.begin(f)
	for i in 10:g.update_hero(1./60.)
	f.node.position+=Vector3.RIGHT*2.7
	play(60)
	check(f.hp==18. and g.mana==14.,"sidestep after channel commitment")

func tap(key:String):
	check(h.zones.has(key),"present "+key)
	if not h.zones.has(key):return
	var r:Rect2=h.zones[key]
	for down in [true,false]:
		var event:=InputEventScreenTouch.new()
		event.index=3
		event.position=r.get_center()
		event.pressed=down
		h._input(event)

func mobile():
	g.town.data.xp=10000
	g.paths.fresh()
	g.paths.selected=0
	var f=scene(1,2.52)
	h.touch=true
	for width in [1280,1600]:
		root.size=Vector2i(width,720)
		for layout in [[1,1,1],[0,2,0],[2,0,0],[2,2,2]]:
			g.touchpad.button_size=layout[0]
			g.touchpad.reach=layout[1]
			g.touchpad.rise=layout[2]
			await frames()
			check(h.zones.has("finish19"),"execution button at %s %s"%[width,layout])
			if not h.zones.has("finish19"):continue
			var rect:Rect2=h.zones.finish19
			check(Rect2(Vector2.ZERO,h.size).encloses(rect),"onscreen")
			for key in h.zones:
				if key!="finish19":check(not h.zones[key].intersects(rect),"overlap "+key)
			for i in 6:
				check(not rect.grow(h.action_radius(i)+10).has_point(h.action_center(i)),"thumb "+str(i))
	await snap("execution-ready")
	tap("finish19")
	check(g.action19.executing(),"touch dispatch")
	play(60)
	check(f.dead,"touch kill")
	g.touchpad.read_save(ConfigFile.new())
	f=scene(2)
	h.touch=false
	var key:=InputEventKey.new()
	key.physical_keycode=KEY_G
	key.pressed=true
	h._input(key)
	check(g.action19.executing(),"G triggers execution")
	play(60)
	check(f.dead,"G killed")
	g.panel("elem15")
	for i in [7,8,9]:
		await frames()
		tap("elem15_recipe_"+str(i))
		check(g.elements.codex.pick==i,"field guide "+str(i))
	await snap("execution-guide")
	g.panel("")

func breakables():
	var props=g.elements.props
	var p:=Vector2(0.,8.)
	var f=scene()
	f.node.position=Vector3(0.,0.,6.6)
	props.pending=false
	f.hp=500.
	f.maximum=500.
	check(props.spawn("powder",p),"supply")
	check(props.spawn("powder",p+Vector2.RIGHT*1.65),"second supply")
	check(props.spawn("oil",p+Vector2.LEFT*1.63),"oil")
	check(props.shot(p+Vector2.DOWN*1.5,p+Vector2.UP,INF,1),"arrow lights charge")
	check(props.items.size()==2 and props.fuses.size()==1,"single fuse")
	var hp:float=g.hp
	props.step(.84)
	check(f.hp==500. and g.hp==hp,"reaction window")
	props.step(.05)
	check(f.hp<500. and f.shove.length_squared()>1. and f.stun>.2,"pressure wave")
	check(g.hp==hp and g.motion.recoil.y>0.,"safe self knockback")
	check(props.fuses.size()==1 and props.items.is_empty(),"delayed chain")
	check(g.elements.pools.any(func(x):return x.kind=="burn"),"oil ignition")
	var health:float=f.hp
	props.step(1.)
	check(f.hp<health and props.fuses.is_empty(),"second charge exactly once")
	props.step(1.)
	check(props.chips.is_empty(),"debris cleared")
	f=scene()
	f.node.position=Vector3(0.,0.,6.6)
	check(props.spawn("powder",p),"wet charge")
	props.smash(p,.7)
	g.elements.spill("water",p,1.1)
	props.step(1.)
	check(f.hp==18. and props.fuses.is_empty(),"water extinguishes fuse")
	f=scene()
	f.node.position=Vector3(0.,0.,6.62)
	check(props.spawn("rime",p),"rime")
	props.shot(p+Vector2.DOWN,p+Vector2.UP,INF,1)
	check(props.items[0].hp==1 and g.elements.pools.is_empty(),"two-hit cover")
	props.shot(p+Vector2.DOWN,p+Vector2.UP,INF,1)
	check(props.items.is_empty() and g.elements.pools[0].kind=="ice","shattered geode")
	check(f.stun>0. and g.elements.grip(p)<.25,"chill and altered grip")
	check(props.spawn("powder",p),"cold charge")
	props.smash(p,.4)
	check(not props.fuses.is_empty(),"armed before transition")
	scene()
	check(props.fuses.is_empty() and props.chips.is_empty(),"no stale fuse")
	props.pending=false
	g.hero.position.z=10.4
	g.foes[0].node.position=Vector3(3.,0.,10.)
	check(props.spawn("door",p+Vector2.UP*2.2) and props.spawn("fence",p),"two barriers, far first")
	var start:Vector2=g.xz(g.hero.position)
	g.move_unit(g.hero,Vector2.UP*4.)
	check(g.hero.position.z>8.5,"earliest hit despite reversed insertion order")
	g.state="dodge"
	g.move_unit(g.hero,Vector2.UP*4.)
	check(g.hero.position.z>6.31 and props.items.size()==1,"roll breaks fence but stops at gate")
	g.state="idle"
	g.hero.position=g.floor_pos(start)
	props.clear()
	check(props.spawn("fence",p),"continuous wall")
	g.hero.position=g.floor_pos(p+Vector2(-.73,.535))
	for j in 35:g.move_unit(g.hero,Vector2(.04,-.001))
	check(g.hero.position.x>.66 and g.hero.position.z>8.53 and props.items.size()==1,"glancing slide across posts")

func locomotion():
	for hz in [30,60,120]:
		var dt:float=1./hz
		var m=g.motion
		m.mode=0
		m.velocity=Vector2.UP*5.
		var carry:Vector2=m.windup(Vector2.UP)
		check(m.windup(Vector2.DOWN).is_zero_approx(),"no reversal kick")
		var pos:=Vector2.ZERO
		for i in hz:pos+=m.commit(Vector2.ZERO,carry,dt*i,dt)
		check(pos.distance_to(Vector2.UP*.22)<.00001,"integrated inertia %d"%hz)
		m.reset()
	scene(0)
	g.move_dir=Vector2.UP
	for i in 14:g.update_hero(1./60.)
	var at:Vector3=g.hero.position
	g.move_dir=Vector2.ZERO
	g.begin_swing(Vector2.UP)
	for i in 9:g.update_hero(1./60.)
	check(g.hero.position.z<at.z-.17 and g.hero.position.z>at.z-.34,"actual planted swing")
	scene()
	var hero=g.hero
	hero.sneaking=true
	for i in 20:hero.pose(1./60.,"idle",0.)
	var crouch:float=hero._rig.get_bone_global_pose(hero._hips).origin.y
	check(hero._crouch>.99,"crouched stance")
	hero.sneaking=false
	for i in 20:hero.pose(1./60.,"idle",0.)
	check(hero._rig.get_bone_global_pose(hero._hips).origin.y>crouch+.1,"released stance")
	g.wild.enter(g.wild.START)
	var origin:Vector3=g.hero.position
	g.watch.sneaking=true
	g.move_dir=Vector2.RIGHT
	for i in 15:
		g.hero.position=origin
		g.update_hero(1./60.)
	var speed:float=g.motion.velocity.length()
	check(g.hero.sneaking and speed>.15,"crouched in world")
	g.watch.break_cover()
	g.hero.position=origin
	g.motion.reset()
	for i in 15:
		g.hero.position=origin
		g.update_hero(1./60.)
	check(not g.hero.sneaking and absf(speed/g.motion.velocity.length()-.63)<.01,"stealth speed")
	g.move_dir=Vector2.ZERO
	g.wild.enter(g.wild.packs.lair(0)+Vector2(6.,0.))
	for i in 24:g.step(1./30.)
	var props=g.elements.props
	check(props.items.any(func(item):return item.kind in ["rime","powder"]),"streamed hostile camp")
	check(props.items.size()+props.fuses.size()<=12 and props.chips.size()<=32,"camp limits")

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://action19_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.draft.preset()
	g.command("enter")
	g.sound.set_enabled(false)
	h=g.hud
	for race in 3:
		finishers(race)
		await process_frame
	g.build.race=0
	real_combat()
	eligibility()
	blade_cover()
	breakables()
	locomotion()
	await mobile()
	check(checks>850,"all suites completed")
	var path:String=g.save_path
	g.queue_free()
	await process_frame
	for entry in [path,path+".profiles"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(entry))
	print("ACTION19 ",checks," checks, ",errors.size()," failures ",errors)
	quit(int(not errors.is_empty()))
