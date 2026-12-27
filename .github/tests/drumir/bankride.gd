extends "log28.gd"

# Ride from the starting gate via the workshop to the sea, turn round and
# ride back. Only the test stable is stocked. Drive the actual HUD stick.
const ROAD=preload("shore28.gd").WAY
var outside_root:Node3D
var wet:=false
var changes:=0
var distance:=0.
var walking:=0
var moving_ticks:=0
var reins_ticks:=0
var sea_ticks:=0
var remounts:=0
var on_foot:=false
var last_phase:=-1.
var last_hips:=0.
var biggest:=0.

func tick(n:int):
	for i in n:
		var start:Vector2=w.pos()
		super(1)
		if not outside_root or not failures.is_empty():continue
		var s=g.stable
		verify(w.active and w.root==outside_root and w.travel_target==null,"same map and stick")
		verify(w.sail()!=w.data.land(w.pos()) and g.hp>0. and g.page=="","navigable")
		distance+=start.distance_to(w.pos())
		if wet!=w.sail():
			wet=w.sail()
			changes+=1
		if wet:
			sea_ticks+=1
			verify(w.sea.boat.visible!=s.steed.mount.visible,"one departure support")
		else:
			if s.is_mounted() or s.steed.mount.visible:
				if on_foot:remounts+=1
				on_foot=false
				reins_ticks+=1
			else:
				# Nearby packs force a dismount and a short cooldown.
				verify(w.danger() or s.cooldown>0. or g.state not in ["idle","run"],"unexpected dismount "+str(w.pos()))
				walking+=1
				on_foot=true
			if w.sea.wake:
				verify(w.sea.wake.vertices==0 and not w.sea.wake.visible and w.sea.spray.multimesh.visible_instance_count==0,"dry land")
		if wet or s.steed.mount.visible or s.transfer.moving():verify(g.hero._seated and not g.hero.stepped,"no footstep")
		var rig:Skeleton3D=g.hero._rig
		var y:float=(rig.global_transform*rig.get_bone_global_pose(g.hero._hips).origin).y
		if s.transfer.moving() or (last_phase>0. and last_phase<1.):
			biggest=maxf(biggest,absf(y-last_hips))
			verify(absf(last_phase-s.transfer.phase)<=.03334,"half second")
		if s.transfer.moving():moving_ticks+=1
		last_phase=s.transfer.phase
		last_hips=y

func ride(kind:int):
	path="user://bankride_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.draft.preset()
	g.draft.race=kind
	g.draft.job=kind
	g.command("enter")
	g.muted=true
	g.display16.adaptive=false
	g.quality=0 if kind==1 else 3
	g.display16.shadow_mode=2 if kind==1 else 0
	g.display16.reset()
	g.stable.levels[kind]=2
	g.stable.saddle=kind
	g.stable.ship=kind
	g.stable.levels[3+kind]=2
	await press("world_open")
	tick(6)
	g.tune_rendering()
	var gate:Vector2=w.pos()
	outside_root=w.root
	wet=false
	changes=0
	distance=0.
	moving_ticks=0
	walking=0
	remounts=0
	on_foot=false
	reins_ticks=0
	sea_ticks=0
	last_phase=-1.
	biggest=0.
	verify(not w.sail() and g.stable.is_mounted(),"mounted departure")
	trail()
	if failures.is_empty():
		for p in ROAD.slice(1):
			steer(p)
			if not failures.is_empty():break
		if failures.is_empty():verify(w.sail() and changes==1,"launch")
	if failures.is_empty():
		for i in range(ROAD.size()-2,-1,-1):
			steer(ROAD[i])
			if not failures.is_empty():break
	if failures.is_empty():
		trail(true)
		steer(gate)
		verify(not w.sail() and changes==2 and moving_ticks==58 and biggest<.125,"both hand-offs")
		verify(reins_ticks>4000 and sea_ticks>60 and walking>0 and remounts>0,"auto-remount after danger")
		verify(g.stable.is_mounted() and g.stable.model_id==kind and w.pos().distance_to(gate)<.7,"arrive")
	print("BANKRIDE ",kind," m ",distance," mounted ",reins_ticks," on foot ",walking," remounts ",remounts," at sea ",sea_ticks," changes ",changes," arc ",moving_ticks," peak ",biggest," end ",w.pos()," start ",gate)
	outside_root=null
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

# Reverse the stick immediately on each land/water change. Never
# reposition the collision body during any of the six crossings.
func reverse_course():
	path="user://bankturn_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.draft.preset()
	g.command("enter")
	for kind in [1,2]:
		for hz in [30,60,120]:
			var s=g.stable
			s.saddle=kind
			s.ship=kind
			s.levels[kind]=2
			s.levels[kind+3]=2

			g.move_dir=Vector2.ZERO
			w.enter(Vector2(-244,16))
			var wet:=true
			var count:=0
			var prior:=0.
			var max_y:=0.
			var max_d:=0.
			var interrupted:=0
			var r:Skeleton3D=g.hero._rig
			var pos:Vector3
			var started:=false
			var scene_root=w.root
			for i in range(5*hz):
				if count<6:g.move_dir=Vector2.RIGHT if wet else Vector2.LEFT
				else:g.move_dir=Vector2.ZERO
				g.step(1./hz)
				verify(w.root==scene_root and g.hero._seated and not g.hero.stepped,"continuous turn")
				verify(w.sea.boat.visible!=bool(s.steed and s.steed.mount.visible) and not w.sea.needs_pose,"single pose")
				var phase:float=s.transfer.phase
				var delta:=absf(prior-phase)
				if wet!=w.sail():
					wet=w.sail()
					count+=1
					if prior>0. and prior<1.:interrupted+=1
				var at:Vector3=r.global_transform*r.get_bone_global_pose(g.hero._hips).origin
				if started:max_y=maxf(max_y,absf(pos.y-at.y))
				started=true
				max_d=maxf(max_d,delta)
				prior=phase
				pos=at
			verify(count==6 and interrupted>=3 and wet and prior==0.,"reverse without restarting")
			verify(max_d*hz<=2.0001 and max_y*hz<6.7,"step when reversing")
			for side in [-1.,1.]:
				var joint:=r.find_bone("handslot.r" if side>0. else "handslot.l")
				var palm:Vector3=r.global_transform*r.get_bone_global_pose(joint).origin
				var wheel:Vector3=w.sea.vessel.helm.global_transform*Vector3(.21*side,0.,0.)
				verify(palm.distance_to(wheel)<.001,"wheel recovered after turn")
			print("TURN ",kind," ",hz," flips ",count," partial ",interrupted," peak ",max_y," change ",max_d," end ",prior," wet ",wet)
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func run():
	root.size=Vector2i(1280,720)
	for kind in [1,2]:
		await ride(kind)
		if not failures.is_empty():break
	if failures.is_empty():await reverse_course()
	terrain.free()
	print("BANKRIDE ",checks," checks, ",steps," ticks, failures ",failures)
	quit(int(not failures.is_empty()))
