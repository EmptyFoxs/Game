extends SceneTree

var game
var failures:=0
var checks:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("_run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(label)

func capture(label:String):
	var folder:=OS.get_environment("CAPTURE")
	if folder.is_empty():return
	game.update_camera(1.)
	await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(folder+"/"+label+".png")==OK,label)

func _run():
	game=load("res://world.tscn").instantiate()
	game.save_path="user://climate_test.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	root.add_child(game)
	game.sound.set_enabled(false)
	game.set_process(false)
	game.set_physics_process(false)
	for action in ["next","next","enter"]:game.command(action)
	var w=game.wild
	var c=w.climate
	var sun:DirectionalLight3D=game.sun
	var original:Environment=game.camera.environment
	var initial:Basis=sun.basis
	var energy:float=sun.light_energy
	var color:Color=sun.light_color
	var mode:int=sun.sky_mode
	game.command("world_open")
	check(w.active and game.camera.environment!=original,"world lighting")
	var lamps=w.chunks[Vector2i.ZERO].root.get_node("LampGlow")
	check(not lamps.visible and not c._fall.visible,"clear morning")
	var noon:float=sun.light_energy
	await capture("day")
	w.travel_time=160.
	w.tick(1./6.)
	check(sun.light_color.b<color.b,"sunset")
	await capture("sunset")
	w.travel_time=288.
	w.tick(1./6.)
	check(lamps.visible and sun.light_energy<noon*.55 and sun.light_energy>.14,"lit streets")
	await capture("night")
	var night:Color=sun.light_color
	var cfg:=ConfigFile.new()
	w.write(cfg)
	w.travel_time=415.
	w.tick(1./6.)
	check(sun.light_color.r>night.r and sun.light_color.g>night.g,"sunrise")
	await capture("dawn")
	w.read_save(cfg)
	w.enter(w.loc,true)
	check(w.chunks[Vector2i.ZERO].root.get_node("LampGlow").visible and sun.light_color.is_equal_approx(night),"restore night")
	w.travel_time=0.
	w.enter(w.center(9)+w.START)
	check(c._fall.visible and c._rain>.45 and c._snow==0.,"marsh shower")
	await capture("rain")
	w.enter(w.center(11)+w.START)
	check(c._fall.visible and c._snow>.45 and c._rain==0.,"glacier snow")
	await capture("snow")
	game.quality=0
	w.tick(.2)
	check(c._drops.visible_instance_count==c.COUNTS[0],"low detail weather")
	w.enter(w.center(10)+w.START)
	check(not c._fall.visible,"dry canyon")
	w.travel_time=160.
	w.enter(Vector2(-420,16))
	check(w.sail(),"sea")
	await capture("sea")
	if w.count()>21:
		w.travel_time=288.
		w.enter(w.center(21)+w.START)
		check(w.chunks[w.cell(w.pos())].root.get_node("LampGlow").visible,"harbour lights")
		await capture("port")
	game.spawn_stage(0,true)
	check(game.camera.environment==original and initial.is_equal_approx(sun.basis),"restore camera and sun")
	check(is_equal_approx(sun.light_energy,energy) and sun.light_color==color and sun.sky_mode==mode,"restore lighting")
	game.queue_free()
	await process_frame
	await process_frame
	print("CLIMATE ",checks," checks, ",failures," failures")
	quit(1 if failures>0 else 0)
