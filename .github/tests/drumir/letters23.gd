extends SceneTree
const KEYS=[[0,0,1],[2,0],[1,1,1],[2],[1,2],[3,2,1,0],[0,1],[1,1],[1,0,2],[0,0,0,1]]
const RECIPIENTS=[1,2,0,1,2,0,1,2,0,1]
var g
var t
var post
var checks:=0
var failures:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(v,detail:String):
	checks+=1
	if v:return
	failures+=1
	if failures<20:printerr("LETTERS23 ",detail)

func screen(key:String):
	g.hud.queue_redraw()
	await process_frame
	await process_frame
	check(g.hud.zones.has(key),"missing "+key)
	for id in g.hud.zones:
		var r:Rect2=g.hud.zones[id]
		check(Rect2(Vector2.ZERO,g.hud.size).encloses(r) and r.size.y>=51.,"small/clipped "+id)
		for other in g.hud.zones:
			if other<id:check(not r.intersects(g.hud.zones[other]),"overlap "+id+" "+other)

func inspect():
	var cfg:=ConfigFile.new()
	check(cfg.load(g.save_path)==OK,"saved")
	var codec=g.profiles.transfer
	var restored=codec.decode(codec.encode(cfg))
	check(restored!=null,"valid transfer")
	var copy=t.get_script().new()
	copy.read_save(cfg if restored==null else restored)
	check(copy.letters.status==post.status,"all letters restored at checkpoint")

func play(i:int,vote:int):
	g.command("letters23_read"+str(i))
	var prefix:="letters23_%d_0_"%i
	if vote==0:await screen(prefix+"pick0")
	g.command(prefix+"hint")
	check(post.hint,"hint")
	g.command(prefix+"reset")
	for key in KEYS[i]:g.command(prefix+"pick"+str(key))
	check(post.status[i]==1,"riddle "+str(i))
	if i==3:inspect()
	g.command(prefix+"reset")
	check(post.status[i]==1,"stale commands")
	if vote==0:await screen("letters23_%d_1_send1"%i)
	prefix="letters23_%d_1_send"%i
	g.command(prefix+str((RECIPIENTS[i]+1)%3))
	check(post.status[i]==1 and not post.feedback.is_empty(),"incorrect delivery")
	g.command(prefix+str(RECIPIENTS[i]))
	if i in [2,5,8,9]:
		check(post.status[i]==2,"choice")
		if i==2:
			inspect()
			await screen("letters23_2_2_vote1")
		prefix="letters23_%d_2_vote"%i
		g.command(prefix+str(vote))
		g.command(prefix+str(1-vote))
		check(post.status[i]==3+vote,"permanent choice")
	else:check(post.status[i]==3,"delivered")
	if vote==0 and i<9:await screen("letters23_%d_%d_next"%[i,post.status[i]])

func run():
	root.size=Vector2i(1280,720)
	g=load("res://world.tscn").instantiate()
	g.save_path="user://letters23-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.sound.set_enabled(false)
	g.set_process(false)
	g.set_physics_process(false)
	g.draft.preset()
	g.command("enter")
	t=g.trail
	post=t.letters
	g.panel("trail_map")
	g.command("letters23")
	check(g.page=="trail_map","must come from ledger")
	g.command("notes23")
	g.command("letters23")
	check(g.page=="trail_letters23","opens")
	g.command("letters23_0_0_pick0")
	check(post.buffer.is_empty(),"locked")
	t.index=1
	await screen("letters23_0_0_pick0")
	for i in 10:
		t.index=post.Mail.BUNDLE[i].gate
		if i<9:check(not post.available(t,i+1),"future gate")
		await play(i,0)
	await screen("letters23_back")
	inspect()
	var outcomes:={}
	for public_vote in [0,1]:
		for last in [0,1]:
			for i in [2,5,8]:post.status[i]=3+public_vote
			post.status[9]=3+last
			outcomes[post._result()[0]]=true
	check(outcomes.size()==4,"four story endings")
	t.back()
	check(g.page=="trail_notes23","back")
	t.fresh()
	check(post.status.count(0)==10,"new game")
	t.index=36
	g.command("letters23")
	for i in 10:await play(i,1)
	inspect()
	var cfg:=ConfigFile.new()
	cfg.set_value("path","quest",36)
	cfg.set_value("chronicle","post23_0",4)
	cfg.set_value("chronicle","post23_1",3)
	post.read_save(cfg)
	check(post.status.count(0)==10,"invalid chain")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.queue_free()
	await process_frame
	print("LETTERS23 ",checks," checks, ",failures," failures")
	quit(0 if failures==0 else 1)
