extends SceneTree

const SPECIAL_PROMISES:=[180,194,204,210,212,220,222,228,239,245,246,253,260,264,267,269]

var checks:=0
var taps:=0
var rooms:=0
var completed:=0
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
		if failures<=30:printerr("FAIL saga19 ",s.current()," ",what)

func setup(i:int,side:int):
	g.panel("")
	s.fresh()
	for n in i:
		s.answers.append(side if s.scene(n)[0]=="vow" else -1)
		if s.DEEDS.has(n):s.deeds[n]=side
	# Keep the same history a real post-Chronos hero carries on load.
	if i>150:s.witness.history[s.witness.Chrono.KEY]=[20,"dungeon",s.answers[150]]
	s._prepare()
	s.paid=i
	s.active=true
	s.view="chapter"

func resume():
	var cfg:=ConfigFile.new()
	s.write(cfg)
	var history:Dictionary=s.witness.history.duplicate(true)
	var progress:Dictionary=s.witness.progress.duplicate()
	var before:Array=[s.current(),s.oath,s.count,s.goal(),s.state,s.passed,s.tracing,s.ready(),s.deeds.duplicate(),s.used_paths.duplicate()]
	s.read_save(cfg)
	check(s.witness.history==history,"witness lost after restore "+str(history)+" -> "+str(s.witness.history))
	check(s.witness.progress==progress,"station progress after restore")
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

# DEV53 assigned the same number to the alternative oath and the sketch.
func sketch_suite():
	var k:int=s.witness.Breach114.RECORD
	var oath:=4*114+2
	check(k!=oath,"separate sketch and oath")
	for side in 2:
		setup(114,side)
		var cfg:=ConfigFile.new()
		s.write(cfg)
		var sketch:=[0,"dungeon",side]
		var room:=[0,"house" if side else "inn",1-side]
		for old in [sketch,room]:
			cfg.set_value("saga","ledger34",{oath:old})
			s.read_save(cfg)
			var id:=k if old==sketch else oath
			check(s.witness.history=={id:old},"preserve DEV53 site "+str(old))
			check(cfg.get_value("saga","ledger34")=={oath:old},"original remains intact")
			resume()
		var newer:=[0,"dungeon",1-side]
		for entries in [{oath:sketch,k:newer},{k:newer,oath:sketch}]:
			cfg.set_value("saga","ledger34",entries)
			s.read_save(cfg)
			check(s.witness.history=={k:newer},"new sketch takes precedence")
		cfg.set_value("saga","ledger34",{oath:room,k:sketch})
		s.read_save(cfg)
		check(s.witness.history=={oath:room,k:sketch},"independent evidence")
		resume()
		cfg.set_value("saga","ledger34",{oath:[0,"forge",side],k:[0,"house",side]})
		s.read_save(cfg)
		check(s.witness.history.is_empty(),"reject wrong venues")

func tap(key:String):
	for frame in 2:await process_frame
	check(g.hud.zones.has(key),"button "+key+" on "+g.page)
	if not g.hud.zones.has(key):return
	var box:Rect2=g.hud.zones[key]
	check(Rect2(Vector2.ZERO,g.hud.size).encloses(box),"offscreen "+key)
	for down in [true,false]:
		var event:=InputEventScreenTouch.new()
		event.index=2
		event.position=box.get_center()
		event.pressed=down
		g.hud._input(event)
	taps+=1
	await process_frame

func walk_to(key:String):
	s.open()
	var here:Vector3=g.hero.position
	var district:int=l.region
	var room:String=l.kind
	await tap("saga_go")
	check(g.hero.position==here and l.kind==room and l.active and l.region==district,"route only marks walk "+key)
	for frame in 800:
		if l.trail.is_empty() or g.page!="":break
		var before:Vector2=l._pos()
		g.step(1./30.)
		check(l._pos().distance_to(before)<.6 and not s.ready(),"walk step "+key)
	# A citizen can move away from the spot marked when the walk began.
	if key in ["citizen1","citizen2","guard1","guard2"] and l.nearest()!=key:
		steer(l.sites[key].pos)
	check(not s.ready() and l.near(key) and l.nearest()==key,"walk to "+key+" near "+l.nearest())

