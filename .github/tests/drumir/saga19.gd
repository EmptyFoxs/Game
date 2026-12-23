extends SceneTree

var checks:=0
var failures:=0
var g
var s
var l

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failures+=1
		if failures<=15:printerr("FAIL saga19 ",s.current()," ",what)

func setup(i:int,side:int):
	g.panel("")
	s.fresh()
	for n in i:
		s.answers.append(side if s.scene(n)[0]=="vow" else -1)
		if s.DEEDS.has(n):s.deeds[n]=side
	s._prepare()
	s.paid=i
	s.active=true
	s.view="chapter"

func resume():
	var cfg:=ConfigFile.new()
	s.write(cfg)
	var before:Array=[s.current(),s.oath,s.count,s.goal(),s.state,s.passed,s.tracing,s.ready(),s.deeds.duplicate(),s.used_paths.duplicate()]
	s.read_save(cfg)
	check([s.current(),s.oath,s.count,s.goal(),s.state,s.passed,s.tracing,s.ready(),s.deeds,s.used_paths]==before,"restore")
	s.view="chapter"

func board_suite():
	var trials=s.trials
	var board=trials.ordeal
	for v in 9:
		for seed in 56:
			var e:=["ordeal",v*30,seed]
			var state:int=trials.initial(e)
			for k in 12:
				var suggested:int=trials.hint(e,state)
				check(suggested>=0 and suggested<board.labels(e,state).size(),"hint")
				if suggested<0:break
				check(board.display(e,state).size()==2,"readout")
				check(board.move(e,state,-1)==-1 and board.move(e,state,99)==-1,"guard")
				check(trials.restored(e,state)==state,"legal turn")
				state=board.move(e,state,suggested)
				if state==board.WON:break
			check(state==board.WON,"solvable")
			check(trials.restored(e,99999)==trials.initial(e),"invalid state")

func legacy_suite():
	for i in [14,42]:
		setup(i,1)
		var cfg:=ConfigFile.new()
		s.write(cfg)
		cfg.set_value("saga","edition",10)
		var scene:Array=s.scene(i)
		var before:int=s.trials.initial(scene)
		var move:int=s.trials.hint(scene,before)
		var mid:int=s.trials.sail(before,move) if i==42 else before^s.trials.CROSS[move]
		cfg.set_value("saga","state",mid)
		cfg.set_value("saga","count",1)
		cfg.set_value("saga","deeds",{})
		cfg.set_value("saga","paths",{i:1,-1:0,1:91})
		s.read_save(cfg)
		check(s.ready() and s.encounter()==scene and s.state==mid,"0.18 active puzzle")
		check(s.used_paths.is_empty() and s.deeds.is_empty(),"no invented choices")
		resume()
		check(s.encounter()==scene,"legacy checkpoint retained")
		for _k in 12:
			if s.receipt:break
			s.command("saga_pick"+str(s.trials.hint(s.encounter(),s.state)))
		check(s.receipt and s.answers[i]==-1,"legacy receipt")

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://saga19_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	s=g.saga
	l=g.locals
	board_suite()
	legacy_suite()
	var notes:={}
	var encounters:=0
	check(s.NOTES.size()==s.TOTAL,"letters")
	for i in s.TOTAL:
		setup(i,0)
		if s.encounter()[0]=="ordeal":encounters+=1
		check(not notes.has(s.NOTES[i]) and s.NOTES[i].length()>=20,"unique letter")
		notes[s.NOTES[i]]=true
		if s.DEEDS.has(i):
			check(s.scene(i)[0]!="vow","deed preserves answer")
			for side in 2:
				s.count=s.needed()
				for _k in 14:
					var e:Array=s.encounter()
					if e[0]=="deed":break
					s.command("saga_pick"+str(0 if e[0]=="read" else s.trials.hint(e,s.state)))
				resume()
				check(s.passed and s.encounter()[0]=="deed","deed at checkpoint")
				s.command("saga_pick"+str(side))
				check(s.receipt and s.deeds.get(i,-1)==side,"sealed deed")
				setup(i,0)
	for i in s.PATHS:
		var options:=[]
		for side in 2:
			setup(i,side)
			var original:Array=s.goal()
			check(s.promise(i)==side and abs(s.PATHS[i][0])<i,"prior decision")
			# Fixture enters the relevant city district, then walks through the
			# same doors and manual interactions as a real player.
			s.command("saga_oath")
			check(s.oath and s.goal()!=original and s.goal()!=s.trace_goal(i),"new physical goal")
			if not s.oath:continue
			options.append(s.goal())
			s.command("saga_trace")
			resume()
			s.command("saga_trace")
			check(s.oath and s.goal()==options.back(),"independent lead")
			l.enter(original[1],"city")
			if s.ready():
				# A prior fixture may have stopped at this exact destination.
				setup(i,side)
				s.command("saga_oath")
			check(not s.ready(),"no early credit")
			var key:String=l.saga_site()
			s.open()
			var here:Vector3=g.hero.position
			g.command("saga_go")
			check(g.hero.position==here and l.kind=="city","route only marks walk")
			for frame in 800:
				if l.trail.is_empty() or g.page!="":break
				g.step(1./30.)
			check(not s.ready() and l.near(key) and l.nearest()==key,"walk to "+key)
			g.command("nearby")
			check(s.ready(),"arrival "+key)
			if not s.ready():continue
			resume()
			for k in 16:
				if s.receipt:break
				var e:Array=s.encounter()
				if i==210 and k==0:check(e[0]==("ordeal" if side==0 else "vow"),"family path")
				var pick:int=side if e[0] in ["vow","deed"] else (0 if e[0]=="read" else s.trials.hint(e,s.state))
				s.command("saga_pick"+str(pick))
				if s.passed or k==0:resume()
			check(s.receipt and s.used_paths.get(i,-1)==side,"diary credit")
			var coins:int=g.town.data.silver
			s.command("saga_pick1")
			check(g.town.data.silver==coins,"single reward")
		check(options.size()==2 and options[0]!=options[1],"two destinations")
	print("SAGA19 ",checks," checks, ",notes.size()," letters, ",encounters," trials, ",s.DEEDS.size()," choices, ",s.PATHS.size()*2," conditional walks, failures=",failures)
	g.queue_free()
	await process_frame
	quit(int(failures!=0))
