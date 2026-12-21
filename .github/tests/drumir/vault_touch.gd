extends SceneTree
var g
var p
var errors:=[]
var checks:=0
var uid:="user://vault-touch-"+str(Time.get_ticks_usec())+".cfg"

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func test(ok:bool,label:String):
	checks+=1
	if not ok:
		errors.append(label)
		if errors.size()<8:push_error(label)

func setup():
	g=load("res://world.tscn").instantiate()
	g.save_path=uid
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	p=g.paths
	await process_frame

func tap(key:String):
	await process_frame
	await process_frame
	var zones:Dictionary=g.hud.zones
	test(zones.has(key),"missing "+key)
	if not zones.has(key):return
	for name in zones:
		test(Rect2(Vector2.ZERO,g.hud.size).encloses(zones[name]),"bounds "+name)
		for other in zones:
			if name<other:test(not zones[name].intersects(zones[other]),"overlap "+name+" "+other)
	var center:Vector2=zones[key].get_center()
	for down in [true,false]:
		var event=InputEventScreenTouch.new()
		event.index=0
		event.position=center
		event.pressed=down
		g.hud._input(event)

func run():
	await setup()
	g.command("enter")
	g.hud.touch=true
	var l=g.locals
	l.enter_vault(4)
	for size in [Vector2(1280,720),Vector2(1562,720)]:
		g.hud.size=size
		for key in ["secret","chest2"]:
			g.hero.position=g.floor_pos(l.sites[key].pos)
			g.update_camera(1.)
			test(l.nearest()==key and l.sealed(key),"visible sealed "+key)
			test(l.objective()=="chest" and l.direction()=="К первой руне","first prompt")
			await tap("nearby")
			test(l.target=="chest" and not l.done(key),"redirect "+key)
			l.stop()
			await tap("vault_step")
			test(l.target=="chest","banner")
			await tap("guide_open")
			await tap("guide_walk:"+key)
			test(l.target=="chest" and not l.done(key),"map redirect")
			l.stop()
	for key in ["chest","chest2","secret","relic"]:
		test(l.objective()==key and not l.sealed(key),"objective "+key)
		g.hero.position=g.floor_pos(l.sites[key].pos)
		g.update_camera(1.)
		await tap("nearby")
		test(l.done(key),"touch "+key)
		var silver:int=g.town.data.silver
		g.command("nearby")
		test(g.town.data.silver==silver,"double tap "+key)
	test(l.objective()=="exit","finished")
	# A guard in the room must still prevent looting.
	l.enter(4,"dungeon")
	g.hero.position=g.floor_pos(l.sites.chest.pos)
	var f:Dictionary=g.foes[0]
	f.active=true
	f.node.position=g.hero.position
	g.command("nearby")
	test(l.danger() and not l.done("chest"),"combat")
	f.active=false
	g.command("nearby")
	test(l.done("chest"),"after combat")
	g.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(uid))
	print("VAULT TOUCH ",checks," checks, errors ",errors.slice(0,10))
	quit(0 if errors.is_empty() else 1)
