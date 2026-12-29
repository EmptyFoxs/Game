extends SceneTree
# Actual guided walk, same steps, unmodified lens, sky and touch HUD.
func _initialize():run.call_deferred()

func run():
	var game=load("res://preview34/bridge.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.sound.set_enabled(false)
	await process_frame
	game.command("walk34")
	var frames:=[0,48,85,115,195,265,316,369,471]
	var failed:=false
	for step in 472:
		game.step(1./60.)
		game.update_camera(1./60.)
		if not step in frames:continue
		for i in 2:
			await process_frame
			if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
		print("VERGE34 frame ",step," ",game.hero.position," ",game.camera.transform," ",game.detail_quality())
		if DisplayServer.get_name()=="headless":continue
		var picture:=root.get_texture().get_image()
		var out:=OS.get_environment("VERGE34")+"/trail-%03d.webp"%step
		if picture.get_size()!=Vector2i(1152,648) or picture.save_webp(out,false,.93)!=OK:
			push_error("Bad frame "+out)
			failed=true
	failed=failed or not game.arrived34
	game.queue_free()
	await process_frame
	print("VERGE34 finish ",not failed)
	quit(int(failed))
