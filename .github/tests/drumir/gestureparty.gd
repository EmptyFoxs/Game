extends SceneTree
# Drive the real favour command, clip sampler, turn controller and both rigs.
# The pause menu must not consume the cue or run the skill clock.
var g
var c
var t
var checks:=0
var failures:=0
var worst:=0.
var reach:=1.
var squat:=0.
var sole_error:=0.

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,msg:String):
	checks+=1
	if ok:return
	if failures<10:printerr("FAIL gestureparty ",msg)
	failures+=1

func joint(n,name:String)->Vector3:
	var r:Skeleton3D=n._rig
	return r.global_transform*r.get_bone_global_pose(r.find_bone(name)).origin

func sample(hz:int,quality:int):
	g.quality=quality
	g.display16.shadow_mode=quality%3
	g.tune_rendering()
	c.clear()
	var dt:=1./hz
	c.party=[0,1]
	t.kind="walk"
	var here:Vector2=g.xz(g.hero.position)
	t.traps=[]
	t.points=[]
	for k in hz:c.tick(t,dt)
	var m:Dictionary=c.march.members[0]
	var e:Dictionary=c.march.members[1]
	var n=m.node
	var a=e.node
	var start:=joint(n,"hips")
	var heel:=joint(n,"footR")
	var hand:=joint(a,"hand.r")
	var elbow:=joint(a,"lowerarm.r")
	var max_reach:=-1.
	var lowest:=start.y
	t.kind="listen"
	t.signal_id=1
	t.points=[{"at":here+Vector2.RIGHT*4.,"used":false},{"at":here+Vector2(-6.,-8.),"used":false}]
	for d in [3.2,1.9]:
		var at:Vector2=here+Vector2.LEFT*d
		t.traps.append({"model":t.marker("hazard",at),"at":at})
	c.tick(t,dt)
	check(m.action_at==t.traps[1].at and not t.traps[1].model.visible and t.traps[0].model.visible,"nearest wire")
	check(e.action_at==t.points[1].at and c.delay[1]>0.,"correct sign")
	var frozen:float=m.act
	g.panel("pause")
	for k in 6:c.tick(t,dt)
	check(m.act==frozen,"paused")
	g.panel("")
	for k in hz*2:
		c.tick(t,dt)
		var fresh:=joint(a,"hand.r")
		var hinge:=joint(a,"lowerarm.r")
		worst=maxf(worst,hand.distance_to(fresh)*hz)
		check(fresh.is_finite() and hand.distance_to(fresh)<7.*dt,"hand jump")
		check(absf(fresh.distance_to(hinge)-hand.distance_to(elbow))<.002,"forearm stretched")
		hand=fresh
		elbow=hinge
		var h:=joint(n,"hips")
		lowest=minf(lowest,h.y)
		# On the initial pivot either foot can lift. Through the
		# crouch itself, both feet must stay at the standing height.
		var left:=absf(heel.y-joint(n,"footL").y)
		var right:=absf(heel.y-joint(n,"footR").y)
		sole_error=maxf(sole_error,maxf(left,right) if n._gait==0. else minf(left,right))
		if k>hz*.47 and k<hz*.87:
			var toward:Vector2=g.xz(hinge).direction_to(e.action_at)
			var dot:float=g.xz(hinge).direction_to(g.xz(fresh)).dot(toward)
			max_reach=maxf(max_reach,dot)
			check(dot>.93 and m.look.dot(g.xz(n.position).direction_to(m.action_at))>.96,"facing mark")
	squat=maxf(squat,start.y-lowest)
	reach=minf(reach,max_reach)
	check(start.y-lowest>.22 and joint(n,"hips").y>start.y-.03,"crouch and recover")
	check(m.act==0. and e.act==0. and t.traps[0].model.visible,"cooldown")
	check(g.display16.shadow_mode==quality%3,"independent shadows")
	for item in t.traps:item.model.queue_free()
	t.traps=[]
	t.points=[]
	t.kind="walk"

func exchange(i:int,request:int):
	c.requests[i]=request
	g.panel("pause")
	g.command("company23")
	g.command("company23_view"+str(i))
	var id:="company23_talk%d_%d"%[i,request]
	g.command(id)
	g.command(id)
	g.command("company23_back")
	g.command("resume")
	check(g.page=="" and c.requests[i]==request+1 and c.replies==[i],"single command")
	g.notice_time=.7
	c.tick(t,.016)
	check(c.replies==[i],"protect active subtitle")
	g.notice_time=0.
	c.tick(t,.016)
	var m:Dictionary=c.march.members[i]
	check(c.replies.is_empty() and m.reply and m.act>0. and m.spoken,"gesture after dialogue")
	check(g.notice.contains(c.name_of(i)) and not g.notice.contains("["),"spoken caption")
	for j in 128:c.tick(t,1./60.)
	check(m.act==0. and c.replies.is_empty(),"return to walk")

func run():
	root.size=Vector2i(1280,720)
	g=load("res://world.tscn").instantiate()
	g.save_path="user://gestureparty-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	g.muted=true
	g.display16.adaptive=false
	t=g.trail
	c=t.company
	t.index=12
	t.decisions[0]=0
	t.decisions[5]=1
	t.voyage._launch(t,0,true)
	g.hero.position=g.floor_pos(Vector2(-64,96))
	g.face=Vector2.UP
	for level in 4:
		for hz in [30,60]:sample(hz,level)
		# Let the render server retire replaced materials between tiers.
		await process_frame
		if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
	check(sole_error<.025,"support foot")
	for i in 2:
		for request in [0,2,3,5]:exchange(i,request)
	c.clear()
	check(c.replies.is_empty() and c.march.members.is_empty(),"clean exit")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	t.set_area(false)
	g.queue_free()
	t=null
	c=null
	g=null
	await process_frame
	await process_frame
	print("GESTUREPARTY ",checks," checks, ",failures," failures, speed ",worst," reach ",reach," crouch ",squat," foot ",sole_error)
	quit(1 if failures>0 else 0)
