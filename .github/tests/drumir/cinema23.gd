extends SceneTree
## Play every cut against the live world. No UI fixture or voice engine is
## required. Save files, quest progress and wardrobe must survive replays.
var g
var t
var c
var checks:=0
var failures:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,what:String):
	checks+=1
	if ok:return
	failures+=1
	if failures<=20:printerr("cinema23 ",t.index," ",what)

func setup(i:int,branch:=1):
	t.fresh()
	t.speech.mode=2
	t.index=i
	t.decisions={0:branch,6:1,9:1,10:1}
	t.decisions.erase(i)
	t.step=t.steps23().find("meet")
	t.begin()
	g.hero.position=g.floor_pos(t.destination+Vector2(.4,1.3))
	t.tick(.02)
	g.update_camera(1.)
	check(t.can_touch() and t.kind=="meet","witness")

func ui():
	g.hud.queue_redraw()
	await process_frame
	await process_frame
	var zones:Dictionary=g.hud.zones
	for key in ["film23_skip","film23_replay"]:
		check(zones.has(key),"touch "+key)
		if not zones.has(key):continue
		check(Rect2(Vector2.ZERO,g.hud.size).encloses(zones[key]),"screen "+key)
		for other in zones:
			if other!=key:check(not zones[key].intersects(zones[other]),"overlap "+other)

func inspect_clip(i:int):
	check(c.active and paused and g.page==c.PAGE,"running")
	if not c.active:return
	check(not g.units.visible and c.shot.act==i,"cast")
	check(c.cues.size()==3 and c.marks.size()==4,"speech")
	var titles:=[]
	for row in c.cues:
		check(not row.speaker.is_empty() and not row.text.is_empty() and row.duration>.5,"caption")
		var rows:Array=c.wrap_text(g.hud,row.text,780.)
		check(rows.size()<=2,"wrap")
		titles.append(row.key)
	check(titles[0]!=titles[1] and titles[1]!=titles[2],"unique cue")
	await ui()
	var visited:={}
	var last:=-1
	var n:=0
	while c.active and c.elapsed<c.duration-.15 and n<400:
		c.tick(t,.105)
		if not c.active:break
		var shot=c.shot
		visited[shot.cut]=true
		check(shot.hero.position.is_finite() and g.camera.transform.is_finite(),"pose")
		check(g.camera.global_position.distance_to(shot.aim)>.85,"camera spacing")
		check(c.place>=last,"monotonic")
		last=c.place
		n+=1
	check(visited.size()>=3 and last==3,"coverage")
	check(c._last_fx+1==c.shot.FOLEY[i].size(),"sound sync")

func chapter(i:int,branch:=1):
	setup(i,branch)
	var cam:Transform3D=g.camera.transform
	var prev:Vector3=g.hero.position
	var stats:Dictionary=t.snapshot().duplicate(true)
	g.command("trail_use")
	if not c.active:
		check(false,"missing film")
		return
	if i==1:check(c.shot.props.has("hammer" if branch else "goods"),"branch")
	await inspect_clip(i)
	g.command("film23_replay")
	check(c.active and c.place==-1 and c.elapsed==0.,"restart")
	if i%2:g.command("film23_skip")
	else:c.tick(t,c.duration+1.)
	check(not c.active and c.shot==null and c.seen(t),"marked")
	check(g.page=="trail_case" and t.voices.chapter==i,"case")
	check(g.units.visible and t.theatre23._set.visible and g.camera.transform.is_equal_approx(cam),"restore")
	check(g.hero.position==prev and t.snapshot()==stats,"no effects")
	var config:=ConfigFile.new()
	c.write(config)
	c.fresh()
	check(not c.seen(t),"reset")
	c.read_save(config)
	check(c.seen(t),"load")
	if i==0:g.command("trail_voice_0_open_ask")
	var phase:String=t.voices.phase
	var phrase:String=t.voices._line
	g.command("film23_replay")
	check(c.active,"replay in dialogue")
	c.tick(t,3.5)
	g.command("trail_back")
	check(g.page=="trail_case" and t.voices.phase==phase and t.voices._line==phrase,"conversation unchanged")
	check(t.snapshot()==stats and not t.reward,"no second reward")
	g.panel("")
	g.command("trail_use")
	check(g.page=="trail_case" and not c.active,"already seen")
	g.panel("")
	await process_frame

func finale(i:int):
	setup(11)
	t.decisions[11]=0 if i==0 else 1
	t.living.oath=1 if i==2 else 0
	t.step=t.parts()
	check(c.outro(t),"outro")
	if not c.active:return
	await inspect_clip(12+i)
	if i==1:g.command("film23_skip")
	else:c.tick(t,5.)
	check(t.reward and not c.active and g.page=="trail_reward","final seal")
	check(not c.outro(t),"no second seal")
	g.panel("")
	await process_frame

func resume_epilogue():
	# A completed district saves its receipt before the scene begins.
	setup(11)
	t.decisions[11]=0
	t.step=t.parts()
	t.voyage.cursor[11]=t.voyage.LIMIT
	t.voyage.reports[11]=(1<<t.voyage.ROWS)-1
	t.resume_trail=true
	g.save_game()
	var cfg:=ConfigFile.new()
	check(cfg.load(g.save_path)==OK,"save before epilogue")
	var money:int=g.town.data.silver
	g.spawn_stage(0,true)
	t.read_save(cfg)
	t.begin()
	check(c.active and c.final and c.chapter==11,"resume epilogue")
	g.command("film23_skip")
	check(t.reward and g.page=="trail_reward" and money==g.town.data.silver,"resume without duplicate receipt")
	g.panel("")
	await process_frame

func runtime():
	# Observe the actual process-mode clock while SceneTree is paused.
	setup(0)
	var old_mute:bool=g.muted
	g.muted=false
	g.sound.set_enabled(true)
	g.command("trail_use")
	if c.active:
		g.set_process(true)
		await process_frame
		await process_frame
		g.set_process(false)
		check(c.elapsed>0. and paused,"world process clock")
		c.tick(t,c.marks[0]+.12-c.elapsed)
		check(c.place==0 and c.shot.sound.stream!=null,"synchronous foley")
		var view:Transform3D=g.camera.transform
		g.command("film23_replay")
		c.tick(t,c.marks[0]+.12)
		check(view.is_equal_approx(g.camera.transform),"repeatable framing")
		g.command("film23_skip")
	g.sound.set_enabled(false)
	g.muted=old_mute
	g.panel("")

func run():
	root.size=Vector2i(1280,720)
	g=load("res://world.tscn").instantiate()
	g.save_path="user://cinema23-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.sound.set_enabled(false)
	g.set_process(false)
	g.set_physics_process(false)
	g.draft.preset()
	g.command("enter")
	t=g.trail
	c=t.cinema
	await process_frame
	await runtime()
	for i in 12:await chapter(i)
	await chapter(1,0)
	for i in 3:await finale(i)
	await resume_epilogue()
	setup(0)
	g.command("trail_use")
	t.set_area(false)
	check(not c.active and g.units.visible and not c.seen(t),"abort")
	g.panel("")
	var bad:=ConfigFile.new()
	bad.set_value("chronicle","viewed23",-4)
	c.read_save(bad)
	check(c.seen_mask==0,"bad save")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.queue_free()
	await process_frame
	await process_frame
	print("CINEMA23 checks=",checks," failures=",failures)
	quit(1 if failures else 0)
