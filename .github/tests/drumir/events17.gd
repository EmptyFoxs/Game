extends SceneTree

var g
var e
var w
var r
var c
var failed:=0
var checks:=0
var capture:=OS.get_environment("CAPTURE")

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if ok:return
	failed+=1
	push_error(label)

func frames():
	await process_frame
	await process_frame

func snap(label:String):
	if capture.is_empty() or DisplayServer.get_name()=="headless":return
	if g.page=="":g.update_camera(1.)
	await frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(capture+"/events_"+label+".png")

func tap(action:String):
	await frames()
	var zones:Dictionary=g.hud.zones
	var key:="events17:"+action
	check(zones.has(key),"Touch "+key)
	if not zones.has(key):return
	var b:Rect2=zones[key]
	check(Rect2(Vector2.ZERO,g.hud.size).encloses(b),"Bounds "+key)
	for other in zones:
		if other!=key:check(not zones[other].intersects(b),"Overlap "+key+" "+other)
	for down in [true,false]:
		var ev:=InputEventScreenTouch.new()
		ev.index=1
		ev.pressed=down
		ev.position=b.get_center()
		g.hud._input(ev)
	await frames()

func restores():
	var cfg:=ConfigFile.new()
	g.save_game()
	check(cfg.load(g.save_path)==OK,"Hero file")
	var transfer=preload("res://profiles/transfer.gd").new()
	var data=transfer.decode(transfer.encode(cfg))
	check(data!=null and data.has_section("events17"),"Transfer dispatch")
	if data==null:return
	var keys:Array=Array(cfg.get_section_keys("events17"))
	e.read_save(data)
	for key in keys:
		var value=cfg.get_value("events17",key)
		check(e.get(key)==value,"Round trip "+key)

func collect():
	g.command("events17")
	await snap("dispatch")
	await tap("pin")
	check(g.page=="tracker" and g.tracker.point()==e._gate(),"Journal city")
	g.command("events17")
	var at:Vector2=w.pos()
	await tap("map")
	check(g.in_city and w.pos()==at and g.town.target=="gate","Dispatch from town walks to gate without a warp")
	for tick in 600:
		if g.page=="talk":break
		g.step(1./30.)
	check(g.page=="talk" and g.town.speaker=="gate","On foot to the guard post")
	g.command("buy_leave")
	check(w.active,"Exit confirmed")
	g.command("events17")
	at=w.pos()
	await tap("map")
	check(w.pos()==at,"Dispatch map does not move the player")
	check(g.page=="atlas" and w.atlas._point==e._gate(),"Chart centers on gate")
	g.panel("")
	g.command("events17")
	await tap("road")
	check(w.active and e.cargo==e.Cargo.AMBUSH and e._bound(),"Active cargo")
	if not e._bound():return
	var site:Vector2=r.convoy.site
	check(site==g.tracker.point() and site==w.waypoint and w.guarded_route,"Reach caravan through journal")
	# The route stops as soon as the party engages. Use the staff,
	# physically walk up to the cart and pick up the cargo.
	for n in 420:
		g.step(1./30.)
		if r.convoy.stage==1:break
	check(r.convoy.stage==1 and w.packs._ambushes.has(r.ROAD),"Combat starts")
	restores()
	for n in 700:
		var target=g.nearest(5.7)
		g.attack_held=target!=null
		if target!=null:g.hud.auto_dir=w.pos().direction_to(g.xz(target.node.position))
		g.step(1./30.)
		if r._collected():break
	g.attack_held=false
	g.hud.auto_dir=Vector2.ZERO
	check(r._collected(),"Victory")
	if not r._collected():return
	for n in 350:
		if n%20==0 and w.travel_target==null and not w.danger():
			g.command("events17")
			g.command("events17:road")
			if r.convoy.is_empty():break
		g.step(1./30.)
	check(e.cargo==e.Cargo.ESCORT and r.convoy.is_empty(),"Guard road home")
	var coin:int=g.town.data.silver
	r.collect()
	check(coin==g.town.data.silver,"No repeat payment")
	restores()
	var pickup:Vector2=w.pos()
	g.hero.position=g.floor_pos(e._gate())
	e.step(.1)
	check(e.cargo==e.Cargo.ESCORT and g.tracker.point().is_equal_approx(pickup),"Teleport leaves wagon")
	g.hero.position=g.floor_pos(pickup)
	g.command("events17")
	await tap("road")
	var rolling:=false
	for k in 350:
		g.step(1./30.)
		if e.cargo==e.Cargo.HOME:break
		if not rolling and is_instance_valid(e.cart.wagon) and e.cart.wagon.visible:
			rolling=true
			await snap("return")
	check(rolling,"Rolling caravan")
	check(e.cargo==e.Cargo.HOME and not is_instance_valid(e.cart.wagon),"Delivered on foot")
	restores()
	g.command("events17")
	await tap("guard")
	check(e.order==1,"Choose allies")
	await tap("gate")
	check(e.order==0,"Choose armor")
	await snap("supplies")
	await tap("battle")

