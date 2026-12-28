extends SceneTree

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func run():
	var args:=OS.get_cmdline_user_args()
	if args.size()!=1 or args[0] not in ["seed","direct","transfer"]:
		quit(2)
		return
	var phase:=args[0]
	var g=load("res://world.tscn").instantiate()
	g.save_path="user://test-cross.cfg"
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	await process_frame
	var v=ProjectSettings.get_setting("application/config/version")
	var upgrade32:=OS.get_environment("DRUMIR_UPGRADE32")=="1"
	var previous:="0.31.0" if upgrade32 else "0.30.0"
	var current:="0.32.0" if upgrade32 else "0.31.0"
	var w=g.wild
	var a=w.wander
	var at=Vector2(-254.67,14.53)
	var c=g.trail.company
	if phase=="seed":
		if v!=previous:
			quit(3)
			return
		g.draft.preset()
		g.command("enter")
		g.command("world_open")
		w.enter(at)
		g.trail.index=12
		g.trail.decisions[0]=1
		g.trail.decisions[5]=1
		if upgrade32:
			g.trail.records[2]={"quest":44}
			g.trail.records[3]={"quest":47,"part":4}
			g.trail.decisions[43]=1
			g.trail.decisions[47]=1
		c.party=[1,2]
		c.requests=[0,6,4,1,3]
		c.vows.progress[1]=3
		c.vows.choices[1]=1
		c.tactics.order=2
		g.trail.speech.mode=1
		g.trail.speech.loudness=3
		g.trail.speech.speed=2
		g.display16.shadow_mode=0
		g.shadows=false
		a.pier.repair=3
		a.pier.story=2
		a.pier.found=true
		a.pier.answer=2
		a.pier.day=1
		a.pier.paid=true
		a.result=2
		g.locals.marks["bell29/rescue"]=true
		g.gear.made[0]=1
		g.gear.worn[0]=1
		g.quality=1
		g.muted=true
		g.save_game()
		var cfg=ConfigFile.new()
		assert(cfg.load(g.save_path)==OK)
		var tr=g.profiles.transfer
		var code=tr.encode(cfg)
		assert(code.begins_with("DR28."))
		FileAccess.open("user://qa-drumir.dat",FileAccess.WRITE).store_string(code)
	else:
		if v!=current:
			quit(4)
			return
		if phase=="transfer":
			var encoded=FileAccess.get_file_as_string("user://qa-drumir.dat")
			var cfg=g.profiles.transfer.decode(encoded)
			assert(cfg!=null and cfg.save(g.save_path)==OK)
		g.command("continue")
	await process_frame
	await process_frame
	print("PROFILE ",phase," ",v," ",w.pos()," ",w.sail()," ",c.party," ",c.requests," ",a.pier.answer," ",a.pier.paid," ",a.result)
	var ok=w.active and w.pos().distance_to(at)<.1 and w.sail() and c.party==[1,2] and c.requests==[0,6,4,1,3] and g.trail.choice(5)==1 and a.pier.answer==2 and a.pier.paid and a.pier.found and a.pier.repair==3 and a.result==2
	ok=ok and g.locals.marks.has("bell29/rescue") and g.gear.worn[0]==1 and g.gear.owns(0,1) and g.quality==1 and g.muted
	if phase!="seed":
		ok=ok and c.vows.progress[1]==3 and c.vows.choices[1]==1 and c.tactics.order==2
		ok=ok and g.trail.speech.mode==1 and g.trail.speech.loudness==3 and g.trail.speech.speed==2 and not g.shadows
		ok=ok and g.lands21.workers.is_empty() and g.lands21.cells.is_empty()
	if upgrade32 and phase!="seed":
		var t=g.trail
		ok=ok and t.progress(2)==4 and t.choice(43)==1 and t.choice(47)==1
		ok=ok and t.forge32.outcome==-1 and t.frost32.outcome==-1 and not t.frost32.pending
		t.restore(3)
		ok=ok and t.index==47 and t.step==4 and t.resolve_stage()=="ward"
	g.queue_free()
	await process_frame
	quit(int(not ok))
