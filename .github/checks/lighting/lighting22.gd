extends SceneTree
var game
var errors:=0
var count:=0
var pictures:=0
var folder:=OS.get_environment("LIGHTING_OUT")
var group:=OS.get_environment("LIGHTING_KIND")
func check(ok:bool,label:String):
	count+=1
	if not ok:
		push_error(label)
		errors+=1

func _initialize():
	OS.set_environment("ECHO_QA","1")
	go.call_deferred()

func photograph(label:String,shadows:=2,climate=null):
	for q in [0,1,2,3]:
		game.quality=q
		game.display16.shadow_mode=shadows
		game.tune_rendering()
		if climate:
			climate._forecast(0.,true)
			climate._follow()
		await process_frame
		var fx=game.display16.lighting
		check(game.sun.shadow_enabled==(shadows>0) and game.display16.effective_shadows()==shadows,"sun "+label)
		check(fx.post.visible==(q>0) and fx.last==q,"pass "+label)
		check(game.hero._parts[0].has_meta("court_original")== (q>0),"hero "+label)
		if folder!="":
			root.msaa_3d=Viewport.MSAA_DISABLED
			await RenderingServer.frame_post_draw
			var shot:=root.get_texture().get_image()
			check(shot.save_png(folder+"/"+label+"_"+str(q)+".png")==OK,"capture "+label)
			pictures+=1

func inspect_view(label:String,hour:=12):
	game.elements.props.step(.016)
	var anchor:Vector3=game.hero.position+Vector3(0.,.7,-1.7)
	game.camera.position=anchor+Vector3(6.,8.15,10.5)
	game.camera.look_at(anchor)
	game.watch.elapsed=fposmod(hour*20.-192.-game.wild.travel_time,480.)
	game.watch.tick(.001)
	await photograph(label+"_%02d"%hour)
	game.quality=0
	game.tune_rendering()

# Pick a clear and a wet sample from each region's own climate. The marsh
# always gets rain, the glacier only snow and the volcanic canyon stays dry.
func sample(zone:int,wet:bool)->float:
	var clock:=0.
	var best:=-INF
	for t in 480:
		var fall:Vector2=game.wild.climate._weather(t,zone)
		var value:float=(fall.x+fall.y)*(1. if wet else -1.)
		if value>best:
			best=value
			clock=float(t)
	return clock

func weather_views():
	var w=game.wild
	for r in 14:
		seed(612+r)
		var bridge:=r==13
		var name:="biome%02d"%r
		var target:Vector3
		var offset:=Vector3(6.,8.15,10.5)
		if bridge:
			name="bank"
			game.quest_taken=true
			game.spawn_stage(1)
			target=Vector3(3.46,.44,2.3)
			offset=Vector3(3.25,2.34,4.6)
		else:
			if r==12:
				name="pier"
				w.enter(Vector2(-239.4,11.1))
				target=Vector3(-245.65,.29,17.17)
				offset=Vector3(-2.55,2.98,5.7)
			else:
				w.enter(w.center(r)+Vector2(3.,9.))
				check(w.biome(w.region(w.pos()))==r,"biome "+name)
				target=game.hero.position+Vector3(0.,.7,-1.7)
		game.camera.position=target+offset
		game.camera.look_at(target)
		var climate=game.bridge28 if bridge else w.climate
		for n in 3:
			if bridge:
				game.watch.elapsed=[528.,248.,1008.][n]-w.travel_time
			else:
				w.travel_time=sample(w.biome(w.region(w.pos())),n==2)
				game.watch.elapsed=fposmod((248. if n==1 else 48.)-w.travel_time,480.)
			game.watch.tick(.001)
			check(game.watch.night()==(n==1),"clock "+name)
			for shadows in 3:
				var key:="%s_%s_s%d"%[name,["day","night","weather"][n],shadows]
				await photograph(key,shadows,climate)
			print("SKY28 ",name," ",n," rain ",climate._rain," snow ",climate._snow," energy ",game.sun.light_energy)
		game.quality=0
		game.tune_rendering()

