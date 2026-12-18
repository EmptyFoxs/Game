extends SceneTree

func _initialize():
	OS.set_environment("ECHO_QA","1")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://smoke.cfg"))
	call_deferred("run")

func frame(label: String, dims: Vector2i) -> bool:
	root.size = dims
	for i in 5:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	if not img or img.is_empty() or img.get_size() != dims:
		push_error("No valid frame for " + label)
		return false
	var output_dir := OS.get_environment("ECHO_PREVIEWS")
	if output_dir.is_empty(): output_dir = "user://"
	if img.save_png(output_dir.path_join(label + ".png")) != OK: return false
	print(label, " ", img.get_size())
	return true

func run():
	if DisplayServer.get_name() == "headless" or RenderingServer.get_video_adapter_name() == "":
		push_error("Needs a display and GPU or software OpenGL")
		quit(2)
		return
	root.size = Vector2i(1280, 720)
	var game = load("res://world.tscn").instantiate()
	root.add_child(game)
	if not await frame("title", Vector2i(1280,720)):
		quit(1)
		return
	game.command("new")
	if not await frame("game", Vector2i(1280,720)):
		quit(1)
		return
	game.spawn_stage(1)
	game.hero.position.z=2.55
	game.foes[0].node.position.z=1.4
	game.camera_target=game.hero.position
	game.update_camera(1.0)
	game.target=game.foes[0]
	for i in 4:game.step(1./30)
	if not await frame("bridge", Vector2i(1600,720)):
		quit(1)
		return
	game.spawn_stage(3)
	game.hero.position.z=-12.3
	for i in 28:game.step(1./30)
	game.camera_target=game.hero.position
	game.update_camera(1.0)
	if not await frame("boss", Vector2i(1600,720)):
		quit(1)
		return
	game.command("pause")
	if not await frame("pause", Vector2i(1280,720)):
		quit(1)
		return
	quit(0)
