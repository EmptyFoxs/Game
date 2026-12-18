extends SceneTree

var game
var failed := false

func _initialize():
	OS.set_environment("ECHO_QA","1")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://smoke.cfg"))
	call_deferred("test")

func touch(id:int,where:Vector2,down:bool):
	var event=InputEventScreenTouch.new()
	event.index=id
	event.position=where
	event.pressed=down
	game.hud._input(event)

func check(value:bool,label:String):
	if not value:
		failed=true
		push_error(label)

func frames():
	for i in 4:await process_frame

func press_button(cmd:String):
	var h=game.hud
	check(h.zones.has(cmd),cmd)
	if h.zones.has(cmd):
		var center:Vector2=h.zones[cmd].get_center()
		check(Rect2(Vector2.ZERO,h.size).has_point(center),cmd+" inside viewport")
		touch(0,center,true)
		touch(0,center,false)
	await frames()

func test():
	game=load("res://world.tscn").instantiate()
	root.add_child(game)
	for dims in [Vector2i(2400,1080),Vector2i(1280,720),Vector2i(1024,768)]:
		root.size=dims
		game.command("title")
		await frames()
		var h=game.hud
		print("Viewport ",dims," logical HUD ",h.size)
		await press_button("new")
		check(game.page=="","Game start")
		var stick=Vector2(220,h.size.y-157)
		var attack=h.size-h.OFFSETS[0]
		touch(0,stick,true)
		touch(1,attack,true)
		await frames()
		check(game.move_dir.length()>.3 and game.attack_held,"Two finger move and attack")
		touch(1,attack,false)
		check(game.move_dir.length()>.3 and not game.attack_held,"Release one finger")
		touch(0,stick,false)
		await press_button("pause")
		check(paused,"Pause")
		await press_button("help")
		check(game.page=="help","Help")
		await press_button("pause")
		await press_button("resume")
		check(not paused and game.page=="","Resume")
		root.size=Vector2i(dims.y,dims.x)
		await frames()
		check(paused,"Portrait pause")
	paused=false
	game.queue_free()
	await create_timer(.3).timeout
	quit(1 if failed else 0)
