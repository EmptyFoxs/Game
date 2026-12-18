extends SceneTree

const WIDE = Vector2i(1560,720)
var failed := false

func _initialize():
	OS.set_environment("ECHO_QA","1")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://smoke.cfg"))
	call_deferred("run")

func frame(label:String, dims:=WIDE):
	root.size=dims
	for i in 4:await process_frame
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	if not img or img.is_empty() or img.get_size()!=dims:
		push_error("No valid frame for "+label)
		failed=true
		return
	var out:=OS.get_environment("ECHO_PREVIEWS")
	if out.is_empty():out="user://"
	if img.save_png(out.path_join(label+".png"))!=OK:failed=true
	print("Frame ",label," ",img.get_size())

func run():
	var driver:=RenderingServer.get_current_rendering_driver_name()
	var method:=RenderingServer.get_current_rendering_method()
	var gpu:=RenderingServer.get_video_adapter_name()
	print("Render check ",method," / ",driver," / ",gpu)
	if DisplayServer.get_name()=="headless" or driver!="vulkan" or method!="mobile" or gpu.is_empty() or RenderingServer.get_rendering_device()==null:
		push_error("Vulkan Mobile was not initialized")
		quit(2)
		return
	root.size=WIDE
	var game=load("res://world.tscn").instantiate()
	root.add_child(game)
	game.sound.set_enabled(false)
	await frame("hero")
	game.hud.creator.press("next")
	game.hud.creator.press("preset")
	await frame("attributes",Vector2i(1280,720))
	game.hud.creator.press("next")
	game.hud.creator.press("dye1")
	await frame("identity")
	game.hud.creator.press("enter")
	await frame("court")
	game.command("meet")
	for i in 60:
		if game.page=="oath":break
		game.step(1./30)
	if game.page!="oath":
		push_error("Could not talk to the keeper")
		quit(3)
		return
	game.command("accept")
	game.spawn_stage(1)
	game.hero.position.z=2.55
	game.foes[0].node.position.z=1.4
	game.camera_target=game.hero.position
	game.update_camera(1.)
	game.target=game.foes[1]
	for i in 6:game.step(1./30)
	await frame("bridge")
	game.spawn_stage(3)
	game.hero.position.z=-12.3
	for i in 26:game.step(1./30)
	game.camera_target=game.hero.position
	game.update_camera(1.)
	await frame("boss")
	game.command("pause")
	await frame("pause",Vector2i(1280,720))
	game.command("title")
	await frame("title",Vector2i(1280,720))
	game.sound.set_enabled(false)
	game.queue_free()
	for i in 9:await process_frame
	quit(1 if failed else 0)
