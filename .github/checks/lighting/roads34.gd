extends SceneTree
# Fixed inspection points, distinct from the traversal tests.
func _initialize():
	OS.set_environment("ECHO_QA","1")
	run.call_deferred()

func run():
	var g=load("res://world.tscn").instantiate()
	g.save_path="user://roads34-light.cfg"
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	await process_frame
	g.draft.preset()
	g.command("enter")
	g.display16.adaptive=false
	g.quality=3
	g.display16.shadow_mode=2
	g.tune_rendering()
	var failed:=false
	for pair in [["market",0,15.],["border",0,24.],["woods",4,16.],["frontier",7,-18.],["hill",1,-18.],["canyon",10,18.],["dark",15,18.],
			["bone",2,-17.],["forum",3,-17.],["grove",5,17.],
			["vale",6,0.,-17.],["wild",8,-17.],["salt",9,17.],
			["silver",11,17.],["mine",12,17.],["chalk",13,0.,-17.],["mallow",14,-17.],
			["yew",16,17.],["pine",17,17.],["cedar",18,17.],["ash",19,0.,-17.],
			["ring",20,-17.],["burdock",27,17.],["mint",28,0.,-17.],["moss",29,17.],
			["foam",21,17.],["bay",22,17.],["glass",23,17.],["lotus",24,17.],
			["ice",25,17.],["kelp",26,17.],["ember",30,0.,17.],["thyme",31,17.],
			["sorrel",32,-17.],["bamboo",33,-17.],["thorn",34,-17.],["iris",35,0.,-17.]]:
		var target:Vector2=g.wild.center(pair[1])+Vector2(pair[3] if pair.size()==4 else 0.,pair[2])
		g.wild.enter(target)
		g.update_camera(1.)
		for i in 2:
			await process_frame
			if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
		print("ROADS34 frame ",pair[0]," ",g.hero.position," ",g.camera.transform," ",g.detail_quality())
		if DisplayServer.get_name()=="headless":continue
		var picture:=root.get_texture().get_image()
		var out:=OS.get_environment("VERGE34")+"/town-"+str(pair[0])+".webp"
		if picture.get_size()!=Vector2i(1152,648) or picture.save_webp(out,false,.93)!=OK:
			push_error("Bad frame "+out)
			failed=true
	g.queue_free()
	await process_frame
	print("ROADS34 finish ",not failed)
	quit(int(failed))
