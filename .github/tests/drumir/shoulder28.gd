extends "arsenal.gd"
## Run the live attack controller. A 72-step swing matches frames 72–143
## of cast_arm.gd. Repeat at phone rates, with a different aim each time.
var poses:=0
var casts:=0

func swing(hz:int,aim:Vector2):
	var hero=game.hero
	var rig:Skeleton3D=hero._rig
	var shoulder:=rig.find_bone("upperarm.r")
	var elbow:=rig.find_bone("lowerarm.r")
	var wrist:=rig.find_bone("wrist.r")
	var grip:=rig.find_bone("handslot.r")
	var previous:=Vector3.ZERO
	var drop:=Vector2.ZERO
	var peak:=0.
	var fastest:=0.
	var fired:=false
	game.bolts.clear()
	game.mana=game.max_mana
	game.begin_swing(aim)
	var dt:float=1./hz if hz else game.length_sec/72.
	for i in 120:
		game.elapsed+=dt
		game.update_hero(dt)
		var a:=rig.get_bone_global_pose(shoulder).origin
		var b:=rig.get_bone_global_pose(elbow).origin
		var c:=rig.get_bone_global_pose(wrist).origin
		var socket:=rig.get_bone_global_pose(grip)
		var shaft:=socket.basis.y.normalized()
		var arm:=rig.global_basis*(b-a)
		var fore:=rig.global_basis*(c-b)
		var height:=rad_to_deg(arm.angle_to(Vector3.DOWN))
		peak=maxf(peak,height)
		if i>0:fastest=maxf(fastest,rad_to_deg(previous.angle_to(arm)))
		previous=arm
		poses+=1
		check(arm.is_finite() and fore.is_finite() and height<73.,"elbow rises to shoulder")
		check(absf(a.distance_to(b)-rig.get_bone_rest(elbow).origin.length())<.0001,"upper arm length")
		check(absf(b.distance_to(c)-rig.get_bone_rest(wrist).origin.length())<.0001,"forearm length")
		check(rad_to_deg((-arm).angle_to(fore))<172.,"locked elbow")
		check((a-socket.origin).slide(shaft).length()>.30,"shaft crossing shoulder")
		if i==35 and not hz:drop.x=-arm.y
		if game.hero_hit.done and not fired:
			drop.y=-arm.y
			fired=true
			casts+=1
			if not hz:check(i==39,"release frame 111")
			check(-arm.y>.125 and absf(fore.y)<.08,"elbow carries wrist on release")
			check((rig.global_basis*shaft).normalized().dot(Vector3(aim.x,0.,aim.y))>.95,"downrange aim")
			check(game.bolts.size()==1,"one projectile")
			if game.bolts.size()==1:
				var bolt=game.bolts.front()
				var crystal:=rig.global_transform*socket*Vector3(0,1.077,0)
				check(bolt.dir.is_equal_approx(aim),"shot direction")
				check(crystal.distance_to(Vector3(bolt.p.x,bolt.h,bolt.p.y))<.0001,"shot from crystal")
		if game.state=="idle":break
	check(fired and game.state=="idle" and game.bolts.size()==1,"single release and recovery")
	if not hz:
		check(drop.x>.12 and fastest<9.,"side-view drop and angular step")
		print("SHOULDER28 race ",game.build.race," tier ",game.quality," drop metres 107/111 ",drop," peak ",peak," step ",fastest)
	tick(14)

func start():
	game=load("res://world.tscn").instantiate()
	game.save_path="user://shoulder28_%d.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	game.sound.set_enabled(false)
	game.set_process(false)
	game.set_physics_process(false)
	game.display16.adaptive=false
	for race in 3:
		for tier in 4:
			game.quality=tier
			game.display16.reset()
			setup(1,race)
			game.tune_rendering()
			check(game.hero._model.scale.is_equal_approx(game.hero.STATURE[race]),"race scale")
			check(game.detail_quality()==tier and game.hero.sculpt24.tier==(tier if tier>=2 else -1),"active garment")
			for f in game.foes:f.node.position=Vector3(5,0,-6)
			swing(0,UP)
			swing(30,UP.rotated(.21))
			swing(60,UP.rotated(-.21))
			swing(120,UP.rotated(.12))
			await process_frame
	game.queue_free()
	await process_frame
	print("SHOULDER28 ",checks," checks, ",casts," casts, ",poses," poses, ",failures," failures")
	quit(int(failures!=0))