func approach(key:String):
	await walk_to(key)
	await tap("nearby")

# The door only opens the room. Work at its actual station before reporting.
func evidence(room:String):
	rooms+=1
	var marker:String=s.witness.SITE
	check(l.kind==room and l.saga_site()==marker and not s.ready(),"room "+room)
	if not l.sites.has(marker):return
	await approach(marker)
	check(g.page=="saga" and s.witness.here(s) and not s.ready(),"inspect "+room)
	if not s.witness.here(s):return
	var seed:int=s.witness.seed_for(s)
	var cmds:=station_steps(room,seed,s.promise(s.current()))
	for n in cmds.size():
		check(not s.ready() and s.oath and s.paid==s.current(),"premature credit "+room)
		await tap("saga_sign_"+cmds[n])
		if n==0:resume()
	check(s.witness.history.has(s.witness.key(s)),"witness ledger "+room)

func station_steps(room:String,seed:int,side:int)->Array:
	match s.current():
		75:return ["rim","turn" if side else "fold","fasten"]
		100:return ["soot","clean"]
		135:return ["pull135" if side else "push135","push135","engage135"]
	var cmds:=[]
	match room:
		"market":
			for weight in [1,2,4]:
				if weight&(2+seed%6):cmds.append(str(weight))
			cmds.append("test")
		"cellar":
			for tick in 2+seed%9:cmds.append("right")
			cmds.append("chalk")
		"house":
			for turn in 1+seed%3:cmds.append("turn")
			cmds.append("open")
		"castle":cmds=["steam","wax",str((seed+1)%3)]
		"inn":cmds=["listen","yard" if seed%2==0 else "kitchen"]
		"temple":
			for note in 4:cmds.append(str(s.witness.tune(seed,note)))
		"forge":
			var heat:=3+seed%4
			for swing in ceili(heat/2.):cmds.append("bellows")
			if heat%2:cmds.append("douse")
			cmds.append("strike")
		_:check(false,"unsupported station "+room)
	return cmds

# Work at the marker with the virtual stick. Timed actions only advance
# through physics and use the same nearby button as the walking routes.
func frame_inside():
	var before:Vector2=l._pos()
	g.step(1./60.)
	g.update_camera(1./60.)
	check(l._pos().distance_to(before)<.49 and not s.ready(),"manual step")

func steer(to:Vector2):
	var stick:=InputEventScreenTouch.new()
	var drag:=InputEventScreenDrag.new()
	stick.position=Vector2(159,g.hud.size.y-157)
	stick.index=3
	drag.index=3
	stick.pressed=true
	g.hud._input(stick)
	check(g.hud.stick_id==3,"capture stick")
	for frame in 150:
		var aim:Vector2=to-l._pos()
		if aim.length()<.14:break
		var point:Vector3=g.hero.position+Vector3(aim.x,0.,aim.y)
		drag.position=stick.position+g.camera.unproject_position(g.hero.position).direction_to(g.camera.unproject_position(point))*72.
		g.hud._input(drag)
		frame_inside()
	stick.pressed=false
	g.hud._input(stick)
	for j in 5:frame_inside()
	check(g.hud.stick_id!=3 and to.distance_to(l._pos())<.2,"steer "+str([to,l._pos(),l.kind]))

func act_at(a:Dictionary,cue:String="open"):
	for frame in 360:
		if cue=="" or a.get(cue,false):break
		frame_inside()
	check(cue=="" or a.get(cue,false),"wait for "+cue+" at "+a.key)
	check(not s.ready() and s.oath and s.paid==s.current() and l.nearest()==a.key,"action at "+a.key)
	await tap("nearby")

