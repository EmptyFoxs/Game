extends SceneTree

var failures:=0

func check(ok:bool,label:String):
	if not ok:
		failures+=1
		push_error(label)

func _initialize():run.call_deferred()

func run():
	var game=load("res://preview34/bridge.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.sound.set_enabled(false)
	await process_frame
	game.command("squad34")
	game.command("look34")
	game.command("walk34")
	check(game.walking34 and game.page=="" and game.foes.is_empty(),"quiet valley")
	var actor=game.hero
	var path:=0.
	for trip in 2:
		var origin:Vector3=actor.position
		for i in 1300:
			if i%210==0:game.command("lens34")
			if trip==0 and i==120:
				game.move_dir=Vector2.LEFT*.6
				game.step(1./60.)
				check(not game.guided34 and game.destination==null,"manual takeover")
				game.move_dir=Vector2.ZERO
				game.command("pace34")
			game.step(1./60.)
			game.update_camera(1./60.)
			var dist:float=actor.position.distance_to(origin)
			if dist>.22 or not game.in_bounds(game.xz(actor.position),.345):
				check(false,"bank or step %d"%i)
				break
			path+=dist
			origin=actor.position
			if game.arrived34:break
		check(game.arrived34 and game.hero==actor and actor.position.z*(-1. if trip==0 else 1.)>14.,"landmark %d"%trip)
		print("VALLEY34 trip=",trip," metres=",path," position=",actor.position)
		if trip==0:
			game.command("sky34")
			game.command("pace34")
	check(path>=69.,"round trip")
	game.command("pause")
	check(not game.walking34 and game.foes.size()==4 and game.page=="bridge34","return to formation")
	game.command("fight34")
	game.step(1./60.)
	check(game.page=="" and is_equal_approx(game.zoom_to,1.) and game.foes[0].node.visible,"restored duel camera")
	game.queue_free()
	await process_frame
	print("VALLEY34 DONE ",failures)
	quit(int(failures!=0))
