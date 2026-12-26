extends SceneTree
# Check the fork signatures independently of the chapter data, including
# deliberate mistakes, interrupted interactions and old saves on other routes.
var g
var t
var failures:=0
var checks:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",label," at ",t.index," part ",t.step," on ",g.page)

func save_copy():
	var file:=ConfigFile.new()
	t.write(file)
	var copy=t.get_script().new()
	copy.read_save(file)
	check(copy.index==t.index and copy.step==t.step and copy.reward==t.reward,"save address")
	check(copy.steps23()==t.steps23(),"itinerary survives load")
	return copy

func ui(ids:Array):
	g.hud.queue_redraw()
	await process_frame
	await process_frame
	var zones:Array=[]
	for id in ids:
		check(g.hud.zones.has(id),"missing "+id)
		if not g.hud.zones.has(id):continue
		var r:Rect2=g.hud.zones[id]
		check(r.size.y>=51. and Rect2(Vector2.ZERO,g.hud.size).encloses(r),"tappable "+id)
		for z in zones:check(not r.intersects(z),"overlap "+id)
		zones.append(r)

func open(i:int,part:int,expected:String):
	t.index=i
	t.step=part
	t.base=Vector2(0,14)
	t.begin()
	check(t.kind==expected,"expected "+expected)
	g.command("trail_use")
	check(g.page=="","remote interaction")
	g.hero.position=g.floor_pos(t.destination)
	t.tick(.03)
	g.command("trail_use")
	check(g.page=="trail_device","at the device")
	t.back()
	check(g.page=="" and t.step==part,"walking away")
	g.command("trail_use")
	check(g.page=="trail_device","return to the device")

func send(keys:Array):
	for key in keys:g.command("device23_"+key)

func paths():
	for path in 3:
		t.fresh()
		t.decisions[0]=mini(path,1)
		open(1,0,"weigh" if path==0 else "knock")
		if path==0:
			send(["check","4","check"])
			check(t.step==0 and t.lead23==0,"wrong weight")
			await ui(["device23_1","device23_2","device23_4","device23_check","trail_back"])
			send(["4","2","1","check"])
		else:
			send(["send","short","send","reset"])
			check(t.step==0 and t.living.taps.is_empty(),"short code and reset")
			send(["short","short","long"] if path==1 else ["long","long","short"])
			await ui(["device23_short","device23_long","device23_reset","device23_send","trail_back"])
			send(["send","send"])
		check(t.kind=="meet" and t.step==1 and t.lead23==path+1,"branch result")
		var saved=save_copy()
		check(saved.lead23==path+1,"persistent dispatch")
		for option in 2:
			saved.decisions[1]=option
			saved.index=2
			var actions:Array=saved.steps23()
			var opening:String=["ward","rescue","escort","trace","infiltrate","rescue"][path*2+option]
			check(actions[1 if path==2 else 0]==opening,"six third chapter openings")
			check((actions[0]=="ambush")==bool(path==2),"alert and only alert")
			saved.living.clues[1]=2
			check(actions.size()-saved.parts()==(0 if path==2 else 1),"short cut")
			saved.living.clues.clear()
		await process_frame

func choices():
	for amount in 3:
		t.fresh()
		for i in amount:t.living.clues[i]=1+i
		open(3,3,"trial")
		if amount<2:
			send(["testify"])
			check(t.step==3,"need two clues")
			send(["fight"])
		else:
			await ui(["device23_testify","device23_fight","trail_back"])
			send(["testify"])
		check(t.kind==("walk" if amount==2 else "boss"),"trial aftermath")
		check(save_copy().living.trial==(1 if amount==2 else 2),"trial persisted")
	for answer in 2:
		t.fresh()
		open(6,1,"sluice")
		send(["clear","20","02","21","10","reset"])
		check(t.step==1 and t.living.pressure==[6,0,0],"sluice reset")
		if answer==0:
			send(["01","12","20"])
			check(t.living.pressure==[3,3,0],"water conserved")
			await ui(["device23_01","device23_02","device23_12","device23_10","device23_20","device23_21","device23_reset","device23_clear","device23_break","trail_back"])
			send(["clear"])
		else:send(["break"])
		check(t.kind==("walk" if answer==0 else "rescue"),"shift")
		check(save_copy().living.drainage==answer+1,"drainage persisted")
		t.fresh()
		open(9,1,"oath")
		await ui(["device23_release","device23_keep","trail_back"])
		send(["release" if answer==0 else "keep"])
		var copy=save_copy()
		check(copy.living.oath==answer+1,"oath persisted")
		copy.index=11
		for drummer in 2:
			for verdict in 2:
				copy.decisions[10]=drummer
				copy.decisions[11]=verdict
				var end:=0 if verdict==0 else 2 if answer==0 and drummer==1 else 1
				check(copy.living.ending(copy)==end and copy.steps23()[3]==["ward","boss","walk"][end],"garrison ending")
				check(copy.ending()==-1,"campaign ending independent")
		await process_frame
	g.command("pause")
	await ui(["company23","notes23","resume","home"])
	g.command("notes23")
	await ui(["note_prev23","letters23","trail_back"])
	g.command("letters23")
	check(g.page=="trail_letters23","letters")
	t.back()
	t.back()
	check(g.page=="pause","return chain")
	g.command("resume")

func previous():
	for chapter in 12:
		for part in range(7):
			var cfg:=ConfigFile.new()
			cfg.set_value("path","quest",chapter)
			cfg.set_value("path","part",part)
			cfg.set_value("path","continue",true)
			cfg.set_value("path","reward",part==6)
			cfg.set_value("chronicle","route",1)
			t.read_save(cfg)
			t.restore(0)
			check(t.index==chapter and t.step==part and t.reward==(part==6),"old address")
			check(t.parts()==6 and t.has_seal(),"old seal")
			check(save_copy().living.legacy==chapter,"old itinerary persisted")
			t.index=chapter+1
			check(t.living.new_path(t.index)==(chapter<11),"leave old itinerary")

func run():
	root.size=Vector2i(1280,720)
	g=load("res://world.tscn").instantiate()
	g.save_path="user://living23.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	t=g.trail
	await process_frame
	await paths()
	await choices()
	previous()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.queue_free()
	await process_frame
	print("LIVING23 ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