func visit(key:String):
	check(l.saga_site()==key and l.sites.has(key) and not s.ready(),"next station "+key+" from "+l.saga_site())
	await approach(key)

# The later promises have their own stations. The first touch starts
# the job. A second action may need a different position or a timed cue.
func room_work(i:int,side:int,a:Dictionary):
	var p:Vector2=a.pos
	var w=s.witness
	match i:
		210:
			if side:
				await visit(w.Vow210.SITES[3])
				await visit(w.Vow210.SITES[4])
			else:
				steer(p+w.Vow210.LIGHT_SPOT)
				await act_at(a)
		222:
			if side:
				for mark in w.Vow222.MARKS:
					steer(p+mark)
					await act_at(a)
			else:await act_at(a)
		228:
			if side:
				for basin in [w.Vow228.HEAT,w.Vow228.COOL]:
					steer(p+basin)
					await act_at(a)
			else:
				for letter in w.Vow228.TYPE:
					steer(p+letter)
					await act_at(a,"")
		239:
			var job=w.Vow239
			if side:
				steer(p+job.RIGHT)
				steer(p+job.LEFT)
				await act_at(a)
				steer(p+job.KNOT)
				# Pull up to the bench, with the hook still in reach.
				steer(p+job.PULL*.8)
				await act_at(a)
			else:
				for bell in [job.LEFT,job.RIGHT]:
					steer(p+bell)
					await act_at(a)
		245:
			var marks:Array=w.Vow245.NOTCHES
			steer(p+marks[0])
			steer(p+marks[2])
			await act_at(a)
			if side:
				for j in [1,0,1]:steer(p+marks[j])
			else:steer(p)
			await act_at(a)

# From 246 the keeper also receives the result. Check both durable
# stages, without saving intermediate motion as a completed action.
func keeper(i:int,side:int,a:Dictionary):
	var p:Vector2=a.pos
	var w=s.witness
	var k:int=w.key(s)
	check(w.progress.get(k)==1+2*side,"first inspection "+a.key)
	match i:
		246:steer(p if side else p+Vector2.RIGHT*.62)
		253:
			if side:
				for point in w.Vow253.RIM:steer(p+point*.56)
			else:
				steer(p+Vector2.LEFT*.56)
				for frame in 185:
					if a.step:break
					frame_inside()
				check(a.step==1,"first swing")
				steer(p+Vector2.RIGHT*.56)
		260:
			if side:steer(p+Vector2.LEFT*.56)
			else:
				for plate in w.Letter260.PLATES:steer(p+plate)
		264:
			var start:=Vector2(-.45,-.45) if side else Vector2.DOWN*.56
			for point in [start,Vector2.ZERO,-start]:steer(p+point)
		267:steer(p if side else p+Vector2.UP*.54)
		269:
			if side:steer(p+Vector2.LEFT*.59)
			else:
				for eye in w.Cord269.CROSS:steer(p+eye)
	await act_at(a,"ready")
	resume()
	check(w.progress.get(k)==2+2*side and not s.ready(),"second inspection "+a.key)
	match i:
		246:steer(p+Vector2.RIGHT*1.02 if side else p)
		253:steer(p+w.Vow253.FOCUS if side else p)
		260:
			if side:
				steer(p+Vector2.RIGHT*.56)
				for frame in 145:
					if a.step:break
					frame_inside()
				check(a.step==1,"second sentry")
			steer(p)
		264:
			if side:
				steer(p+Vector2.LEFT*.56)
				for frame in 95:frame_inside()
				steer(p)
			else:steer(p+Vector2.RIGHT*.56)
		267:
			if side:
				steer(p+Vector2.RIGHT*.53)
				await act_at(a,"ready")
				check(a.step!=0 and not s.ready(),"first reply")
				steer(p+Vector2.LEFT*.53)
			else:
				for point in [Vector2.DOWN,Vector2.ZERO,Vector2.UP]:steer(p+point*.54)
		269:
			steer(p+Vector2.DOWN*.59)
			if side:
				for frame in 100:
					if a.age<=.04:break
					frame_inside()
				steer(p+Vector2.RIGHT*.58)
			else:
				for frame in 61:frame_inside()
				steer(p+Vector2.UP*.59)
	await act_at(a,"ready")