# Use ordinary commands to pilot an actual defense through all three phases.
func protect():
	var s=g.siege
	check(s.active and s.defending and e.result==e.Result.BATTLE,"Defense starts")
	if not s.active:return
	check(s.gate_max>=111.+16.*s.power+e.gate_bonus(),"Wagon reinforcement")
	var before:int=g.life.reputation[e.city]
	var rounds:int=c.turn
	var phases:={}
	for frame in 3600:
		phases[s.phase]=true
		if frame%30==0 and g.hp<g.max_hp*.5:g.action(4)
		var target=g.nearest(6.)
		if target!=null and not g.clear_path(g.xz(target.node.position),s.hero_pos()):target=null
		g.attack_held=target!=null
		if target!=null:g.hud.auto_dir=s.hero_pos().direction_to(g.xz(target.node.position))
		if frame%12==0:
			if s.phase==0:
				if s.ram_wait<=0 and s.stage_time>2.:g.command("siege_ram")
				elif s.fire_wait<=0:g.command("siege_engine")
			elif not g.attack_held and (s.phase==1 or not g.locals.near("flag")):g.command("siege_focus")
		g.step(1./30.)
		if g.resolving or g.hp<=0:break
	g.attack_held=false
	g.hud.auto_dir=Vector2.ZERO
	check(s.won and phases.has_all([0,1,2]) and s.progress>=1.,"Defend standard")
	if not g.resolving:g.finish_siege(false)
	await frames()
	check(e.wins==1 and g.life.reputation[e.city]==before+2 and c.turn==rounds,"One bonus, frozen clock")
	restores()
	e.settle(e.city,true,true)
	check(e.wins==1 and g.life.reputation[e.city]==before+2,"No repeat defense reward")
	g.command("events17")
	g.command("events17:battle")
	check(not s.active and e.objective().done,"Sealed dispatch")
	await snap("victory")

func turnover():
	var start:int=c.turn
	c.tick(c.PERIOD)
	check(c.turn==start,"No council turn on pause")
	g.panel("")
	w.known[4]=true
	c.tick(c.PERIOD)
	c.tick(c.PERIOD)
	check(e.wins==1 and e.city==4 and e.story==1 and not e.objective().done,"New front")
	var damage:int=c.damage[4]
	c.tick(c.PERIOD)
	c.tick(c.PERIOD)
	check(e.city==0 and c.damage[4]==damage+5 and not e.last.is_empty(),"Unattended damage")
	g.command("events17")
	await tap("battle")
	check(g.siege.active and e.result==e.Result.BATTLE,"Fight without wagon")
	var cfg:=ConfigFile.new()
	e.write(cfg)
	g.siege.finish(false)
	await frames()
	check(e.result==e.Result.DEFEAT and e.wins==1,"Lost city")
	e.read_save(cfg)
	check(e.result==e.Result.DEFEAT and e.wins==1,"Interrupted siege cannot pay")
	e.read_save(ConfigFile.new())
	check(e.result==e.Result.OPEN and e.wins==0,"Legacy save")
	cfg.set_value("events17","cargo",e.Cargo.ESCORT)
	cfg.set_value("events17","result",e.Result.OPEN)
	cfg.set_value("events17","tender",Vector2.INF)
	cfg.set_value("events17","story",99)
	e.read_save(cfg)
	check(e.cargo==e.Cargo.LOST and e.story==0,"Malformed cargo")
	e.fresh()

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://events17_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.draft.job=1
	g.command("enter")
	e=g.events17
	w=g.wild
	c=g.politics
	r=g.realm
	await collect()
	await protect()
	await turnover()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.queue_free()
	await frames()
	print("Events 0.17 · ",checks," checks · ",failed," failures")
	quit(1 if failed else 0)
