extends SceneTree
# Reproduce walking from the hub in every region, using the actual planner,
# collision map, encounter gates and on-site confirmation.
var g
var w
var t
var checks:=0
var failures:=[]
var walked:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok,label:String):
	checks+=1
	if not ok:
		var msg:="%d %s (%s)"%[t.index,label,g.page]
		failures.append(msg)
		printerr(msg)

func approach(brief:bool)->bool:
	var id:String=t.road.key(t.index,brief)
	var point:Vector2=t.road.point()
	w.refresh()
	check(w.objs.has(id) and w.objs[id].node.visible,"visible "+id)
	check(w.valid(point,.45) and w.data.land(point),"dry, unblocked "+id)
	check(g.tracker.point(g.tracker.Pin.TRAIL)==point,"same position on map")
	var p:Vector2=w.pos()
	g.command("trail_map")
	check(g.page=="trail_map" and p==w.pos() and not t.active,"read in place")
	g.command("trail_begin")
	check(g.page=="" and w.travel_target==point and p==w.pos(),"walk first "+id)
	g.command("trail_begin")
	check(not t.active and w.active and t.road.agreed!=brief,"stale button "+id)
	for j in 1200:
		if g.page!="" or w.travel_target==null:break
		g.step(1./30.)
	if g.page!="trail_map" or not t.road.near():
		check(false,"arrival "+id+" from "+str(p)+" reached "+str(w.pos())+" goal "+str(point)+" "+g.notice)
		return false
	walked+=1
	check(w.pos().distance_to(point)<=w.DIST and w.pos()!=p,"walked "+id)
	return true

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://road18-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.sound.set_enabled(false)
	g.set_process(false)
	g.set_physics_process(false)
	g.draft.preset()
	g.command("enter")
	t=g.trail
	w=g.wild
	g.command("trail_map")
	for i in range(1,4):
		g.command("trail_route"+str(i))
		check(t.route==0,"later stories stay locked")
	g.command("trail_back")
	w.enter(w.center(3)+w.START)
	var far:Vector2=w.pos()
	g.command("trail_map")
	g.command("trail_begin")
	check(w.active and w.saved and far==w.pos() and not t.road.agreed and w.travel_target==w.center(0),"distant guard")
	g.move_dir=Vector2.RIGHT
	g.step(1./30.)
	g.move_dir=Vector2.ZERO
	check(w.travel_target==null and w.pos().distance_to(far)<1.,"manual override")
	g.locals.enter(3,"city")
	var door:Vector2=w.pos()
	g.command("trail_map")
	g.command("trail_begin")
	check(g.locals.active and g.locals.saved and w.pos()==door and not t.active,"district remains loaded")
	for i in 48:
		# Stage ONLY a regional start. Acceptance, both walks, arena
		# entry and withdrawal then use the same commands as a player.
		if i==36 or i==40 or i==44:
			t.index=t.limit()
			t.restore(1+(i-36)/4)
		t.index=i
		t.step=0
		t.road.agreed=i==0 # the guard walk is covered by journal16 and trail_save
		t.road.ingress=Vector2.INF
		w.enter(w.center(i/4)+w.START)
		if i>0:
			if not approach(true):continue
			var spot:Vector2=w.pos()
			g.command("trail_begin")
			check(w.active and t.road.agreed and w.pos()==spot and not t.active,"personal acceptance")
			check(not w.objs[t.road.key(i,true)].node.visible,"retire contact")
		if not approach(false):continue
		var entrance:Vector2=w.pos()
		g.command("trail_begin")
		check(t.active and not w.active and not w.saved and t.resume_trail,"confirmed")
		g.command("pause")
		g.command("home")
		check(w.active and w.pos().distance_to(entrance)<.01 and w.saved and not t.resume_trail and t.road.agreed,"leave through same door")
		await process_frame
	# Legacy 0.17 saves did not record an entrance or a witness.
	var cfg=ConfigFile.new()
	cfg.set_value("path","quest",11)
	cfg.set_value("path","part",3)
	cfg.set_value("path","continue",true)
	cfg.set_value("expedition_3","quest",45)
	cfg.set_value("expedition_3","part",2)
	t.read_save(cfg)
	check(t.index==11 and t.road.agreed and t.resume_trail and t.road.unlocked(3),"migration")
	t.begin()
	g.command("pause")
	g.command("home")
	check(w.active and t.road.near() and t.step==3,"legacy fallback door")
	g.command("trail_map")
	g.command("trail_route3")
	check(t.index==45 and t.step==2 and t.road.agreed,"old expedition")
	g.command("trail_route0")
	check(t.index==11 and t.step==3 and t.road.agreed,"switch back")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.queue_free()
	await process_frame
	print("ROAD18 ",checks," checks, ",walked," local paths, ",failures.size()," failures")
	quit(0 if failures.is_empty() else 1)