func square_work(i:int,side:int):
	var w=s.witness
	if i==180:
		for key in (["guard2","landmark"] if side else ["guard1","citizen1"]):await visit(key)
		return
	if i==194 and not side:await visit("citizen2")
	if i==220 and side:
		var stone:Dictionary=l.sites[w.Vow220.SITES[2]]
		for angle in w.Vow220.ANGLES:
			steer(stone.pos+angle)
			await act_at(stone,"aligned")
	var key:String=l.saga_site()
	check(l.kind=="city" and l.sites.has(key) and not s.ready(),"return to square "+key)
	if not l.sites.has(key):return
	await walk_to(key)
	var a:Dictionary=l.sites[key]
	var p:Vector2=a.pos
	if i==220 and not side:
		for bowl in w.Vow220.PLACES:
			steer(p+bowl)
			await act_at(a,"")
		return
	await tap("nearby")
	match i:
		194:await act_at(a,"aligned")
		204:
			if not side:
				for point in w.Oath204.TURN:steer(p+point)
			await act_at(a)
		210:
			if side:
				check(a.knocks==1 and not s.ready(),"first knock")
				await act_at(a,"")
				await act_at(a)
		212:
			steer(p)
			if side:
				steer(p+Vector2.LEFT*.8)
				steer(p+Vector2.RIGHT*.8)
			await act_at(a)

# Two doors serve more than one job. Swap the active order inside,
# then verify that the guide selects a different object in that room.
func shared_room(i:int,marker:String):
	var w=s.witness
	var other:String=w.Gear264.SITES[1] if i==264 else w.Window269.SITES[0]
	var expected:String=w.Gear264.SITES[2] if i==264 else w.Cord269.SITES[0]
	var here:Vector2=l._pos()
	check(marker==expected and not l.sites.has(other),"promise station "+marker)
	s.open()
	await tap("saga_trace" if i==264 else "saga_fight")
	check(l.saga_site()==other and l.sites.has(other) and not l.sites.has(marker) and not s.ready(),"independent station "+other)
	await tap("saga_trace" if i==264 else "saga_oath")
	check(s.oath and not s.tracing and l.saga_site()==marker and l._pos()==here and not s.ready(),"return to promise in place")

func special_promise(i:int,side:int,key:String):
	var w=s.witness
	var k:int=w.key(s)
	if s.goal()[0]=="room":
		rooms+=1
		var marker:String=l.saga_site()
		check(l.kind==key and key==s.detail() and l.sites.has(marker) and not s.ready(),"room "+key)
		if not l.sites.has(marker):return
		if (i==264 and side==1) or (i==269 and side==0):await shared_room(i,marker)
		await visit(marker)
		check(w.progress.has(k) and not s.ready(),"start work at "+marker)
		resume()
		if i>=246:await keeper(i,side,l.sites[marker])
		else:
			await room_work(i,side,l.sites[marker])
			check(l.saga_site()=="exit" and not s.ready(),"take evidence outside")
			await visit("exit")
	else:
		check(w.progress.has(k) and not s.ready(),"start work at "+key)
		resume()
	if i<246:await square_work(i,side)
	check(w.history.get(k)==[l.region,l.kind,side] and not w.history.has(i*4),"promise ledger "+str(k))
	check(s.oath and not s.main_count and s.encounter()[0]=="read" and g.page=="saga","report promise")

