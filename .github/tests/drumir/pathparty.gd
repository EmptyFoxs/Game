extends SceneTree
# Move the hero and both companions through a real pair of diagonal lots
# from chapter 1. The broad avenues are too wide to exercise this issue.
const CENTRE:=Vector2(-48.,80.)
const DT:=1./60.
var axis:=Vector2(1.,-1.).normalized()
var g
var t
var v
var c
var m
var checks:=0
var failures:=0
var frames:=0
var min_pair:=INF
var min_hero:=INF
var max_lag:=0.

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,reason:String):
	checks+=1
	if ok:return
	if failures<20:printerr("FAIL pathparty ",c.party," ",reason," at ",frames," hero ",g.xz(g.hero.position))
	failures+=1

func pos(i:int)->Vector2:
	return g.xz(m.members[i].node.position)

func spawn(at:Vector2,direction:Vector2):
	c.clear()
	g.motion.reset()
	g.move_dir=Vector2.ZERO
	g.face=direction
	g.hero.position=g.floor_pos(at)
	t.tick(DT)
	check(m.members.size()==c.party.size(),"party")
	for i in c.party:
		check(g.in_bounds(pos(i),.345),"spawn")
		check(m.members[i].look.dot(direction)>.98,"rig direction")

func record(dt:float):
	var old:={}
	for i in c.party:old[i]=pos(i)
	t.tick(dt)
	frames+=1
	var hero:Vector2=g.xz(g.hero.position)
	var window:Vector4=v.land._scenery.get_shader_parameter("followers")
	check(Vector2(window.x,window.y).distance_to(pos(c.party[0])-hero)<.001 and Vector2(window.z,window.w).distance_to(pos(c.party[1])-hero if c.party.size()>1 else Vector2.ZERO)<.001,"live roof opening")
	if c.party.size()>1:min_pair=minf(min_pair,pos(c.party[0]).distance_to(pos(c.party[1])))
	for i in c.party:
		var at:=pos(i)
		min_hero=minf(min_hero,at.distance_to(hero))
		max_lag=maxf(max_lag,at.distance_to(hero))
		check(g.in_bounds(at,.345),"through masonry")
		check(at.distance_to(old[i])<8.01*dt,"jump")
		check(m.members[i].velocity.is_finite(),"velocity")

func settle(dt:float):
	for j in ceili(1.45/dt):record(dt)
	for i in c.party:
		var member:Dictionary=m.members[i]
		check(member.velocity.length()<.05 and not member.walk,"idle")
		check(member.look.dot(pos(i).direction_to(g.xz(g.hero.position)))>.98,"face the hero")

func gates(speed:float,dt:float,turn:float,offset:float,pause:=true):
	var mid:=CENTRE+axis.orthogonal()*offset
	var start:=mid-axis*8.
	var end:=mid+axis*turn
	check(g.clear_path(start,end,.345),"gate centreline")
	check(not g.clear_path(mid-axis.orthogonal(),mid+axis.orthogonal(),.345),"gate walls")
	spawn(start,axis)
	for goal in [end,start]:
		var queue:=false
		for k in ceili(start.distance_to(end)/(dt*speed)):
			var h:Vector2=g.xz(g.hero.position)
			g.move_unit(g.hero,h.move_toward(goal,speed*dt)-h)
			record(dt)
			if absf((pos(c.party[0])-CENTRE).dot(axis))<.25:
				var spread:Vector2=pos(c.party[1])-pos(c.party[0]) if c.party.size()>1 else g.xz(g.hero.position)-pos(c.party[0])
				if absf(spread.dot(axis))>.9 and absf(spread.cross(axis))<.4:queue=true
		check(g.xz(g.hero.position).distance_to(goal)<.01,"route")
		if turn>=7. and c.party.size()>1:check(queue,"single file")
		if pause or goal==start:settle(dt)
		if turn>=7. and c.party.size()>1:check(pos(c.party[0]).distance_to(pos(c.party[1]))>2.25,"wings reopen")

