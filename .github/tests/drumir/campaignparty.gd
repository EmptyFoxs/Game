extends SceneTree
# Start at two chapter checkpoints. From begin() onward the game owns
# the objective layout, AI, cooldowns, movement and transition to part two.
const DT:=1./60.
var g
var t
var c
var checks:=0
var failures:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,label:String)->bool:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL campaignparty ",t.index+1,".",t.step+1," ",label," page ",g.page," at ",g.xz(g.hero.position))
	return ok

func draw():
	g.update_camera(1.)
	g.hud.queue_redraw()
	await process_frame
	await process_frame

func touch(at:Vector2,down:bool):
	var event:=InputEventScreenTouch.new()
	event.index=1
	event.position=at
	event.pressed=down
	g.hud._input(event)

func tap(key:String):
	await draw()
	if not check(g.hud.zones.has(key),"missing "+key):return
	var zone:Rect2=g.hud.zones[key]
	check(Rect2(Vector2.ZERO,g.hud.size).encloses(zone) and zone.size.y>=48.,"clipped "+key)
	touch(zone.get_center(),true)
	touch(zone.get_center(),false)

func open(chapter:int,kind:String):
	g=load("res://world.tscn").instantiate()
	g.save_path="user://campaignparty-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.hud.touch=true
	g.draft.preset()
	g.command("enter")
	t=g.trail
	c=t.company
	t.index=chapter-1
	# Rescue Mel first. Otherwise chapter 6 can recruit him only after
	# the conversation in the second part.
	t.decisions[0]=1
	g.command("trail_map")
	await tap("company23")
	for i in [0,1]:
		await tap("company23_view"+str(i))
		await tap("company23_add"+str(i))
		if i==1:await tap("company23_talk1_0")
	await tap("company23_back")
	check(c.party==[0,1] and c.requests[1]==1,"recruited both and accepted Mel's request")
	t.begin()
	await draw()
	check(t.active and t.step==0 and t.kind==kind and g.page=="","chapter opening "+kind)

func close():
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.queue_free()
	await process_frame

func clear_lane(target:Vector2):
	var here:Vector2=g.xz(g.hero.position)
	for i in [0,1]:
		var pos:Vector2=g.xz(c.march.members[i].node.position)
		var gap:=pos.distance_to(Geometry2D.get_closest_point_to_segment(pos,here,target))
		check(gap>.88 and pos.distance_to(here)<4.,"companion %d clearance %.2f"%[i,gap])

func listen():
	await open(6,"listen")
	if not check(t.points.size()==3 and t.signal_id==0,"three real signs"):return
	var goal:Vector2=t.points[t.signal_id].at
	var start:Vector2=g.xz(g.hero.position)
	g.command("trail_use")
	check(not t.done and not t.points[t.signal_id].used,"cannot confirm remotely")
	g.step(DT)
	if not check(c.march.members.size()==2,"companions present"):return
	var mel:Dictionary=c.march.members[1]
	check(c.delay[1]>0. and mel.act>0. and not mel.reply and mel.action_at==goal,"Mel points at correct stone")
	for frame in 44:g.step(DT)
	check(mel.look.dot(g.xz(mel.node.position).direction_to(goal))>.96,"Mel faces stone")
	await tap("trail_go")
	check(t.guided and g.destination==goal,"follow Mel instead of closest sign")
	for frame in 720:
		g.step(DT)
		if t.can_touch():break
	check(t.can_touch() and t.nearby==t.signal_id and not t.guided,"walk reached correct sign")
	for frame in 60:g.step(DT)
	clear_lane(goal)
	await tap("trail_use")
	check(t.done and t.misses==0 and t.points[t.signal_id].used,"sign confirmed by touch")
	var misses:int=t.misses
	for frame in 40:g.step(DT)
	check(t.step==1 and t.kind=="meet" and c.requests[1]==2,"first favour reported at next checkpoint")
	print("CAMPAIGNPARTY listen ",start," -> ",goal," misses ",misses," favour ",c.requests[1])
	# He can gesture here, but the choice that restores his voice is ahead.
	var trust:int=c.trust(t,1)
	for cmd in ["pause","company23","company23_view1","company23_talk1_2","company23_back","resume"]:
		await tap(cmd)
	check(g.page=="" and c.requests[1]==3 and c.trust(t,1)==trust+1,"reported favour raised trust")
	for frame in 360:
		g.step(DT)
		if mel.reply and mel.act>0.:break
	check(mel.reply and mel.act>0. and not mel.get("spoken",true),"reply must be a silent gesture")
	check(g.notice.contains("Мел отбивает ответ") and t.speech.queued.is_empty(),"gesture subtitle, no queued speech")
	for frame in 45:g.step(DT)
	check(mel.look.dot(g.xz(mel.node.position).direction_to(g.xz(g.hero.position)))>.96,"reply faces hero")
	print("CAMPAIGNPARTY before voice ",g.notice," trust ",trust," -> ",c.trust(t,1))

func escape():
	await open(32,"escape")
	if not check(t.traps.size()==4 and g.alive_count()==3,"real tripwires and pursuit"):return
	var trap:Dictionary=t.traps[0]
	var start:Vector2=g.xz(g.hero.position)
	var initial:float=g.hp
	var pad:=Vector2(159,g.hud.size.y-157)
	touch(pad,true)
	if not check(g.hud.stick_id==1,"movement stick"):return
	var event:=InputEventScreenDrag.new()
	event.index=1
	var disarmed:=false
	var passed:=false
	for frame in 720:
		var pos:Vector2=g.xz(g.hero.position)
		var target:Vector2=t.destination if passed else trap.at
		var forward:Vector2=g.camera.unproject_position(g.floor_pos(target))-g.camera.unproject_position(g.hero.position)
		event.position=pad+forward.normalized()*92.
		g.hud._input(event)
		g.step(DT)
		if not disarmed and not trap.model.visible:
			var master:Dictionary=c.march.members[0]
			var gap:float=g.xz(g.hero.position).distance_to(trap.at)
			check(gap>1.65 and gap<3.45 and g.hp==initial,"disarmed before damage radius")
			check(c.delay[0]>0. and master.act>0. and not master.reply and master.action_at==trap.at,"Master unhooks real tripwire")
			clear_lane(trap.at)
			print("CAMPAIGNPARTY escape ",start," -> ",trap.at," disarmed at ",gap," m")
			disarmed=true
		if not passed and g.xz(g.hero.position).distance_to(trap.at)<.35:
			passed=true
			check(disarmed and g.hp==initial,"crossed disarmed trap unharmed")
		if t.done or g.hp<=0:break
	touch(pad,false)
	check(passed and t.done and g.hp>0,"exit reached through pursuit")
	for frame in 40:g.step(DT)
	check(t.step==1 and t.kind=="lights","escaped into next encounter")

func run():
	root.size=Vector2i(1280,720)
	await listen()
	await close()
	root.size=Vector2i(1600,720)
	await escape()
	await close()
	print("CAMPAIGNPARTY ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
