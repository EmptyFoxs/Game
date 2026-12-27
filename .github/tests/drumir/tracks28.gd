extends SceneTree
# Contact regression for the in-game hero and the same three walks used
# by the gallery. The headless rendering server does not retain GPU data,
# so verify the pool lifetime, skeleton and the actual projection routine.
const Tracks=preload("res://wander28/tracks.gd")
const Ground=Tracks.Ground
const DT:=1./60.
var g
var w
var checks:=0
var failures:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	run.call_deferred()

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(label)

func tick(n:int):
	for i in n:g.step(DT)

func quality(value:int):
	g.quality=value
	g.display16.reset()
	g.tune_rendering()

func walk(area:int,material:int):
	w.travel_time=0.
	w.enter(w.center(area)+Vector2(-37.,-5.))
	var start:Vector2=w.pos()
	check(w.climate.tracks==null,"no trail on entry")
	g.move_dir=Vector2.RIGHT*.52
	var last:=-1
	var max_tilt:=0.
	var total:=0
	for i in 120:
		g.step(DT)
		var t:Tracks=w.climate.tracks
		if not t or t.stamps==total:continue
		check(t.stamps==total+1,"single contact")
		total=t.stamps
		var h=g.hero
		var side:=0 if h._planted[0] else 1
		check(side!=last and h._planted[side],"alternate planted feet")
		last=side
		var rig:Skeleton3D=h._rig
		var foot:Vector3=rig.global_transform*rig.get_bone_global_pose(h._legs[side][2]).origin
		var p:Vector2=g.xz(foot)
		check(absf(foot.y-w.scenery.elevation(p)-.119*rig.global_basis.y.length())<.05,"IK heel reached soil")
		var forward:=Vector2(sin(h._heading[side]),cos(h._heading[side]))
		p+=forward*(.053*rig.global_basis.z.length())
		check(t._ground(w,p)==material,"terrain "+str(area))
		var sole:=t._sole(w.scenery,p,forward,rig.global_basis)
		check(sole.is_finite() and sole.basis.y.y>.78 and sole.basis.z.dot(Vector3(forward.x,0,forward.y))>.78,"shoe orientation")
		max_tilt=maxf(max_tilt,sole.basis.y.angle_to(Vector3.UP))
		for z in [-.15,0.,.15]:
			var sample:=sole*Vector3(0,0,z)
			var gap:float=sample.y-w.scenery.elevation(g.xz(sample))+.018
			check(gap>-.006 and gap<.025,"slope clearance "+str(gap))
		var ttl:=t.until[t.cursor-1]-t.clock
		check(ttl>2.6 and ttl<5.2,"persistent soft tread")
	g.move_dir=Vector2.ZERO
	check(g.page=="" and w.pos().distance_to(start)>5. and total>=5,"actual walk "+str(area))
	if area!=9:check(max_tilt>.08,"sloping trail")
	print("WALK28 ",area," steps ",total," tilt ",rad_to_deg(max_tilt))
	tick(15)
	var t:Tracks=w.climate.tracks
	if not t:return
	var stopped:=t.stamps
	tick(20)
	check(stopped==t.stamps,"idle does not stamp")
	check(t.multimesh.mesh.get_surface_count()==1 and t.multimesh.instance_count==20,"single fixed batch")
	check(t.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and not is_instance_valid(g.stable.footprints),"no duplicate draw")
	if area==7:
		tick(288)
		check(t.stamps==0 and t.multimesh.visible_instance_count==0,"fade out")
	else:
		g.watch.elapsed+=60.
		tick(1)
		check(t.stamps==0 and t.multimesh.visible_instance_count==0,"camp time skips stale prints")

func unsupported(t:Tracks):
	var h=g.hero
	var p:Vector3=h.position
	var count:=0
	for i in 45:
		h.position+=Vector3.RIGHT*.05
		h.position.y=w.scenery.elevation(w.pos())+.7
		h.pose(DT,"run",0.)
		t.walk(w,DT)
		if h._planted.has(true):count+=1
	check(count>4 and t.stamps==0,"unreachable ground cannot leave tracks")
	h.position=p
	h.pose(0.,"idle",0.)

func surfaces(t:Tracks):
	var p:Vector2=w.pos()
	check(t._ground(w,w.center(9))==Ground.HARD,"village pavement")
	var plain:=Vector2(-46.,-30.)
	w.climate._wet=0.
	check(t._ground(w,plain)==Ground.HARD,"dry meadow")
	w.climate._wet=.82
	check(t._ground(w,plain)==Ground.MUD,"wet meadow")
	var river:=Vector2(-48.,0.)
	river.y=9.2+sin(river.x*.074)*8.6+sin(river.x*.271)*1.2+sin(river.x*.015)*17.
	check(t._ground(w,river)==Ground.WATER,"river ripple instead of tread")
	g.elements.pools.append({"kind":"water","r":1.1,"p":p})
	check(t._ground(w,p)==Ground.WATER,"water pool")
	g.elements.pools.pop_back()
	check(not t._dry_land(w,Vector2(-420,16)),"sea rejected")

func transitions():
	var t:Tracks=w.climate.tracks
	if not t:return
	unsupported(t)
	surfaces(t)
	g.stable.saddle=1
	g.stable.levels[1]=1
	g.stable.tick(0.)
	g.move_dir=Vector2.RIGHT*.51
	tick(36)
	check(g.stable.is_mounted() and g.hero._seated and t.stamps==0,"horse has its own hoof effects")
	g.stable.saddle=0
	g.stable.tick(0.)
	tick(48)
	check(t.stamps>=1,"dismount restores walking")
	for q in [1,0,2]:
		quality(q)
		tick(50)
		if q<2:
			check(w.climate.tracks==null and is_instance_valid(g.stable.footprints),"classic footprints "+str(q))
		else:
			check(w.climate.tracks!=null and not is_instance_valid(g.stable.footprints),"high quality resumes")
	g.move_dir=Vector2.ZERO
	w.enter(Vector2(-420,16))
	g.move_dir=Vector2.RIGHT
	tick(40)
	check(w.sail() and w.climate.tracks==null,"no boot trail on a ship")
	g.move_dir=Vector2.ZERO
	g.spawn_stage(0,true)
	check(not w.active and w.climate.tracks==null,"unloaded")

func run():
	seed(117)
	g=load("res://world.tscn").instantiate()
	g.save_path="user://tracks28_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	g.display16.adaptive=false
	quality(3)
	w=g.wild
	for area in [7,11,9]:
		walk(area,{7:Ground.SAND,11:Ground.SNOW,9:Ground.MUD}[area])
		await process_frame
	transitions()
	g.queue_free()
	await process_frame
	await process_frame
	print("TRACKS28 ",checks," checks, ",failures," failures")
	quit(int(failures>0))
