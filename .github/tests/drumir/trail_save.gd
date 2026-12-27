extends SceneTree
var game
# The last case creates a second hero and an active slot pointer. Reusing
# just the primary filename can reactivate that hero on the next run.
var profile:="user://trail_resume_%d_%d.cfg"%[OS.get_process_id(),Time.get_ticks_usec()]
var fails:=0
var checks:=0
var dump:=OS.get_environment("CAPTURE")
var hz:=1./60.
func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("start")
func check(b:bool,msg:String):
	checks+=1
	if not b:
		fails+=1
		push_error("%s  page=%s  pos=%s"%[msg,game.page,game.hero.position])
func frames(n:=2):
	for i in n:await process_frame
func snap(name:String):
	if dump.is_empty():return
	game.update_camera(1.) if game.page=="" else game.update_portrait() if game.page=="create" else null
	await frames(2)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(dump+"/"+name+".png")
func touch(id:int,at:Vector2,down:bool):
	var e=InputEventScreenTouch.new()
	e.position=at
	e.index=id
	e.pressed=down
	game.hud._input(e)
func press(key:String):
	var h=game.hud
	await frames()
	check(h.zones.has(key),"button "+key+" zones "+str(h.zones.keys()))
	if h.zones.has(key):
		var area:Rect2=h.zones[key]
		var at:=area.get_center()
		check(Rect2(Vector2.ZERO,h.size).has_point(at),"within "+key)
		if dump!="":print("press ",key," ",at)
		touch(1,at,true)
		touch(1,at,false)
	await frames()
func advance(n:int):
	for i in n:
		if game.page!="":break
		game.step(hz)
	if game.page!="create":game.update_camera(1.)
func visit(key:String):
	if game.page=="talk":await press("resume")
	await press("journal")
	await press("go_"+key)
	advance(950)
	check(game.page=="talk" and game.town.speaker==key,"meet "+key)
func spawn():
	game=load("res://world.tscn").instantiate()
	game.save_path=profile
	root.add_child(game)
	game.sound.set_enabled(false)
	game.set_process(false)
	game.set_physics_process(false)
	await frames()

func reload_save():
	game.queue_free()
	await frames()
	await spawn()
	check(game.page=="title","saved hero found")

func reach_next():
	var t=game.trail
	t.voyage.classic=true # Isolate the original checkpoint path.
	var before:int=t.step
	for f in game.foes:
		if not f.dead:game.damage_foe(f,5000.,Vector2.UP)
	advance(2)
	await press("trail_go")
	for i in 2000:
		if t.step!=before or game.page!="":break
		game.step(hz)
		if t.can_touch():
			await press("trail_use")
			if game.page=="trail_film23":await press("film23_skip")
			if game.page=="trail_case":
				await snap("decision")
				await press("trail_decide0")
			elif not t.done:await press("trail_go")
		if i%240==0:await process_frame
	await frames(2)
	check(t.step==before+1,"walk to objective "+str(before+1))
	check(t.step==t.parts() or (t.cleared and t.kind in t.QUIET) or game.alive_count()>0,"fresh stage")

