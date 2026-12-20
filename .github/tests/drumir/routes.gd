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
	var sea_legs:=0
	var classic:=[4,9,32,30,14,13,29,12,15,16,27,6,11,17,19,34,18,2,5,8,10,20,35,3,31,7,33,1,28,0]
	var voyage:=[21,26,24,22,23,25,0]
	var shore_checks:=0
	for i in classic+voyage:
		var before:=seacount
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
		if w.data.port(i) and seacount>before:sea_legs+=1
		if w.pos().distance_to(goal)>1. or not w.known.has(i) or w.sail():
			failures.append(i)
			print("FAIL ",i," ",w.pos()," -> ",goal," ",g.notice," status=",g.state," terrain=",w.sail())
			break
		else:print("reached ",i,"  ",w.pos()," boat ",seacount," nodes ",get_node_count())
		await process_frame
		if w.data.port(i):
			var den:Vector2=w.packs.lair(i)
			for destination in [goal+Vector2(-39,4.85),goal+Vector2(0,-7),den]:
				w.enter(goal+w.START)
				w.navigate(destination)
				var embarked:=false
				var attacked:=false
				for f in 480:
					g.invulnerable=10.
					g.step(1./30.)
					if w.sail():embarked=true
					if w.danger():attacked=true
					if w.travel_target==null:break
				if w.pos().distance_to(destination)>1. or embarked or attacked!=(destination==den):
					failures.append("harbour %d to %s"%[i,str(destination)])
				shore_checks+=1
				await process_frame
			w.enter(goal)
			await process_frame
	if shore_checks!=18:failures.append("Missing harbour, beacon or lair test")
	if w.count()!=36 or w.known.size()!=w.count() or sea_legs!=6 or w.pos().distance_to(w.center(0))>1.:
		failures.append("Incomplete island circuit or missing return to town")
	print("RESULT: ",w.known.size()," discoveries, island crossings ",sea_legs,", shore routes ",shore_checks,", failures ",failures," seconds ",elapsed/30," at sea ",seacount/30)
	g.queue_free()
	await process_frame
	quit(0 if failures.is_empty() and seacount>0 else 1)
