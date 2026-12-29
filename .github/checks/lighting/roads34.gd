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
			["vale",6,0.,-17.],["wild",8,-17.],["salt",9,17.]]:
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
