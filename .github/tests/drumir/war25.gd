extends SceneTree

const Tempo=preload("res://packs/tempo25.gd")
var failures:=0
var checks:=0
var g

func _initialize():
	OS.set_environment("ECHO_QA","1")
	run.call_deferred()

func check(ok:bool,message:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",message)

func tap(key:String):
	await process_frame
	await process_frame
	if not g.hud.zones.has(key):
		check(false,"touch zone "+key)
		return
	check(true,"touch zone "+key)
	var at:Vector2=g.hud.zones[key].get_center()
	for pressed in [true,false]:
		var event:=InputEventScreenTouch.new()
		event.position=at
		event.index=1
		event.pressed=pressed
		g.hud._input(event)

func run():
	for fps in [30,60]:
		var tempo=Tempo.new()
		for i in 3:check(tempo.spend(2),"roll costs stamina")
		check(not tempo.spend(2),"fourth roll prevented")
		for i in fps*2:tempo.advance(1./fps,true)
		check(absf(tempo.stamina-53.02)<.03,"fixed recovery at "+str(fps))
		var intersections:=0
		for i in fps:
			if Tempo.sample_span(float(i)/fps,float(i+1)/fps,Tempo.CLEAVE_BEGIN,Tempo.CLEAVE_END).x>=0.:
				intersections+=1
		check(intersections>=5,"continuous sweep")
		check(Tempo.sample_span(.55,.85,.60,.77).is_equal_approx(Vector2(1./6.,.7333333)),"cross whole hit window")
	g=load("res://world.tscn").instantiate()
	g.save_path="user://war25-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	var t=g.trail
	for approach in [1,2,3]:
		t.fresh()
		t.index=19
		t.step=2
		t.begin()
		g.panel("")
		g.hero.position=g.floor_pos(t.destination)
		t.tick(.05)
		check(t.kind=="meet" and t.can_touch(),"at ford")
		if approach==2:
			t.imprint.coin=3
			t.imprint.lamp.custody=3
			t.imprint.lamp.copied=true
		g.command("trail_use")
		check(t.cinema.active and t.cinema.chapter==19,"cinematic")
		if t.cinema.active:
			for dt in [1.35,5.0,5.0]:
				t.cinema.tick(t,dt)
			g.command("film23_skip")
		check(g.page==t.ford.PAGE,"interactive ford")
		if approach==1:
			await tap("ford25_arm")
			t.ford.tick(t,.25)
			await tap("ford25_parry")
			check(t.ford.route==0,"early parry misses")
			await tap("ford25_arm")
			t.ford.tick(t,.8)
			await tap("ford25_parry")
		elif approach==2:await tap("ford25_flag")
		else:await tap("ford25_defend")
		check(t.ford.route==approach,"selected approach")
		await tap("ford25_a" if approach!=3 else "ford25_b")
		check(t.choice(19)==int(approach==3) and t.ford.guard==approach,"confirmed outcomes")
		check(t.ford.bell==(2 if approach==3 else 1),"bell")
		check(t.ford.road(t)[5]==("boss" if approach==3 else "walk"),"different final stages")
	g.queue_free()
	await process_frame
	print("WAR25 ",checks," checks ",failures," failures")
	quit(int(failures>0))
