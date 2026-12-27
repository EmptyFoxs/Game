extends SceneTree
# Exercise real class meshes, seat and gait poses. Independent of frame
# scheduling and the per-instance animation offset used by the game.
const Actor=preload("res://actors/actor.gd")
const Cloth=preload("res://tailor28/windward.gd")
var checks:=0
var failures:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	run.call_deferred()

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",label)

func rigged(job:int)->Actor:
	var h:=Actor.new()
	root.add_child(h)
	h.setup("hero")
	h.outfit(job,job,job)
	h.refit_sculpt24()
	h._time=2.
	return h

func exercise(job:int,level:int,hz:int):
	set_meta(&"sculpt24",level)
	var h:=rigged(job)
	var twin:=rigged(job)
	var c:Cloth=h.cape28
	var other:Cloth=twin.cape28
	var dt:=1./hz
	var mesh:=c.cloth.mesh
	var dye:Color=c.thread.get_shader_parameter("wool")
	check(c.thread!=other.thread and mesh==other.cloth.mesh,"local weather, shared geometry")
	c.weather(0.,0.,0.,0.,0.,true)
	for i in hz:
		for actor in [h,twin]:
			actor.position-=actor.basis.z*dt*4.4
			actor.pose(dt,"run",0.)
	check(c.bends==other.bends and c.speeds==other.speeds,"dry forecast leaves inertia alone")
	c.weather(.25,0.,.1,0.,.125,false)
	var drizzle:=c.wind.length()
	c.weather(1.,0.,1.,0.,.125,false)
	check(c.wind.length()>drizzle*3.9 and c.wind.x>0. and c.wind.z<0.,"rain fall axis and strength")
	var gust:=c.wind
	c.weather(1.,0.,1.,1.,.125,false)
	check(absf(gust.length()-c.wind.length())>.1 and gust.normalized().dot(c.wind.normalized())>.999,
		"gusts change strength on travel clock")
	check(c.thread.get_shader_parameter("weather28")==Vector3(1.,0.,1.),"wet wool and fresh rain")
	check(other.thread.get_shader_parameter("weather28")==Vector3.ZERO,"dry twin")
	c.weather(0.,0.,1.,2.,.125,false)
	check(c.wind==Vector3.ZERO and c.exposure==Vector3.RIGHT,"water retained after rain")
	for i in hz:
		for actor in [h,twin]:
			actor.position-=actor.basis.z*dt*4.4
			actor.pose(dt,"run",0.)
	check(c.bends[5].x<other.bends[5].x-.018,"soaked cloth hangs lower on the run")
	c.weather(0.,1.,0.,0.,0.,true)
	check(c.exposure==Vector3.UP,"snow at start")
	var lateral:=[]
	for angle in [0.,PI]:
		h.rotation.y=angle
		for i in hz:h.pose(dt,"idle",0.)
		lateral.append(c.bends[4].z+c.bends[9].z+c.bends[14].z)
	check(lateral[0]*lateral[1]<-.015,"wind crosses opposite rail after turn")
	c.weather(0.,0.,0.,1.,.125,false)
	check(c.exposure.y>.9 and c.exposure.y<1.,"snow lingers")
	c.weather(1.,0.,.6,2.,1.,false)
	check(c.exposure.y<.3 and c.exposure.x>.59,"rain washes off snow")
	for i in hz:h.sit(dt,Transform3D.IDENTITY,true,.24,.8)
	check(c.bends[5].x>.1,"wet cloth clears saddle")
	h.sit(dt,Transform3D.IDENTITY,false,.43,.28)
	h.react_to_hit(true,Vector2.RIGHT)
	h.pose(dt,"attack",.38)
	h.pose(2.,"dodge",.56)
	var bounded:=true
	for k in c.bends.size():
		bounded=bounded and c.rig.get_bone_global_pose(k).is_finite() and c.bends[k].length()<.5
	check(bounded,"wet hinges remain bounded after pause")
	check(c.cloth.mesh==mesh and c.thread.get_shader_parameter("wool")==dye,"mesh and dye preserved")
	set_meta(&"sculpt24",5-level)
	h.refit_sculpt24()
	check(h.cape28==c and c.thread.get_shader_parameter("weather28")==c.exposure,"weather survives LOD switch")
	c.clear_weather()
	check(c.thread.get_shader_parameter("weather28")==Vector3.ZERO and c.wind==Vector3.ZERO,"clear on exit")
	c.weather(.9,0.,1.,0.,0.,true)
	set_meta(&"sculpt24",level-2)
	h.refit_sculpt24()
	check(not h.cape28 and not c.thread and c.wind==Vector3.ZERO,"no simulation on legacy tiers")
	twin.free()
	h.free()

func outdoors():
	var game=load("res://world.tscn").instantiate()
	game.save_path="user://mantle28_test.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.sound.set_enabled(false)
	game.quality=3
	game.tune_rendering()
	for cmd in ["next","next","enter","world_open"]:game.command(cmd)
	var w=game.wild
	var climate=w.climate
	w.travel_time=0.
	w.enter(w.center(9)+w.START)
	var cloak:Cloth=game.hero.cape28
	check(cloak.exposure.z>.45 and is_equal_approx(cloak.exposure.x,climate._wet),"marsh rain")
	w.enter(w.center(11)+w.START)
	check(cloak.exposure==Vector3.ZERO and cloak.wind==Vector3.ZERO,"previous area reset")
	cloak=game.hero.cape28
	check(cloak.exposure.y>.45 and cloak.exposure.z==0.,"glacier snow")
	game.quality=1
	game.tune_rendering()
	w.tick(.2)
	check(not game.hero.cape28,"legacy forecast skipped")
	game.quality=2
	game.tune_rendering()
	w.tick(.2)
	check(game.hero.cape28.exposure.y>0. and game.hero.cape28.wind.length()>.1,"forecast restored")
	cloak=game.hero.cape28
	game.spawn_stage(0,true)
	check(cloak.exposure==Vector3.ZERO and game.hero.cape28.exposure==Vector3.ZERO,"city is dry")
	game.queue_free()
	await process_frame
	await process_frame

func run():
	var uniforms:=Cloth.PRINT.get_shader_uniform_list()
	check(uniforms.any(func(u):return u.name=="weather28"),"brocade shader parsed")
	for job in 3:
		for level in [2,3]:
			for hz in [30,60]:exercise(job,level,hz)
	await outdoors()
	print("MANTLE28 ",checks," checks, ",failures," failures")
	quit(int(failures>0))
