extends SceneTree
# Set DRUMIR_QA_27 to an empty scratch directory. Run name27.gd in
# drumir-0.27.0 first, then this script in 0.28 with the same directory.
var failures:=[]
var checks:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	run.call_deferred()

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures.append(label)
		push_error(label)

func run():
	var folder:=OS.get_environment("DRUMIR_QA_27")
	if folder.is_empty():quit(2);return
	for guard in [false,true]:
		var source:=folder.path_join("case%d.cfg"%int(guard))
		var cfg:=ConfigFile.new()
		if cfg.load(source)!=OK:quit(3);return
		check(not cfg.has_section_key("explore","light28"),"old source")
		var path:="user://upgrade-%d.cfg"%Time.get_ticks_usec()
		check(cfg.save(path)==OK,"working copy")
		for load_again in [false,true]:
			var g=load("res://world.tscn").instantiate()
			g.save_path=path
			root.add_child(g)
			g.set_process(false)
			g.set_physics_process(false)
			g.sound.set_enabled(false)
			await process_frame
			check(g.has_save and g.page=="title","continue offered")
			g.command("continue")
			var w=g.wild
			check(g.build.hero_name==("Рассвет" if guard else "Сумрак"),"hero")
			check(g.quality==(3 if guard else 0) and g.display16.shadow_mode==int(guard) and g.muted!=guard,"settings")
			check(g.trail.name27.signed_name and g.trail.name27.proof==127,"signature")
			check(g.trail.name27.heard==(4 if guard else 0) and g.trail.name27.charter==(1 if guard else 3),"council")
			check(g.trail.ford.guard==int(guard) and g.trail.house.owner==(3 if guard else 0),"ford and families")
			check(w.wander.clues==0 and w.wander.result==0 and w.wander.last_meal==-1,"unplayed")
			var road=w.wander.reunion
			check(not road.ready(w.wander) and road.lit_day==0 and road.request==0 and not road.tied,"no invented lamp or visitors")
			var survey=w.wander.survey
			for i in [0,4,23,31]:
				var p:=Vector2i((w.data.pixel(w.center(i))/16.).floor())
				check(w.visited(i)==(i!=31) and survey.has_cell(p.x,p.y)==w.visited(i),"fog %d"%i)
			check(survey.enabled!=load_again,"preference")
			if not load_again:
				g.watch.streets.tick(g.watch,.1)
				check(g.in_city and g.watch.streets.root.has_node("CharterWitness")==guard,"street cast")
				g.command("world_open")
				check(w.active,"can leave")
				g.command("world_map")
				g.command("wander28_open")
				g.command("wander28_mist")
				check(not survey.enabled,"toggle")
				g.save_game()
				check(cfg.load(path)==OK,"new save")
				var copy=g.profiles.transfer.decode(g.profiles.transfer.encode(cfg))
				check(copy!=null and copy.save(path)==OK,"new transfer")
			else:check(w.active,"return to world")
			g.queue_free()
			await process_frame
			await process_frame
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("UPGRADE27_28 ",checks," checks, failures ",failures)
	quit(int(not failures.is_empty()))
