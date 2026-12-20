extends SceneTree

var g
var d
var count:=0
var errors:=[]
var cap:=OS.get_environment("CAPTURE")
func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,msg:String):
	count+=1
	if not ok:
		errors.append(msg)
		push_error(msg)

func frames():
	await process_frame
	await process_frame

func snap(name:String):
	if cap.is_empty() or DisplayServer.get_name()=="headless":return
	if g.page=="":g.update_camera(1.)
	await frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(cap+"/"+name+".png")

func tap(key:String):
	await frames()
	var h=g.hud
	check(h.zones.has(key),"No zone "+key+" on "+g.page)
	if not h.zones.has(key):return
	var box:Rect2=h.zones[key]
	check(Rect2(Vector2.ZERO,h.size).encloses(box),"Off-screen "+key)
	for k in h.zones:
		if key!=k:check(not box.intersects(h.zones[k]),"Overlap "+key+" "+k+" on "+g.page)
	for pressed in [true,false]:
		var e=InputEventScreenTouch.new()
		e.index=1
		e.pressed=pressed
		e.position=box.get_center()
		h._input(e)
	await frames()

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://domain_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	d=g.domain
	var l=g.locals
	await snap("square")
	await tap("adventure_open")
	check(g.page=="adventure" and paused,"adventure overlay")
	await snap("adventure")
	await tap("adv_ride")
	check(g.stable.pace_mode==2,"toggle speed")
	await tap("adv_ride")
	check(g.stable.pace_mode==0,"walk")
	await tap("adv_keep")
	await tap("adv_build")
	check(d.home<0,"not enough")
	g.town.data.silver=1200
	g.gear.materials=[120,120,0,0,0,0]
	await tap("adv_build")
	check(d.home<0,"confirmation")
	await tap("adv_build")
	check(d.home==0 and g.town.data.silver==1155 and g.gear.stock(0)==117 and g.gear.stock(1)==116,"charter")
	for k in 3:
		await tap("adv_w%d"%k)
		for i in 3:
			await tap("adv_build")
			check(d.ranks[k]==i+1,"upgrade")
		var budget:int=g.town.data.silver
		g.command("adv_build")
		check(budget==g.town.data.silver,"maximum")
	await tap("adv_w1")
	d.tick(120.)
	check(d.cash==20 and d.ore==3,"production")
	await snap("keep")
	var money:int=g.town.data.silver
	await tap("adv_take")
	g.command("adv_take")
	check(g.town.data.silver==money+20 and d.cash==0 and d.ore==0,"single withdrawal")
	await tap("adv_visit")
	check(l.active and l.kind=="estate" and g.page=="","enter courtyard")
	await snap("court")
	await tap("adventure_open")
	await tap("adv_law")
	await snap("law")
	await tap("law_lift")
	await tap("law_lift")
	check(d.surcharge(0)==10 and d.surcharge(1)==0,"local warrant")
	d.tick(33.)
	await tap("law_chest")
	await tap("law_chest")
	d.animate(.43)
	await snap("pick")
	d.needle=d.centre+PI
	await tap("law_pick")
	check(d.surcharge(0)==20 and d.pick<0 and d.loot<0,"failed lock")
	g.emit_event("contract",0)
	check(d.surcharge(0)==10,"service pardon")
	await tap("law_pay")
	check(d.fine()==0,"pay fine")
	d.tick(56.)
	await tap("law_chest")
	await tap("law_chest")
	for i in 3:
		d.needle=d.centre
		await tap("law_pick")
	check(d.loot==0 and d.surcharge(0)==0,"clean break")
	await tap("law_fence")
	check(d.loot==0,"foreign market only")
	l.layouts[17]=12
	g.save_game()
	var cfg=g.profiles.transfer.decode(g.profiles.export_hero(0))
	check(cfg!=null and cfg.get_value("domain","loot")==0 and cfg.get_value("district","layouts").get(17)==12,"transfer")
	g.panel("title")
	g.load_profile()
	g.command("continue")
	check(l.kind=="estate" and d.ranks==[3,3,3] and g.stable.pace_mode==0 and d.loot==0,"saved courtyard")
	l.enter(1,"city")
	await tap("adventure_open")
	await tap("adv_law")
	money=g.town.data.silver
	await tap("law_fence")
	g.command("law_fence")
	check(g.town.data.silver==money+23 and d.loot<0,"one sale")
	await tap("adv_back")
	await tap("adv_keep")
	await tap("adv_visit")
	check(l.region==0 and l.kind=="estate","return")
	g.start_siege(0,true)
	check(g.siege.gate_max>=217. and g.siege.squad.size()>=2,"estate defenses")
	g.finish_siege(true)
	await frames()
	check(l.kind=="city" and d.home==0 and d.cash>=12,"siege receipt")
	for i in 36:
		d.home=i
		l.enter(i,"estate")
		check(l.sites.size()==5,"locations %d"%i)
		for k in l.sites:
			var p:Vector2=l.sites[k].pos
			check(l.valid(p,.345) and not l.nav.plan(l.data.start,p).is_empty(),"courtyard %d %s"%[i,k])
		if i==12:await snap("other")
		await process_frame
	g.wild.enter(g.wild.START)
	await snap("world")
	await tap("adventure_open")
	await tap("adv_back")
	g.wild.enter(Vector2(-420,16))
	g.stable.ship=2
	g.stable.levels[5]=2
	g.stable.pace_mode=1
	g.stable.momentum=1.
	var speed:float=g.stable.cruising(Vector2.RIGHT)
	check(absf(speed-10.44)<.01,"open water speed")
	g.stable.heading=Vector2.RIGHT
	check(g.stable.cruising(Vector2.LEFT)<speed*.8,"cornering")
	for hz in [30,60,120]:
		g.motion.reset()
		g.stable.heading=Vector2.ZERO
		var dist:=0.
		var drift:=0.
		for i in hz:dist+=g.motion.walk(Vector2.RIGHT,speed,1./hz,true).length()
		for i in hz:drift+=g.motion.walk(Vector2.ZERO,speed,1./hz,true).length()
		check(absf(dist-speed*(1.-.225/2))<.01 and drift<.5,"stop distance %d"%hz)
	g.queue_free()
	await frames()
	print("DOMAIN ",count," checks, ",errors.size()," failures")
	quit(0 if errors.is_empty() else 1)