func go():
	seed(78)
	game=load("res://world.tscn").instantiate()
	game.save_path="user://lighting_%d.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	game.draft.job=1
	game.draft.preset()
	game.command("enter")
	game.set_process(false)
	game.set_physics_process(false)
	game.hud.get_parent().visible=false
	game.sound.set_enabled(false)
	var d=game.display16
	d.adaptive=false
	for level in [2,0,1]:
		d.shadow_mode=level
		game.quality=2
		game.tune_rendering()
		check(game.sun.shadow_enabled==(level!=0) and game.detail_quality()==2,"shadow independence")
		check(d.lighting.mat.get_shader_parameter("taps")==[0,4,14][level],"shadow budget")
		check(game.sun.directional_shadow_mode==(DirectionalLight3D.SHADOW_ORTHOGONAL if level==1 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS),"shadow splits")
		game.save_game()
		game.load_profile()
		check(d.shadow_mode==level,"persist "+str(level))
	d.battery=true
	game.tune_rendering()
	check(not game.sun.shadow_enabled and game.detail_quality()==0,"battery")
	d.battery=false
	d.shadow_mode=2
	d.tier=1
	game.tune_rendering()
	check(d.effective_shadows()==1 and game.detail_quality()==1,"adaptive 1")
	d.tier=2
	game.tune_rendering()
	check(d.effective_shadows()==0 and game.detail_quality()==0,"adaptive 2")
	d.reset()
	game.quality=0
	game.tune_rendering()
	if group=="sky28":await weather_views()
	for env in ["city","dungeon","land"]:
		if group!="" and group!=env:continue
		for r in 36:
			seed(113+r)
			if env=="land":
				game.wild.enter(game.wild.center(r)+Vector2(3.,9.))
				check(game.wild.region(game.wild.pos())==r,"region "+str(r))
			else:
				game.locals.enter(r,env,0)
				check(game.locals.region==r and game.locals.kind==env,"interior "+str(r))
			game.elements.props.step(.016)
			var p:Vector3=game.hero.position+Vector3(0.,.7,-1.7)
			game.camera.position=p+Vector3(6.,8.15,10.5)
			game.camera.look_at(p)
			for t in ([12,18] if env=="land" else ([12,22] if env=="city" else [12])):
				game.watch.elapsed=fposmod(t*20.-192.-game.wild.travel_time,480.)
				game.watch.tick(.001)
				if game.wild.active:game.wild.climate._forecast(.016,true)
				check(absf(game.watch.hour()-float(t))<.02,"civil time")
				await photograph("%s%02d_%02d"%[env,r,t])
			print("PLACE ",env," ",r," ",game.wild.hub_name(r)," ",pictures)
			game.quality=0
			game.tune_rendering()
	if group in ["","dungeon"]:
		game.quest_taken=true
		game.spawn_stage(1)
		game.elements.props.step(.016)
		var p:Vector3=game.hero.position+Vector3(0.,.7,-1.7)
		game.camera.position=p+Vector3(6.,8.15,10.5)
		game.camera.look_at(p)
		game.watch.elapsed=528.-game.wild.travel_time
		await photograph("bridge_12",2,game.bridge28)
		for t in [6,12,18,22]:
			game.watch.elapsed=fposmod(t*20.-192.-game.wild.travel_time,480.)
			game.watch.tick(.001)
			var edge:=Vector3(3.46,.44,2.3)
			game.camera.position=edge+Vector3(3.25,2.34,4.6)
			game.camera.look_at(edge)
			await photograph("bank_%02d"%t,2,game.bridge28)
	if group.begins_with("rooms"):
		var start:=int(group.substr(5))*9
		for r in range(start,start+9):
			for kind in game.locals.ROOMS:
				seed(113+r)
				game.locals.enter(r,kind,0)
				check(game.locals.kind==kind and game.locals.region==r,"room "+kind)
				await inspect_view("%s%02d"%[kind,r])
	if group=="depth":
		var plan=load("res://delves/hollows.gd").new()
		for r in 36:
			for level in range(1,plan.floors(r)):
				seed(113+r)
				game.locals.enter(r,"dungeon",level)
				check(game.locals.kind=="dungeon" and game.locals.level==level,"lower floor")
				await inspect_view("lower%02d-%d"%[r,level])
		for walk in game.folio.Book.WALKS.size():
			game.locals.enter(0,"memory",walk)
			check(game.locals.kind=="memory" and game.locals.level==walk,"walk")
			await inspect_view("walk%02d"%walk)
		for idx in [0,2,3]:
			game.quest_taken=idx!=0
			game.spawn_stage(idx)
			await inspect_view("abbey%02d"%idx)
		game.spawn_stage(0,false,true)
		await inspect_view("trail")
		game.town.last_position=Vector2(17.,0.)
		game.spawn_stage(0,true)
		for hour in [6,12,18,22]:
			await inspect_view("eastgate",hour)
	game.queue_free()
	await process_frame
	await process_frame
	print("LIGHTING22 ",count," checks, ",errors," failures, ",pictures," images")
	quit(int(errors>0))
