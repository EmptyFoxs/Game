extends SceneTree
## Jump to a witness, then play the scene and tap the actual touch zones.
## chronicle19 and duration cover travel and combat between encounters.
var g
var t
var ink
var checks:=0
var failures:=0
var taps:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,what:String):
	checks+=1
	if ok:return
	failures+=1
	if failures<=20:printerr("FAIL ",what," ",[t.index,t.step,g.page])

func redraw():
	g.hud.queue_redraw()
	await process_frame
	await process_frame

func tap(key:String):
	await redraw()
	var zones:Dictionary=g.hud.zones
	var id:=key if key.contains("_") else "ink24_"+key
	check(zones.has(id),id+" visible")
	if not zones.has(id):return
	var r:Rect2=zones[id]
	check(Rect2(Vector2.ZERO,g.hud.size).encloses(r) and r.size.y>=51.,id+" on screen")
	for other in zones:
		if other!=id:check(not r.intersects(zones[other]),id+" overlaps "+other)
	g.hud.press(7,r.get_center())
	g.hud.lift(7)
	taps+=1

func meet(i:int):
	t.index=i
	t.step=t.steps23().find("meet")
	t.base=Vector2(0,14)
	t.begin()
	g.hero.position=g.floor_pos(t.destination)
	t.tick(.05)
	g.update_camera(1.)
	var old:Transform3D=g.camera.transform
	g.command("trail_use")
	var c=t.cinema
	check(g.page==c.PAGE and c.active and c.cues.size()==4,"four beats")
	if not c.active:return
	var cuts:={}
	for j in c.cues.size():
		var d:float=c.marks[j+1]-c.marks[j]
		c.tick(t,c.marks[j]+d*.48-c.elapsed)
		await redraw()
		check(c.place==j and c._subtitle.size() in [1,2],"subtitles")
		check(g.camera.transform.is_finite() and not g.camera.transform.is_equal_approx(old),"live camera")
		cuts[c.shot.cut]=true
	check(cuts.size()>=2,"shot changes")
	if i==12:
		await tap("film23_replay")
		check(c.elapsed==0.,"rewind")
		await tap("film23_skip")
	else:c.tick(t,c.duration)
	check(not c.active and c.seen(t) and g.page==ink.PAGE and g.camera.transform.is_equal_approx(old),"return to witness")
	for key in ["ask","reply"]:await tap(key)
	check(not ink.solved(i),"listening does not choose for player")
	g.command("ink24_a")
	check(t.choice(i)==-1 and t.kind=="meet","early answer rejected")

func lamp(holder:String):
	for key in ["up","left","left","left","find"]:await tap(key)
	check(ink.lamp.found==2,"boat in grazing light")
	if not ink.archive:
		await tap("film23_replay")
		await tap("film23_skip")
		check(g.page==ink.PAGE and ink.lamp.found==2,"replay keeps clues")
		await tap("trail_back")
		check(g.page=="" and t.choice(12)==-1,"left without deciding")
		var cfg:=ConfigFile.new()
		check(cfg.load(g.save_path)==OK,"saved mid clue")
		var copy=t.get_script().new()
		copy.read_save(cfg)
		check(copy.imprint.lamp.found==2 and copy.imprint.lamp.fragment==1 and copy.imprint.lamp.slot==9 and not copy.imprint.lamp.raised and copy.cinema.seen(copy),"resume exact pose")
		g.command("trail_use")
		check(g.page==ink.PAGE and ink.lamp.found==2,"returned to the lamp")
	if ink.lamp.fragment==0:await tap("push")
	for key in ["left","left","left","left","find"]:await tap(key)
	check(ink.lamp.found==6 and ink.lamp.options()==[1,2],"hand and two options")
	g.command("ink24_copy")
	check(not ink.solved(12),"copy needs seal")
	if holder=="copy":
		for key in ["up","left","left","left","find"]:await tap(key)
		check(ink.lamp.found==7 and ink.lamp.options().size()==3,"third choice")
	await tap(holder)
	check(ink.solved(12) and ink.lamp.copied==(holder=="copy"),"custody")
	check(ink.lamp.returned_ticket==(holder!="mel"),"widow")

func arc():
	t.fresh()
	t.decisions[10]=1
	t.decisions[11]=1
	t.living.oath=1
	t.company.party.append(1)
	t.company.requests[1]=6
	for i in range(12,16):
		await meet(i)
		match i:
			12:
				check(ink.lamp.fragment==1,"trusted companion moved paper")
				await lamp("copy")
				check(t.steps23()[4]=="infiltrate","smuggle witness out")
			13:
				check(t.steps23()[0]=="trace","trail left by witness")
				await tap("edge")
				check(ink.coin==0,"mistake recoverable")
				for key in ["wax","turn","edge"]:await tap(key)
			14:
				check(t.steps23()[0]=="trace","follow needle marks")
				await tap("heel")
				check(ink.identified,"scribe identified")
			15:
				check(t.steps23()[0]=="walk","ambush avoided")
				for key in ["tap","beat","tap","tap","beat"]:await tap(key)
				check(ink.entry==4,"sentry answers")
		check(ink.solved(i),"interaction complete")
		await tap("a" if i<14 else "b")
		g.command("ink24_"+("b" if i<14 else "a"))
		check(t.choice(i)==int(i>=14) and t.step==t.steps23().find("meet")+1 and g.page=="","single commit")
		if i==14:check(t.kind=="infiltrate","wax bypass retained")
	check(ink.record==15 and ink.asked==255,"all interviews and decisions")
	g.command("pause")
	g.command("home")

func legacy(watch:int):
	var cfg:=ConfigFile.new()
	cfg.set_value("path","quest",36)
	if watch>=0:cfg.set_value("chronicle","answer_11",watch)
	cfg.set_value("chronicle","answer_12",1)
	t.read_save(cfg)
	var before:int=g.town.data.silver
	g.panel("trail_final")
	g.command("notes23")
	await tap("file")
	check(g.page==ink.FILE,"archive open")
	if watch<0:
		await tap("12")
		await lamp("mel")
		await tap("record")
		await tap("13")
		for key in ["wax","turn","edge","record"]:await tap(key)
		await tap("14")
		await tap("nib")
		check(not ink.identified,"scribe slips away")
		await tap("record")
	await tap("15")
	var actions:Array=[["lift"],["beam","right","right","right","beam"],["reed","porter"]][watch+1]
	for key in actions:await tap(key)
	check(ink.entry==watch+2,"historic passage")
	await tap("record")
	await tap("trail_back")
	await tap("trail_back")
	check(g.page=="trail_final" and t.index==36 and t.choice(12)==1 and t.choice(15)==-1 and g.town.data.silver==before,"legacy checkpoint and rewards untouched")

func run():
	root.size=Vector2i(1280,720)
	g=load("res://world.tscn").instantiate()
	g.save_path="user://court24-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.sound.set_enabled(false)
	g.set_process(false)
	g.set_physics_process(false)
	g.draft.preset()
	g.command("enter")
	t=g.trail
	ink=t.imprint
	t.speech.mode=2
	await arc()
	root.size=Vector2i(1600,720)
	for watch in [-1,0,1]:await legacy(watch)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.queue_free()
	await process_frame
	print("PALACE24 ",checks," checks, ",taps," taps, ",failures," failures")
	quit(1 if failures else 0)
