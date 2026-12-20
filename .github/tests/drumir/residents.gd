extends SceneTree

var profile:="user://drumir_neighbors_%d.cfg"%Time.get_ticks_usec()
var capture:=OS.get_environment("CAPTURE")
var checks:=0
var failed:=0
var g
var l
var r

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failed+=1
		push_error("%s   [%s / %s / %d]"%[what,g.page,l.kind,l.region])

func frames():
	await process_frame
	await process_frame

func snap(name:String):
	if capture.is_empty() or DisplayServer.get_name()=="headless":return
	g.update_camera(1.)
	await frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(capture+"/people_"+name+".png")

func cmd(action:String):
	g.command("people_"+action)

func tap(key:String):
	await frames()
	var zones:Dictionary=g.hud.zones
	check(zones.has(key),"Touch zone "+key)
	if not zones.has(key):return
	var box:Rect2=zones[key]
	check(Rect2(Vector2.ZERO,g.hud.size).encloses(box),"Button fits "+key)
	for down in [true,false]:
		var event:=InputEventScreenTouch.new()
		event.index=1
		event.position=box.get_center()
		event.pressed=down
		g.hud._input(event)

func spawn():
	g=load("res://world.tscn").instantiate()
	g.save_path=profile
	root.add_child(g)
	g.sound.set_enabled(false)
	g.set_process(false)
	g.set_physics_process(false)
	r=g.residents
	l=g.locals
	await frames()

func walk():
	for n in 830:
		g.step(1./60.)
		if l.trail.is_empty() or g.page!="":break

func approach(key:String):
	g.command("walk:"+key)
	walk()

func tour():
	var classes:={}
	for city in g.wild.count():
		l.enter(city,"city")
		var title:={}
		var book:={}
		var ok:=true
		check(r.street.walkers.size()==4,"Four new residents")
		for worker in r.street.walkers:
			var id:int=worker.uid
			var job:int=r.People.job(id)
			var model=worker.actor
			classes[job]=true
			title[r.People.who(id)]=true
			book[job]=true
			check(model._rig.has_node("Trade_head") and model.job==job,"Costume")
			check(worker.stops.size()==3 and worker.points.size()>=3,"Three work sites")
			check(not l.nav.plan(l._pos(),worker.site.pos).is_empty(),"Reachable from square")
			var prev:Vector2=worker.site.pos
			for point in worker.points:
				ok=ok and l.nav.clear(prev,point,.345) and l.nav.valid(point,.345)
				for key in l.sites:
					if key.begins_with("neighbor_") or key in r.street.EXISTING:continue
					var near:Vector2=Geometry2D.get_closest_point_to_segment(l.sites[key].pos,prev,point)
					ok=ok and near.distance_to(l.sites[key].pos)>.9
				prev=point
		check(ok,"Routes avoid doors, scenery and story visitors")
		check(title.size()==4 and book.size()==4,"Unique names and trades in each city")
		var first:Vector2=l.sites.neighbor_0.pos
		for n in 150:l.tick(.05)
		check(first.distance_to(l.sites.neighbor_0.pos)>.1 or first.distance_to(l._pos())<1.85,"Moves or greets nearby visitor")
		if city in [1,8,17,28]:await frames()
	check(classes.size()==12,"All twelve professions")
	l.enter(1,"market")
	check(r.street.walkers.is_empty() and not l.sites.has("neighbor_0"),"No actor state past unload")

func run():
	await spawn()
	g.draft.preset()
	g.command("enter")
	var cfg:=ConfigFile.new()
	cfg.set_value("people","active",9999)
	cfg.set_value("people","trust",[3,-1,0,"bad"])
	r.read_save(cfg)
	check(r.active==-1 and r.trust.count(0)==144,"Ignore invalid state")
	r.read_save(ConfigFile.new())
	check(r.active==-1 and r.brief()=="","Migrate previous saves")
	g.command("quarter")
	check(l.kind=="city" and l.sites.has("neighbor_0"),"Discover resident")
	approach("neighbor_0")
	check(g.page=="residents" and r.current==0 and l.near("neighbor_0"),"Direct walking and conversation")
	await snap("painter")
	await tap("people_chat")
	check(r.subject==1,"Personal story")
	await tap("people_task")
	await tap("people_take")
	check(r.active==0 and not r.ready(),"Take errand")
	await tap("people_walk")
	walk()
	check(g.page=="district" and l.guide=="landmark" and r.ready(),"Automatic walk to landmark")
	g.command("guide_back")
	g.command("guide_open")
	await tap("guide_personal")
	check(r.remote and g.page=="residents","Personal log")
	cmd("finish")
	check(r.active==0,"No remote reward")
	cmd("walk")
	walk()
	check(g.page=="residents" and not r.remote,"Find moving master")
	var coins:int=g.town.data.silver
	cmd("finish")
	cmd("finish")
	check(g.town.data.silver==coins+8 and r.trust[0]==1 and g.life.reputation[0]==1,"Exactly one first reward")
	g.gear.materials[4]=0
	cmd("take")
	await snap("request")
	g.emit_event("gather",1,"0")
	check(r.progress==0,"Wrong district")
	g.emit_event("gather",0,"1")
	check(r.progress==1 and not r.ready(),"Second task progress")
	cmd("back")
	g.save_game()
	g.queue_free()
	await frames()
	await spawn()
	check(r.trust[0]==1 and r.active==0 and r.progress==1,"Per-profile progress")
	g.command("continue")
	g.emit_event("gather",0,"1")
	approach("neighbor_0")
	check(r.ready(),"Non-delivery objective")
	var runes:int=g.life.goods[2]
	cmd("gift")
	cmd("gift")
	check(r.active==-1 and r.trust[0]==2 and g.life.reputation[0]==3 and g.life.goods[2]==runes+1,"One keepsake and friendship")
	cmd("back")
	approach("neighbor_2")
	await snap("herbs")
	cmd("take")
	cmd("walk")
	walk()
	check(l.kind=="inn" and r.ready(),"Real interior counts")
	l.enter(0,"city")
	approach("neighbor_2")
	cmd("finish")
	g.gear.materials[3]=3
	cmd("take")
	var guard:int=g.politics.guard[0]
	await snap("choice")
	cmd("help")
	check(r.active==-1 and g.gear.stock(3)==0 and g.politics.guard[0]==guard+1,"Supplies aid the city")
	cmd("back")
	approach("neighbor_1")
	cmd("take")
	cmd("refuse")
	cmd("cancel")
	check(r.active==-1 and r.trust[1]==0,"Abandon without reward")
	cmd("back")
	l.enter(21,"city")
	approach("neighbor_0")
	await snap("boat")
	cmd("back")
	await snap("harbor")
	await tour()
	r.fresh()
	check(r.active==-1 and r.trust.count(0)==144,"Fresh hero")
	g.queue_free()
	await frames()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("RESIDENTS   %d checks   %d failures"%[checks,failed])
	quit(1 if failed>0 else 0)