func run():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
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
	sketch_suite()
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
	var custom:=0
	for i in s.PATHS:
		var options:=[]
		for side in 2:
			# Do not start on top of a station left by the previous fixture.
			l.unload()
			setup(i,side)
			var original:Array=s.goal()
			var wallet:int=g.town.data.silver
			check(s.promise(i)==side and abs(s.PATHS[i][0])<i,"prior decision")
			# Fixture enters the relevant city district, then walks through the
			# same doors and manual interactions as a real player.
			s.open()
			await tap("saga_oath")
			if i==264 and side==1:
				check(s.oath and s.goal()!=original and s.goal()==s.trace_goal(i) and s.detail()=="castle","inventory and comb share a door")
			elif i==269 and side==0:
				check(s.oath and s.goal()==original and s.goal()!=s.trace_goal(i) and s.detail()=="house","prism and cord share a door")
			else:check(s.oath and s.goal()!=original and s.goal()!=s.trace_goal(i),"new physical goal")
			if not s.oath:continue
			options.append(s.goal())
			await tap("saga_trace")
			check(s.tracing and s.goal()==s.trace_goal(i),"follow the lead")
			resume()
			await tap("saga_trace")
			check(s.oath and s.goal()==options.back(),"independent lead")
			l.enter(original[1],"city")
			check(l.active and l.kind=="city" and l.region==original[1],"start in expected district")
			if s.ready():
				# A prior fixture may have stopped at this exact destination.
				setup(i,side)
				s.open()
				await tap("saga_oath")
			check(not s.ready(),"no early credit")
			var key:String=l.saga_site()
			if i==78 and side==1 and s.plaza.here(s):
				# The gate can already be within reach of the stone.
				s.open()
			else:await approach(key)
			if i in SPECIAL_PROMISES:
				await special_promise(i,side,key)
			elif key==s.witness.Pledge100.GUIDE:
				check(s.witness.Pledge100.near(s) and not s.ready(),"guide before examining cable")
				await tap("saga_sign_pulse")
				resume()
				check(not s.ready(),"cable does not decide the oath")
				await tap("saga_sign_stone")
				check(s.witness.Pledge100.record(s)==side,"guide response")
			elif i==78 and side==1:
				check(not s.ready() and s.plaza.here(s),"rhyme requires both clues")
				if g.page=="district":await tap("guide_saga")
				await tap("saga_plaza_chalk")
				resume()
				await tap("saga_plaza_echo")
				await tap("saga_plaza_bridge")
			elif i>=17 and s.goal()[0]=="room":
				await evidence(key)
			check(s.ready() and s.paid==i and g.town.data.silver==wallet,"arrival without payment "+key)
			if not s.ready():continue
			resume()
			for k in 16:
				if s.receipt:break
				var e:Array=s.encounter()
				if i==210 and k==0:check(e[0]=="read" and s.witness.Vow210.result(s)==side,"family path")
				var pick:int=side if e[0] in ["vow","deed"] else (0 if e[0]=="read" else s.trials.hint(e,s.state))
				if g.page!="saga":s.open()
				await tap("saga_pick"+str(pick))
				if s.passed or k==0:resume()
			check(s.receipt and s.used_paths.get(i,-1)==side and s.paid==i+1 and g.town.data.silver==wallet+s.silver(i),"diary credit and payment")
			if i==210:check(s.answers[210]==side and s.promise(220)==side,"family decision carried forward")
			if s.receipt and s.used_paths.get(i,-1)==side:
				completed+=1
				if i in SPECIAL_PROMISES:custom+=1
			var coins:int=g.town.data.silver
			s.command("saga_pick1")
			check(g.town.data.silver==coins,"single reward")
		check(options.size()==2 and options[0]!=options[1],"two destinations")
	check(rooms==83,"all room stations")
	check(custom==32 and custom==2*SPECIAL_PROMISES.size(),"both sides of all special promises")
	check(completed==106 and completed==2*s.PATHS.size(),"all paths reported")
	print("SAGA19 ",checks," checks, ",notes.size()," letters, ",encounters," trials, ",s.DEEDS.size()," choices, ",completed," conditional walks including ",custom," special, ",rooms," rooms, ",taps," taps, failures=",failures)
	g.queue_free()
	await process_frame
	quit(int(failures!=0))
