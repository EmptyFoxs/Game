extends SceneTree

const Book=preload("res://saga/volumes.gd")
const PROFILE:="user://drumir_cast_qa.cfg"
var g
var cast
var album
var checks:=0
var failed:=0
var capture:=OS.get_environment("CAPTURE")

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(what)

func frames():
	await process_frame
	await process_frame

func snap(label:String):
	if capture.is_empty() or DisplayServer.get_name()=="headless":return
	await frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(capture+"/cast-"+label+".png")

func press(cmd:String):
	await frames()
	check(g.hud.zones.has(cmd),"Missing button "+cmd)
	if not g.hud.zones.has(cmd):return
	var box:Rect2=g.hud.zones[cmd]
	check(Rect2(Vector2.ZERO,g.hud.size).encloses(box),"Off-screen button "+cmd)
	for down in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.index=1
		e.position=box.get_center()
		e.pressed=down
		g.hud._input(e)

func remove_profile():
	for path in [PROFILE,PROFILE+".profiles"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func coverage():
	var names:Array=cast.names()
	check(names.size()>=84,"Complete character list")
	check(Book.CHAPTERS.size()==270,"All nine volumes")
	for ch in Book.CHAPTERS:
		var who:String=ch[1]
		check(names.has(cast.identify(who)),"Missing speaker in "+ch[0]+": "+who)
		check(cast.description(who).length()>30,"Missing biography for "+who)
	for alias in cast.Roster.ALIASES:
		check(names.has(cast.identify(alias)),"Missing alias target for "+alias)
	check(cast.identify("Ноль Пятый")=="Пятый","Space in alias")
	check(cast.identify("Лун")==cast.identify("Тянь-Лун"),"Dragon aliases")
	for who in names:
		var data:Array=cast.Roster.PEOPLE[who]
		for index in [2,3]:
			var lines:Array=album._lines(data[index],g.hud.BODY,342.,16)
			check(not lines.is_empty() and lines.size()*16*1.34<=(128 if index==2 else 138),"Biography overflow "+who)

func models():
	var scene:=Node3D.new()
	root.add_child(scene)
	var shapes:={}
	for who in cast.names():
		var actor=cast.spawn(scene,who,Vector2(1,2))
		check(actor.position==Vector3(1,0,2) and actor.who==who,"District placement "+who)
		var bounds:AABB=actor.bounds()
		check(bounds.has_volume() and bounds.is_finite() and bounds.size.y>.6,"Character bounds "+who)
		var parts:Array=actor.find_children("*","MeshInstance3D",true,false)
		var signature:=[]
		for part in parts:
			check(part.mesh.get_surface_count()==1,"Unbatched mesh "+who)
			var arrays:Array=part.mesh.surface_get_arrays(0)
			signature.append(hash(arrays[Mesh.ARRAY_VERTEX]))
			signature.append(hash(arrays[Mesh.ARRAY_COLOR]))
		check(not signature.is_empty() and not shapes.has(signature),"Duplicate model "+who+" / "+str(shapes.get(signature)))
		shapes[signature]=who
		var initial:float=actor.body.position.y
		cast.tick(.122,Vector2(4,2))
		check(actor.rotation.y>0. and initial!=actor.body.position.y,"Turn and breathe "+who)
		match who:
			"Дана":
				var jug:MeshInstance3D=actor.arms[0].get_node("Relic")
				var hold:Transform3D=jug.transform
				var moving:Transform3D=jug.global_transform
				for j in 24:actor.animate(.065)
				check(hold.is_equal_approx(jug.transform) and not moving.is_equal_approx(jug.global_transform),"Dana keeps her grip on the handle")
				check(jug.get_aabb().size.x>.25 and jug.get_aabb().size.y>.26,"Ceramic silhouette")
				var head:MeshInstance3D=actor.head
				var triangle_count:=0
				for part in parts:triangle_count+=part.mesh.surface_get_array_len(0)/3
				check(triangle_count<=8400 and head.get_aabb().size.x>.38,"Dana model triangle budget and width")
			"Шад":check(actor.arms.size()==4 and actor.wings.size()==2,"Extra arms and two dragon heads")
			"Тяньлунь","Асмодей":check(actor.wings.size()==2,"Animated wings "+who)
			"Ллос":check(actor.has_node("Carapace"),"Eight-legged form")
			"Пятый":check(actor.floating and actor.ring!=null,"Floating eye")
		cast.clear()
		check(cast.live.is_empty() and not actor.visible and actor.is_queued_for_deletion(),"Clean district on exit "+who)
		if shapes.size()%12==0:await process_frame
	var orphan=cast.spawn(scene,"Лаит",Vector2.ZERO)
	orphan.free()
	cast.tick(.1,Vector2.ZERO)
	check(cast.live.is_empty(),"Parent district removed first")
	scene.queue_free()

func gallery():
	g.command("saga_open")
	await press("saga_play")
	await press("saga_cast")
	check(paused and g.page=="castbook" and album.selected==Book.CHAPTERS[0][1],"Open current speaker")
	await press("castbook_book1")
	await press("castbook_pick0")
	check(album.selected=="Лаит","Select character by touch")
	if DisplayServer.get_name()!="headless":
		check(album.actor.who=="Лаит" and album.view.world_3d!=g.get_world_3d(),"Independent render")
	await snap("lait")
	var angle:float=album.angle
	await press("castbook_right")
	check(album.angle>angle,"Rotate right")
	await press("castbook_left")
	check(is_equal_approx(album.angle,angle),"Rotate left")
	await press("castbook_zoom")
	check(album.zoom,"Magnify portrait")
	await snap("close")
	await press("castbook_next")
	check(not album.zoom and album.page==1 and album.selected==album.items[album.ROWS],"Change page resets zoom")
	await press("castbook_prev")
	check(album.page==0,"Previous page")
	var visited:={}
	for n in range(1,10):
		await press("castbook_book"+str(n))
		check(album.volume==n and album.page==0 and not album.items.is_empty(),"Volume "+str(n))
		for who in album.items:visited[who]=true
	check(visited.size()==cast.names().size(),"The index reaches every model")
	await press("castbook_back")
	check(g.page=="saga" and g.saga.view=="chapter" and album.view==null,"Return to same chapter, release SubViewport")
	g.command("saga_close")
	cast.open("Ноль Пятый")
	check(album.selected=="Пятый" and album.volume==8,"Alias opens the correct volume")
	g.menu_back()
	check(g.page=="" and not paused,"System back resumes game")

func district():
	g.locals.enter(0,"city")
	check(g.locals.sites.has("companion") and cast.live.size()==1,"Companion in district")
	if not g.locals.sites.has("companion"):return
	var actor=g.locals.sites.companion.node
	g.hero.position=g.floor_pos(g.locals.sites.companion.pos)
	g.locals.use("companion")
	await press("guide_heroes")
	check(g.page=="castbook" and album.selected==actor.who,"View the character from the street")
	g.menu_back()
	check(g.page=="district" and g.locals.guide=="companion","Return to conversation")
	g.command("guide_back")
	g.locals.enter(0,"inn")
	check(cast.live.is_empty() and album.view==null,"No stale people in interior")

func run():
	remove_profile()
	g=load("res://world.tscn").instantiate()
	g.save_path=PROFILE
	root.add_child(g)
	g.sound.set_enabled(false)
	g.set_process(false)
	g.set_physics_process(false)
	cast=g.castbook
	album=cast.gallery
	await frames()
	g.command("enter")
	coverage()
	await models()
	await gallery()
	await district()
	g.queue_free()
	await frames()
	remove_profile()
	print("PORTRAITS ",checks," checks, ",failed," failures")
	quit(1 if failed else 0)
