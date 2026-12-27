extends SceneTree
var g
var failed:=0
var checks:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	run.call_deferred()

func check(value:bool,message:String):
	checks+=1
	if not value:
		failed+=1
		printerr("FAIL ",message)

func tap(id:String):
	g.hud.queue_redraw()
	await process_frame
	await process_frame
	check(g.hud.zones.has(id),"touch "+id)
	if not g.hud.zones.has(id):return
	var point:Vector2=g.hud.zones[id].get_center()
	for down in [true,false]:
		var event:=InputEventScreenTouch.new()
		event.index=1
		event.pressed=down
		event.position=point
		g.hud._input(event)

func run():
	root.size=Vector2i(1280,720)
	g=load("res://world.tscn").instantiate()
	g.save_path="user://name27-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.sound.set_enabled(false)
	g.set_process(false)
	g.set_physics_process(false)
	g.draft.preset()
	g.command("enter")
	var t=g.trail
	g.saga.open()
	await tap("links27_open")
	check(g.page=="trail_links27","saga opens cross-reference")
	var mapped:={}
	for i in 48:
		var linked:Array=t.links27.quests(i)
		check(not linked.is_empty(),"chapter linked")
		for n in linked:
			check(not mapped.has(n) and t.links27.chapter_for(n)==i,"unique relationship")
			mapped[n]=i
	check(mapped.size()==270,"all book quests linked")
	await tap("links27_back")
	check(g.page=="saga","return from atlas")
	for survived in [false,true]:
		t.fresh()
		if survived:
			t.ford.guard=1
			t.ford.route=1
			t.ford.bell=1
			t.imprint.lamp.custody=2
			t.house.owner=3
			t.house.heard=3
			t.house.ledger=3
			t.house.proof=3
		for chapter in range(28,36):
			t.index=chapter
			t.step=t.steps23().find("meet")
			t.begin()
			g.hero.position=g.floor_pos(t.destination)
			t.tick(.05)
			g.command("trail_use")
			check(t.cinema.active and t.cinema.cues.size()>=2,"cinema")
			if t.cinema.active:
				t.cinema.tick(t,2.6)
				g.command("film23_skip")
			if chapter in [30,34] and survived:
				await tap("name27_call2")
			await tap("name27_inspect")
			await tap("name27_a")
			if chapter==35:
				check(t.choice(35)<0 and t.name27.message.contains("Меня зовут Ива"),"Iva speaks before answer")
				await tap("name27_signed")
			check(t.choice(chapter)==0,"chapter answer")
		t.step=t.parts()
		t.reward=true
		g.panel("trail_reward")
		g.command("trail_claim")
		check(g.page=="trail_council","council")
		check((1 in t.name27.council_modes(t))==survived,"guard charter depends on testimony")
		await tap("trail_verdict1" if survived else "trail_verdict3")
		check(t.ending()==(1 if survived else 3),"committed charter")
		check((t.name27.heard==4)==survived,"witnesses")
		# Return via the same commands as the player so the next save
		# records the city, without leaving the outdoor checkpoint active.
		g.command("trail_back")
		g.command("pause")
		g.command("home")
		check(g.in_city and not g.wild.saved,"home after council")
		g.watch.streets.tick(g.watch,.1)
		var city:Node3D=g.watch.streets.root.get_node_or_null("NewCharter")
		check(city!=null and city.get_meta("contract")==("Второй ключ" if survived else "Сигналы без голоса"),"real street props")
		check(g.watch.streets.root.has_node("CharterWitness")==survived,"real street cast")
		# Optional hand-off for the two-project upgrade test in migrate28.gd.
		var folder:=OS.get_environment("DRUMIR_QA_27")
		if folder!="" and ProjectSettings.get_setting("application/config/version")=="0.27.0":
			g.wild.known={0:true,4:true,23:true}
			g.quality=3 if survived else 0
			g.display16.shadow_mode=1 if survived else 0
			g.shadows=survived
			g.muted=not survived
			g.zoom_mode=3 if survived else 2
			g.display16.rate=60 if survived else 30
			g.display16.adaptive=not survived
			g.display16.battery=not survived
			g.touchpad.button_size=2 if survived else 0
			g.touchpad.reach=0 if survived else 2
			g.touchpad.rise=2 if survived else 0
			g.touchpad.minimal=survived
			g.trail.speech.mode=1 if survived else 2
			g.trail.speech.speed=0 if survived else 2
			g.trail.speech.loudness=1 if survived else 3
			g.trail.speech.accent=2 if survived else 4
			g.watch.elapsed=2378.
			g.watch.restored=7
			g.tracker.pin=1
			g.build.hero_name="Рассвет" if survived else "Сумрак"
			g.save_game()
			var snap:=ConfigFile.new()
			check(snap.load(g.save_path)==OK,"load old profile")
			check(snap.save(folder.path_join("case%d.cfg"%int(survived)))==OK,"export old profile")
			var code:String=g.profiles.export_hero(0)
			check(g.profiles.transfer.decode(code)!=null,"valid previous hero code")
			var target:=FileAccess.open(folder.path_join("case%d.txt"%int(survived)),FileAccess.WRITE)
			target.store_string(code)
			target.close()
	g.queue_free()
	await process_frame
	print("NAME27 ",checks," checks ",failed," failures")
	quit(int(failed>0))
