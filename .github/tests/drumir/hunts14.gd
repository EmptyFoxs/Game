extends SceneTree
# The next frame after guard() must be safe even when the hit was lethal.
var g
var q
var cap:=OS.get_environment("HUNT_CAP")
var uid:="user://hunts14_"+str(Time.get_ticks_usec())+".cfg"
var checks:=0
var errors:=[]

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")
func check(ok:bool,s:String):
	checks+=1
	if not ok:
		errors.append(s)
		if errors.size()<=8:push_error(s)
func frames():
	await process_frame
	await process_frame
func snap(name:String):
	if cap=="" or DisplayServer.get_name()=="headless":return
	g.update_camera(1.)
	await frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(cap+"/"+name+".png")
func press(k:String):
	await frames()
	var h=g.hud
	check(h.zones.has(k),"missing "+k+" "+g.page+" "+q.phase)
	if not h.zones.has(k):return
	var rect:Rect2=h.zones[k]
	check(Rect2(Vector2.ZERO,h.size).encloses(rect),"outside "+k)
	for other in h.zones:
		if k!=other:check(not rect.intersects(h.zones[other]),k+" overlaps "+other)
	for down in [true,false]:
		var event=InputEventScreenTouch.new()
		event.index=0
		event.pressed=down
		event.position=rect.get_center()
		h._input(event)
	await frames()
func wait_for(next:String,n:int):
	for i in n:
		if q.phase==next:break
		g.step(1./60.)
	check(q.phase==next,"wanted "+next+" got "+q.phase)
func die(f:Dictionary):g.damage_foe(f,1.e7,Vector2.UP,true)
func start(worm:bool):
	g.panel("legends14")
	g.command("hunt_worm" if worm else "hunt_basilisk")
	check(q.active and q.worm==worm,"start")
func check_save(n:int):
	g.save_game()
	var cfg=ConfigFile.new()
	check(cfg.load(uid)==OK,"could not load")
	var service=load("res://legends/hunts.gd").new(g)
	service.read_save(cfg)
	check(service.trophies==n and not service.active,"stored trophies "+str(n))
	return cfg

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path=uid
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.hud.touch=true
	g.draft.job=1
	g.draft.preset()
	g.command("enter")
	g.town.data.xp=1760
	g.paths.selected=0
	g.paths.points[0]=[4,4,4]
	g.refresh_gear()
	q=g.hunts14
	var base:int=g.town.data.silver
	g.command("adventure_open")
	g.command("legends_open")
	g.command("legend_row_2")
	g.command("legend_go")
	check(q.active and not q.worm,"guide launch")
	if not q.active:
		quit(1)
		return
	check(q.phase=="duel" and not q.beast.dead,"duel")
	for i in 39:g.step(1./60.)
	await snap("basilisk")
	die(q.beast)
	check(q.phase=="shell" and q.beast.dead and q.beast.hp==ceili(.03*q.beast.maximum),"lethal clamped")
	g.step(.017)
	check(g.foes.size()==3 and g.nearest(10.)!=q.beast,"redirected")
	var timer:float=q.shell_time
	g.command("pause")
	check(g.page=="pause" and paused,"paused shell")
	g.command("resume")
	check(q.shell_time==timer,"shield timer stopped")
	var mid=check_save(0)
	check(mid.get_value("city","home",false),"origin city intact")
	await snap("stone")
	for f in g.foes:
		if f.node!=q.beast.node:die(f)
	wait_for("duel",64)
	check(q.answered==2 and q.phase=="duel" and not q.beast.dead,"break ward")
	die(q.beast)
	g.step(.017)
	check(q.phase=="result" and q.won(0) and g.town.data.silver==base+62,"king reward")
	check_save(1)
	await press("hunt_context")
	check(g.in_city and not q.active,"back to city")
	start(false)
	die(q.beast)
	wait_for("duel",400)
	check(q.shell_time==0. and g.alive_count()==1 and q.answered==0,"timeout")
	g.begin_swing(Vector2.UP)
	die(q.beast)
	g.step(.017)
	for i in 8:g.step(.017)
	g.action(5,Vector2.LEFT)
	check(g.state=="idle" and not g.cast and g.powder_mark.is_empty() and not g.paths.can_fight(),"finish mid-swing with controls off")
	check(q.phase=="result" and g.town.data.silver==base+62,"no repeat king")
	g.command("hunt_exit")
	start(true)
	await press("hunt_context")
	for i in 102:g.step(1./60.)
	await snap("wave")
	wait_for("revealed",133)
	check(q.lured,"pier")
	for i in 28:g.step(1./60.)
	await snap("worm")
	await press("hunt_context")
	check(q.phase=="trace" and q.beast.dead,"mark")
	await press("hunt_context")
	for i in 144:g.step(1./60.)
	await snap("trail")
	wait_for("burrow",270)
	await press("hunt_context")
	wait_for("result",240)
	check(q.won(2) and not q.won(1) and q.outcome==2 and g.town.data.silver==base+98,"lair")
	g.command("hunt_exit")
	g.hp=1.
	g.potions=1
	start(true)
	check(g.hp<=1.01 and g.potions==1,"no free supplies")
	wait_for("result",340)
	check(q.outcome<0 and q.trophies==5 and g.hp>0,"defeat")
	g.command("hunt_exit")
	check(g.in_city and g.potions==1 and g.hp<=1.01,"restore after defeat")
	g.wild.enter(g.wild.center(7)+g.wild.START)
	g.potions=1
	var from:Vector2=g.wild.pos()
	var pre_kill:int=g.town.data.silver
	g.region_book.open(g,7)
	await press("hunt_worm")
	check(q.active,"local access worm")
	if q.active:
		wait_for("revealed",240)
		check(not q.lured,"wrong spot")
		wait_for("under",342)
		wait_for("revealed",240)
		die(q.beast)
		g.step(.017)
		check(q.won(1) and q.outcome==1 and g.town.data.silver==pre_kill+48,"kill branch")
		check_save(7)
		g.command("hunt_context")
		check(g.wild.active and g.wild.pos().distance_to(from)<.1 and g.potions==1,"field resume")
	g.locals.enter(13,"city")
	var where:Vector2=g.xz(g.hero.position)
	g.region_book.open(g,13)
	await press("hunt_basilisk")
	check(q.active,"local access king")
	if q.active:
		die(q.beast)
		g.step(.02)
		check(check_save(7).get_value("district","active",false),"origin district intact")
		g.command("pause")
		g.command("title")
		check(g.page=="title" and not q.active,"suspend hunt")
		g.load_profile()
		g.command("continue")
		check(q.trophies==7 and not q.active,"trophies after reload")
		check(g.locals.active and g.locals.region==13 and g.xz(g.hero.position).distance_to(where)<.1,"local resume")
	g.locals.enter(4,"dungeon")
	g.panel("legends14")
	g.command("hunt_worm")
	check(not q.active and g.locals.hostile(),"no escape from dungeon")
	g.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(uid))
	print("HUNTS14 ",checks," checks, ",errors.size()," failures ",errors.slice(0,6))
	quit(0 if errors.is_empty() else 1)
