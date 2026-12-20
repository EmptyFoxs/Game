extends SceneTree
var g
func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("start")
func start():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://route_qa.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	await process_frame
	g.draft.preset()
	g.command("enter")
	g.command("world_open")
	var w=g.wild
	var failures:=[]
	var elapsed:=0
	var seacount:=0
	for i in [4,9,14,13,12,15,16,6,11,17,19,18,2,5,8,10,20,3,7,1,0]:
		var goal:Vector2=w.center(i)
		w.navigate(goal)
		for f in 18000:
			g.invulnerable=10. # isolate route planning from combat
			g.step(1./30.)
			elapsed+=1
			if w.sail():seacount+=1
			if f%96==0:
				g.update_camera(1.)
				await process_frame
			if w.travel_target==null:break
		if w.pos().distance_to(goal)>1. or not w.known.has(i):
			failures.append(i)
			print("FAIL ",i," ",w.pos()," -> ",goal," ",g.notice," status=",g.state," terrain=",w.sail())
			break
		else:print("reached ",i,"  ",w.pos()," boat ",seacount," nodes ",get_node_count())
		await process_frame
	print("RESULT: ",w.known.size()," discoveries, failures ",failures," seconds ",elapsed/30," at sea ",seacount/30)
	g.queue_free()
	await process_frame
	quit(0 if failures.is_empty() and seacount>0 else 1)
