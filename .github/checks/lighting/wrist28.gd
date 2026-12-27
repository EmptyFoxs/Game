extends "moves28.gd"

# Match the still at the city gate. Follow the hero's root, never the wrist,
# so the two takes stay registered even if the hand or the weapon moves.
var lo:=Vector2.ONE
var hi:=Vector2.ZERO

func close_up(centre:Vector3,arm:Vector3):
	var rig:Skeleton3D=g.hero._rig
	var base:Transform3D=g.hero.global_transform
	await frame(base*centre,base.basis*arm)
	var inv:Transform3D=g.camera.global_transform.affine_inverse()
	var lens:=Vector2(9./16.,-1.)*.5/tan(deg_to_rad(g.camera.fov*.5))
	for bone in ["wrist.r","handslot.r"]:
		var p:=inv*rig.global_transform*rig.get_bone_global_pose(rig.find_bone(bone)).origin
		var screen:=Vector2(.5,.5)+lens*Vector2(p.x,p.y)/-p.z
		lo=lo.min(screen)
		hi=hi.max(screen)
		check(p.z < -g.camera.near and Rect2(.08,.14,.84,.72).has_point(screen),"%d %s %s"%[count,bone,screen])

func portrait():
	g.town.last_position=Vector2(18.,1.25)
	g.spawn_stage(0,true)
	g.watch.elapsed=528.
	g.watch.tick(.001)
	g.tune_rendering()
	for i in 48:g.hero.pose(DT,"idle",0.)
	for i in 72:
		var t:=smoothstep(6.,65.,float(i))
		await close_up(Vector3(.38,1.15,-.245).lerp(Vector3(.42,1.205,-.12),t),Vector3(.95,.405,-.45).lerp(Vector3(.91,.06,.065),t))
		g.hero.pose(1./24.,"idle",0.)
	print("GATE28 ",lo," ",hi)
	lo=Vector2.ONE
	hi=Vector2.ZERO

func contact():
	g.quest_taken=true
	g.watch.elapsed=528.
	g.spawn_stage(1)
	g.hero.position=Vector3(-.34,0,5.22)
	g.tune_rendering()
	g.begin_swing(g.xz(g.hero.position).direction_to(g.xz(g.foes[0].node.position)))
	var dt:float=g.length_sec/72.
	var released:=false
	for i in 96:
		g.step(dt)
		if g.hero_hit.done:released=true
		await close_up(Vector3(.38,1.22,-.47),Vector3(1.84,.19,-.39))
	check(released and g.state=="idle","release and return")
	print("RETURN28 ",lo," ",hi)

func sequence():
	await portrait()
	await contact()
	check(count==168,"frames")
