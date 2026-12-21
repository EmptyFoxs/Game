extends SceneTree
var g
var p
var errors:=[]
var checks:=0
var uid:="user://folio-"+str(Time.get_ticks_usec())+".cfg"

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
	await tap("adventure_open")
	await tap("folio_open")
	await tap("folio_areas")
	test(g.folio.areas and g.folio.Book.AREAS.size()==36,"areas")
	await tap("folio_prev")
	test(g.folio.index==30,"previous page")
	await tap("folio_more")
	test(g.folio.index==0,"next page")
	await tap("folio_walks")
	await tap("folio_go")
	var l=g.locals
	var seen:={}
	for i in 19:
		if i>0:
			g.command("folio_open")
			g.command("folio_pick_"+str(i))
			g.command("folio_go")
		test(l.active and l.kind=="memory" and l.level==i and not l.hostile(),"detour "+str(i))
		if l.kind!="memory":break
		var mesh:Mesh=l.root.get_node("BookMonument").mesh
		var signature:=hash(mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
		test(not seen.has(signature),"reused landmark "+str(i))
		seen[signature]=true
		test(l.sites.has("witness") and l.sites.has("sentinel"),"residents "+str(i))
		test(l.valid(l.data.start,.42),"spawn "+str(i))
		test(not l.nav.plan(l.data.start,l.sites.exit.pos,.42).is_empty(),"district "+str(i))
		for n in 3:
			var key:="seal"+str(n)
			var pos:Vector2=l.sites[key].pos
			test(l.valid(pos,.43),"stop "+str(i)+key)
			if n==0:g.command("folio_next")
			else:g.command("folio_follow")
			test(l.target==key and not l.trail.is_empty(),"walk "+str(i)+key)
			for frame in 1500:
				var dir:Vector2=l.drive(.04,Vector2.ZERO)
				g.hero.position=g.floor_pos(l.slide(l._pos(),dir*.04*4.6,.345))
				l.tick(.04)
				if g.page=="folio":break
			test(g.page=="folio" and g.folio.pin==n and g.folio.count_at(i)==n+1,"stop recorded "+str(i)+key)
		g.command("folio_back")
		await process_frame
	if l.active:
		g.save_game()
		var pos:Vector2=l._pos()
		g.queue_free()
		await process_frame
		await setup()
		g.command("continue")
		l=g.locals
		test(l.active and l.kind=="memory" and l.level==18 and l._pos().distance_to(pos)<.01,"restore")
		for i in 19:test(g.folio.count_at(i)==3,"restore stamps "+str(i))
		g.command("folio_exit")
		test(g.in_city and not l.active,"return home")
		l.enter(14,"city")
		g.command("adventure_open")
		g.command("folio_open")
		g.command("folio_go")
		g.command("folio_exit")
		test(l.active and l.kind=="city" and l.region==14,"return to Freetown")
	g.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(uid))
	print("FOLIO ",checks," checks, errors ",errors.slice(0,10))
	quit(0 if errors.is_empty() else 1)
