extends SceneTree
var g
var q
var errors:=[]
var checks:=0
var save_name:="user://expedition15_"+str(Time.get_ticks_usec())+".cfg"
var folder:=OS.get_environment("EXPEDITION_CAP")
func _initialize():
	OS.set_environment("ECHO_QA","1")
	run.call_deferred()
func verify(cond:bool,msg:String):
	checks+=1
	if not cond:
		errors.append(msg)
		if errors.size()<=12:push_error(msg)
func capture(label:String):
	g.update_camera(1.)
	await process_frame
	await process_frame
	if folder!="" and DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(folder+"/"+label+".png")
func hit(cmd:String):
	await process_frame
	await process_frame
	var h=g.hud
	verify(h.zones.has(cmd),"Missing "+cmd+" on "+g.page+"/"+q.phase)
	if not h.zones.has(cmd):return
	var rect:Rect2=h.zones[cmd]
	verify(Rect2(Vector2.ZERO,h.size).encloses(rect),"Bounds "+cmd)
	for other in h.zones:
		if cmd!=other:verify(not rect.intersects(h.zones[other]),cmd+" overlaps "+other)
	for down in [true,false]:
		var event:=InputEventScreenTouch.new()
		event.index=0
		event.pressed=down
		event.position=rect.get_center()
		h._input(event)
	await process_frame
func frames(n:int):
	for i in n:
		if g.page!="":return
		g.step(1./60.)
func clear_foes():
	for f in g.foes:
		if not f.dead:g.damage_foe(f,1.e6,Vector2.UP)
	frames(12)
func walk(alt:=false):
	var p:Vector2=q.target(alt)
	if not q.near(p):g.command("exp15_alt" if alt else "exp15_act")
	for i in 520:
		if q.near(p):break
		if g.page!="":break
		g.step(1./60.)
	verify(q.near(p),"Route "+q.phase+" "+str(q.pos())+" -> "+str(p))
func start(time:bool):
	g.command("adventure_open")
	g.command("atlas15_open")
	g.command("exp15")
	if time:g.command("exp15_time")
	g.command("exp15_go")
	verify(q.active and q.is_time==time,"launch "+str(time))
func check_save(wing:bool,beacon:bool,cache:bool,record:int):
	g.save_game()
	var cfg:=ConfigFile.new()
	verify(cfg.load(save_name)==OK,"save")
	var s=load("res://expedition/expedition.gd").new()
	s.setup(g)
	s.read_save(cfg)
	verify(s.rescued==wing and s.beacon==beacon and s.cache==cache and s.record==record and not s.active,"persistent outcomes")
	verify(cfg.get_value("city","home",false),"origin city")
func station():
	verify(q.active and q.is_time and q.phase in ["relay","console"],"station active")
	if not q.active:return
	clear_foes()
	for i in q.floor_id-1:
		walk()
		g.command("exp15_act")
		verify(q.charge==i+1,"relay")
	walk()
	g.command("exp15_act")
	verify(g.page=="exp15_decide" and paused,"floor "+str(q.floor_id)+" choice")
func run():
	g=load("res://world.tscn").instantiate()
	g.save_path=save_name
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.hud.touch=true
	g.draft.job=0
	g.draft.preset()
	g.command("enter")
	q=g.expedition
	var before:int=g.town.data.silver
	check_save(false,false,false,0)
	g.command("adventure_open")
	g.command("atlas15_open")
	await hit("exp15")
	await capture("gallery")
	verify(g.page=="exp15" and paused,"gallery")
	await hit("exp15_time")
	await capture("gallery2")
	await hit("exp15_dragon")
	await hit("exp15_go")
	if not q.active:
		quit(1)
		return
	frames(13)
	await capture("plaza")
	var saved_age:float=q.age
	await hit("exp15_exit")
	verify(g.page=="exp15_exit" and paused,"retreat")
	g.menu_back()
	verify(q.age==saved_age,"time frozen")
	walk()
	await hit("exp15_act")
	clear_foes()
	walk()
	g.command("exp15_act")
	verify(q.phase=="bell" and q.seals==3,"cupola")
	for i in 3:
		if i!=1:
			walk(true)
			await hit("exp15_alt")
			verify(q.broken,"tower disarmed")
		walk()
		g.hero.position=g.floor_pos(q.BELLS[i])
		await hit("exp15_act")
		verify(q.phase=="flight","bell "+str(i))
		frames(80)
		if i==0:await capture("escort")
		if i==1:
			clear_foes()
			frames(28)
			g.action(1)
		frames(172)
		if i==2:
			await capture("siblings")
			frames(95)
	verify(g.page=="exp15_result" and q.rescued and q.integrity>=2,"reunion")
	await capture("reunion")
	check_save(true,false,false,0)
	await hit("exp15_return")
	verify(g.in_city and g.page=="" and not q.active,"return")
	verify(g.town.data.silver>=before+70,"award")
	g.start_siege(0,true)
	verify(g.siege.active,"siege")
	await hit("exp15_sky")
	verify(q.summons and q.passage>2.,"summon")
	var total:=0.
	for f in g.foes:total+=f.hp
	for i in 77:q.step(1./60.)
	for f in g.foes:total-=f.hp
	verify(total>0.,"dragon hit")
	var prev:float=q.passage
	g.command("exp15_sky")
	verify(q.passage==prev,"one summon")
	g.locals.saved=false
	g.town.go_home()
	start(true)
	frames(16)
	await capture("station")
	var old:int=q.lane
	q.age=q.DAY-.01
	frames(4)
	verify(old!=q.lane and q.ticks==1,"lane switch")
	station()
	await capture("decision")
	await hit("exp15_beacon")
	g.hero.position=g.floor_pos(q.REMOTE)
	frames(37)
	await capture("beacon")
	clear_foes()
	g.hero.position=g.floor_pos(q.REMOTE+Vector2.DOWN*4.)
	var wait:float=q.countdown
	frames(36)
	verify(q.countdown==wait,"beacon off circle")
	g.hero.position=g.floor_pos(q.REMOTE)
	frames(370)
	verify(q.escorts.size()==2,"clan response")
	frames(420)
	verify(q.beacon and g.page=="exp15_result","rescue outcome")
	check_save(true,true,false,1)
	g.command("exp15_return")
	start(true)
	for i in 3:
		station()
		await hit("exp15_lower" if i<2 else "exp15_cache")
		if i==1:
			frames(4)
			await capture("deep")
	verify(q.cache and g.page=="exp15_result","cache outcome")
	check_save(true,true,true,3)
	g.command("exp15_return")
	var earned:int=g.town.data.silver
	start(true)
	station()
	g.command("exp15_beacon")
	clear_foes()
	g.hero.position=g.floor_pos(q.REMOTE)
	frames(780)
	verify(g.page=="exp15_result" and g.town.data.silver==earned,"no duplicate")
	g.command("exp15_return")
	start(false)
	g.command("pause")
	g.command("home")
	verify(g.in_city and not q.active and g.page=="","pause home")
	start(true)
	g.take_hit(1.e6,null)
	frames(90)
	verify(g.page=="dead","dead")
	g.command("retry")
	verify(q.active and q.is_time and q.floor_id==1 and g.hp==g.max_hp and g.page=="","death recovery")
	g.command("pause")
	g.command("home")
	verify(g.in_city and not q.active and g.page=="","recovery return")
	print("EXPEDITIONS 0.15 · ",checks," checks, ",errors.size()," failures")
	g.queue_free()
	await process_frame
	quit(int(not errors.is_empty()))
