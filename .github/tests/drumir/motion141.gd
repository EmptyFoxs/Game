extends SceneTree

# Exercise the actual bridge rails, hero collider and dodge input. Simulate
# different physics tick rates without tying the test to the display.
var g
var m
var checks:=0
var errors:=0
var landings:={}
const SPEED:=5.

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		errors+=1
		push_error(label)

func move(stick:Vector2,dt:float):
	var p:Vector2=g.xz(g.hero.position)
	var delta:Vector2=m.walk(stick,SPEED,dt,true)
	g.move_unit(g.hero,delta)
	m.steer(delta,g.xz(g.hero.position)-p)

func rail(hz:int):
	var dt:=1./hz
	var x:float=g.RAIL-g.body_radius(g.hero)
	for axis in [Vector2(1.,1.).normalized(),Vector2(-.6,-.15),Vector2(.98,-.1)]:
		var start:=Vector3(x*signf(axis.x),0.,0.)
		g.hero.position=start
		m.reset()
		for i in hz:move(axis,dt)
		var label:=" %s @%d"%[axis,hz]
		var want:float=SPEED*axis.y
		var along:float=want*(1.-.5*m.DRIVE[0]*absf(axis.y))
		check(absf(g.hero.position.x-start.x)<.001,"Stayed on bridge"+label)
		check(absf(g.hero.position.z-along)<.001,"Tangent distance"+label)
		check(m.velocity.distance_to(Vector2(0.,want))<.001,"No lost speed or boost"+label)
		for i in ceili(.1*hz):move(Vector2.ZERO,dt)
		var coast:float=want*.5*m.STOP[0]*absf(axis.y)
		check(absf(g.hero.position.z-along-coast)<.001 and m.velocity.is_zero_approx(),"Brake along rail"+label)
		move(Vector2(-signf(axis.x),0.),dt)
		check(absf(g.hero.position.x)<x and not m.touching_wall,"Leave on first input"+label)
	m.reset()
	g.hero.position=Vector3(x-.25,0,0)
	for i in ceili(.3*hz):move(Vector2.RIGHT,dt)
	check(is_equal_approx(g.hero.position.x,x) and m.velocity.is_zero_approx(),"No stored thrust @%d"%hz)
	for i in hz:move(Vector2(.8,.6),dt)
	check(absf(g.hero.position.z-3.*(1.-.3*m.DRIVE[0]))<.001,"Scrape then steer @%d"%hz)
	g.hero.position=Vector3(x,0.,g.BANK+g.body_radius(g.hero)-.25)
	for i in ceili(.4*hz):move(Vector2(.8,.6),dt)
	check(g.hero.position.x>x+.65 and not m.touching_wall,"Clear end of rail @%d"%hz)

func doorway(hz:int):
	# Use the dungeon grid collision routine with a narrow gap in a wall.
	var dt:=1./hz
	var l=g.locals
	l.active=true
	l.nav.setup({"bounds":Rect2(-5,-6,10,12),"walls":[Rect2(.346,-5,1,5),Rect2(.346,2,1,3)]})
	m.reset()
	g.hero.position=Vector3(0.,0.,-1.)
	var inside:=true
	for i in ceili(.75*hz):
		move(Vector2(.8,.6),dt)
		inside=inside and l.valid(g.xz(g.hero.position),g.body_radius(g.hero))
	check(inside,"Never cross masonry @%d"%hz)
	check(g.hero.position.x>.85 and not m.touching_wall,"Slide into doorway @%d"%hz)
	m.reset()
	g.hero.position=Vector3(0.,0.,-1.)
	m.roll_step(Vector2.RIGHT,Vector2(.8,.6),0.,1.)
	check(g.hero.position.x<.001 and g.hero.position.z>0.,"Deflect roll along wall @%d"%hz)
	l.active=false

func dodge(hz:int):
	var dt:=1./hz
	for angle in [0.,.19,1.57,-1.57,PI]:
		g.state="idle"
		g.hero.position=Vector3.ZERO
		g.move_dir=Vector2.UP.rotated(angle)
		g.cooldown[2]=0.
		g.tempo.reset()
		g.action(2,Vector2.UP)
		check(g.state=="dodge" and is_equal_approx(g.invulnerable,.25) and is_equal_approx(g.cooldown[2],1.04),"Recovery and protection")
		var travelled:=0.
		for i in hz:
			if g.state!="dodge":break
			var prev:Vector3=g.hero.position
			g.update_hero(dt)
			travelled+=g.hero.position.distance_to(prev)
		var label:=" %.2f @%d"%[angle,hz]
		var trim:=0. if angle==PI else clampf(angle,-.45,.45)
		check(absf(Vector2.UP.angle_to(g.face)-trim)<.0001,"Final heading"+label)
		check(g.state=="idle" and absf(travelled-3.14)<.001,"Dodge distance"+label)
		if not landings.has(angle):landings[angle]=g.hero.position
		check(g.hero.position.distance_to(landings[angle])<.0005,"Consistent landing"+label)

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://motion141_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	g.spawn_stage(1)
	g.panel("")
	g.grace=0.
	m=g.motion
	for hz in [30,60,90,120]:
		rail(hz)
		doorway(hz)
		dodge(hz)
	for file in [g.save_path,g.save_path+".profiles"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	g.queue_free()
	await process_frame
	print("MOTION141 ",checks," checks, ",errors," failures")
	quit(1 if errors>0 else 0)
