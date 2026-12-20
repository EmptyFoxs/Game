extends SceneTree

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("start")

func start():
	var g=load("res://world.tscn").instantiate()
	g.save_path="user://camera_test.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	await process_frame
	var failures:=0
	var checks:=0
	for size in [Vector2i(1024,768),Vector2i(1280,720),Vector2i(2400,1080),Vector2i(2160,1080)]:
		root.size=size
		await process_frame
		var width:float=g.get_viewport().get_visible_rect().size.x
		var edge:float=g.hud.creator.panel_center(width)-g.hud.creator.panel_width(width)*.5-38.
		for j in 3:
			for race in 3:
				g.draft.job=j
				g.draft.race=race
				g.preview_build()
				for n in 72:
					g.preview_yaw=n*TAU/72.
					g.turn_preview(0)
					g.hero.pose(.03,"idle",0)
					g.update_portrait()
					var tip:Vector2=g.camera.unproject_position(g.hero.blade_points()[1])
					checks+=1
					if tip.x<18. or tip.x>edge-18. or tip.y<72. or tip.y>g.get_viewport().get_visible_rect().size.y-95.:
						if failures<4:push_error("Clipped weapon %s %d %d %s"%[size,j,race,tip])
						failures+=1
	print("PORTRAIT ",checks," checks, ",failures," failures")
	g.queue_free()
	await process_frame
	quit(1 if failures else 0)