func corners():
	# Follow the outer edge only 6 mm beyond clearance on a 90° turn.
	# At 30 Hz a corner can fall between two stride samples.
	for side in [1.,-1.]:
		var lot:Rect2
		for box:Rect2 in v.blocks:
			if box.has_point(Vector2(-80.,80.)):lot=box
		check(lot.has_area(),"chapter one workshop")
		var corner:=lot.get_center()+(lot.size*.5+Vector2.ONE*.351)*Vector2(1.,side)
		spawn(corner-Vector2.RIGHT*5.,Vector2.RIGHT)
		for leg in [Vector2.RIGHT,Vector2.UP*side]:
			for k in 30:
				g.move_unit(g.hero,leg*(5./30.))
				record(1./30.)
		settle(1./30.)
		for i in c.party:
			check(pos(i).distance_to(g.xz(g.hero.position))<2.8,"both rounded the corner")

func arrive():
	var speaker:Vector2=v.goal
	var front:=Vector2(sin(g.YAW),cos(g.YAW))
	for j in 8:
		var dir:=Vector2.UP.rotated(j*PI*.25)
		spawn(speaker-dir*4.4,dir)
		g.move_dir=dir
		for k in 27:
			g.update_hero(DT)
			record(DT)
		g.move_dir=Vector2.ZERO
		for k in 30:
			g.update_hero(DT)
			record(DT)
		settle(DT)
		check(v.can_use(g),"reach speaker")
		var here:Vector2=g.xz(g.hero.position)
		for i in c.party:
			var at:=pos(i)
			var closest:=Geometry2D.get_closest_point_to_segment(at,here,speaker)
			check(closest.distance_to(at)>1.,"clear interaction")
			for focus in [speaker,here]:
				var d:Vector2=at-focus
				check(d.dot(front)<=.04 or d.dot(front)>2.35 or absf(d.cross(front))>.78,"clear sight line")
	var before:Array=c.party.map(pos)
	g.command("voy_use")
	check(g.page=="trail_voyage","open dialogue")
	for k in 20:c.tick(t,DT)
	check(before==c.party.map(pos),"freeze during dialogue")

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://pathparty-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.sound.set_enabled(false)
	g.set_process(false)
	g.set_physics_process(false)
	g.draft.preset()
	g.command("enter")
	t=g.trail
	v=t.voyage
	c=t.company
	m=c.march
	t.decisions[0]=0
	t.index=12
	v._launch(t,0,true)
	for i in 5:
		for j in range(-1,5):
			if i==j:continue
			c.party=[i] if j<0 else [i,j]
			var errors:=failures
			if g.page!="":g.panel("")
			gates(5.,DT,8.,0.)
			gates(5.,DT,0.,0.)
			gates(5.,DT,2.,0.)
			gates(5.,DT,1.,0.,false)
			gates(7.,1./30.,8.,.3)
			gates(2.,1./30.,8.,-.3)
			if j>=0:
				corners()
				arrive()
			check(min_pair>.78 and min_hero>.78,"spacing")
			check(max_lag<4.2,"companions stay near")
			c.clear()
			v.land.focus(g.xz(g.hero.position))
			check(v.land._scenery.get_shader_parameter("followers")==Vector4.ZERO,"solo opening restored")
			print("PATH28 ",c.party," failures ",failures-errors," hero %.3f..%.3f m, separation %.3f m"%[min_hero,max_lag,min_pair])
			await process_frame
	t.set_area(false)
	check(m.members.is_empty() and not m.started,"leave")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	# The last interaction can leave an Ogg playing on the headless driver.
	t.speech.stop()
	if is_instance_valid(t.speech.track):
		t.speech.track.stream=null
	g.queue_free()
	await process_frame
	await process_frame
	m=null
	c=null
	v=null
	t=null
	g=null
	for i in 8:
		OS.delay_msec(35)
		await process_frame
	print("PATHPARTY ",checks," checks, ",failures," failures, ",frames," frames, pair >= %.3f, hero %.3f..%.3f"%[min_pair,min_hero,max_lag])
	quit(0 if failures==0 else 1)
