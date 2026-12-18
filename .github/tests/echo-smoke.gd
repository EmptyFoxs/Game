extends SceneTree

func _initialize():
	OS.set_environment("ECHO_QA","1")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://smoke.cfg"))
	call_deferred("run")

var failed:=false
func check(value:bool,label:String):
	if not value:
		failed=true
		push_error(label)

func run():
	var g=load("res://world.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.command("new")
	g.command("pause")
	g.command("sound")
	check(g.muted and paused,"Mute in pause menu")
	g.command("sound")
	g.command("shadows")
	check(not g.sun.shadow_enabled,"Shadow settings")
	g.command("shadows")
	g.command("resume")
	g.action(1)
	var shooter=g.foes.back()
	shooter.node.position=g.hero.position+Vector3(0,0,-2.0)
	g.fire(shooter,Vector2.DOWN)
	for i in 30:g.step(1./60)
	check(shooter.dead and g.hp==150,"Reflected bolt")
	g.command("new")
	for i in 1800:
		g.step(1./60)
		if g.page=="dead":break
	check(g.page=="dead","Enemy damage and game over")
	g.command("retry")
	check(g.hp==150 and g.stage==0 and not paused,"Retry")
	for perk in 3:
		g.command("new")
		var prev=-1
		for i in 7200:
			if g.page=="perks":g.command("gift"+str(perk))
			if g.page!="" or g.hp<=0:break
			if g.stage!=prev:
				prev=g.stage
				print("gift=",perk," step=",i," encounter=",prev+1," health=",g.hp)
				check(g.checkpoint==g.stage,"Checkpoint")
			if g.target==null:g.target=g.nearest(100)
			if g.hp<78:g.action(4)
			if g.elapsed-g.last_hit<.65 and g.history.size()>138:g.action(3)
			for a in g.arrows:
				if not a.reflected and a.p.distance_to(g.xz(g.hero.position))<1.8:g.action(1)
			for foe in g.foes:
				if not foe.dead and foe.wind>foe.duration*.34 and foe.wind<foe.duration*.46 and foe.style!="shot":
					if foe.style=="smash":g.action(2)
					else:g.action(1)
			g.step(1./60)
			g.update_camera(1./60)
			if i%27==0:await process_frame
		print("End: ",g.page," HP=",g.hp," position=",g.hero.position," chapter seconds=",g.play_time)
		check(g.page=="victory" and g.checkpoint==3 and g.gift==perk,"Reach the victory screen")
		g.command("title")
		g.command("continue")
		check(g.stage==3 and g.foes.size()==1 and g.gift==perk,"Continue boss battle")
	g.sound.set_enabled(false)
	g.queue_free()
	for i in 20:await process_frame
	quit(1 if failed else 0)