func start():
	var wh:=OS.get_environment("SIZE").split("x")
	if wh.size()==2:root.size=Vector2i(int(wh[0]),int(wh[1]))
	await spawn()
	print("trail viewport ",root.size," logical ",game.hud.size)
	await press("class0")
	await press("next")
	await press("next")
	await press("enter")
	var hero:String=game.build.hero_name
	await visit("smith")
	await press("buy_weapon")
	await press("resume")
	var coins:int=game.town.data.silver
	check(game.town.data.weapon==1,"smith before departure")
	game.saved_gift=2
	game.checkpoint=2
	game.quest_taken=true
	game.save_game()
	await press("trail_map")
	check(game.page=="trail_map","initial journal from city")
	await press("trail_back")
	check(game.page=="" and game.in_city,"return to city from journal")
	await press("trail_map")
	await press("trail_gift")
	await press("trail_begin")
	check(game.in_city and not game.trail.active and not game.trail.road.agreed,"journal cannot start a remote fight")
	advance(1100)
	check(game.page=="talk" and game.town.speaker=="guard","walked to witness")
	await press("trail_offer")
	await press("trail_begin")
	check(game.trail.road.agreed and game.in_city,"accepted on site")
	await press("trail_map")
	await press("trail_begin")
	advance(250)
	await press("buy_leave")
	var start:Vector2=game.wild.pos()
	await press("track16_open")
	await press("track16_go")
	check(game.wild.active and game.wild.pos().distance_to(start)<.1 and not game.trail.active,"route does not displace hero")
	advance(700)
	check(game.page=="trail_map" and game.trail.road.near(),"physical arrival and entrance prompt")
	var entrance:Vector2=game.wild.pos()
	await press("trail_begin")
	check(game.trail.active and not game.in_city and game.gift==1 and game.alive_count()==3,"campaign entry")
	advance(33)
	await press("pause")
	var seconds:float=game.trail.seconds
	await frames(6)
	check(game.trail.seconds==seconds,"paused clock")
	await press("title")
	await press("trail_map")
	await press("trail_back")
	check(game.page=="title","back to title")
	await press("continue")
	check(game.trail.active and game.gift==1,"resume with gift")
	await reach_next()
	var saved:Vector2=game.trail.base
	var progress:float=game.trail.seconds
	await reload_save()
	await press("continue")
	check(game.trail.active and game.trail.step==1 and game.trail.index==0,"resume second encounter")
	check(game.trail.kills==3 and absf(game.trail.seconds-progress)<.01,"kills and clock")
	check(game.xz(game.hero.position).distance_to(saved)<.01,"saved endpoint")
	check(game.build.hero_name==hero and game.town.data.weapon==1,"identity and gear")
	game.take_hit(2000.,null,true)
	advance(99)
	check(game.page=="dead","defeat")
	await press("retry")
	check(game.trail.step==1 and game.trail.kills==3 and game.hp==game.max_hp,"checkpoint retry")
	await press("pause")
	await press("home")
	check(game.wild.active and game.wild.pos().distance_to(entrance)<.02 and not game.trail.active,"retreat")
	check(game.saved_gift==2 and game.checkpoint==2 and game.quest_taken,"old campaign unaffected")
	await reload_save()
	await press("continue")
	check(game.wild.active and game.town.data.silver==coins,"reopened at entrance")
	await press("world_use")
	await press("trail_begin")
	for part in range(1,game.trail.parts()):await reach_next()
	check(game.page=="trail_lock","seal")
	game.trail.back()
	check(game.trail.lock.confirm,"Android back confirmation")
	game.trail.back()
	check(not game.trail.lock.confirm,"keep puzzle")
	for cmd in game.trail.lock.solution_commands():await press(cmd)
	check(game.page=="trail_reward" and not game.trail.skipped,"reward panel")
	var gain:int=game.trail.silver_reward()
	check(game.town.data.silver==coins,"claim is deferred")
	await reload_save()
	await press("continue")
	check(game.page=="trail_reward" and game.trail.choice(0)==0,"claim and rescue persisted")
	await press("trail_claim")
	check(game.page=="" and game.wild.active and game.wild.pos().distance_to(entrance)<.02 and not game.trail.road.agreed and game.trail.index==1 and game.trail.step==0,"new chapter")
	game.command("trail_claim")
	check(game.town.data.silver==coins+gain and game.trail.solved==1,"no double reward")
	await reload_save()
	await press("continue")
	check(game.trail.index==1 and game.trail.step==0 and game.wild.active and game.town.data.silver==coins+gain,"resume new chapter")
	await press("pause")
	await press("title")
	await press("confirm")
	await press("new")
	await press("next")
	await press("next")
	await press("enter")
	check(game.in_city and game.trail.index==0 and game.trail.kills==0 and game.trail.choice(0)==-1 and game.trail.seconds==0 and not game.trail.resume_trail,"fresh hero")
	check(game.profiles.selected==1,"second hero keeps the original slot")
	var files:=[profile,profile+".profiles",game.profiles.path(1)]
	game.queue_free()
	await frames()
	for file in files:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	print("CAMPAIGN ",checks," checks, ",fails," failures")
	quit(1 if fails else 0)
