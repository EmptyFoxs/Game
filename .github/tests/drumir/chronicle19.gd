extends SceneTree
# Branch coverage. Arrivals and damage are injected here. The real walking,
# fighting, guard conversation and checkpoint reloads live in duration,
# road18 and trail_save. A separate walk below tests the patrol's blind side.
var g
var t
var checks:=0
var failures:=0
var visited:=0
var calm:=0
var stealth:=0
var capture:=OS.get_environment("CAPTURE")

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(valid,msg:String):
	checks+=1
	if valid:return
	failures+=1
	if failures<15:printerr("%s in %d/%d (%s, %s)"%[msg,t.index,t.step,t.kind,g.page])

func screen(label:String,buttons:Array):
	g.hud.queue_redraw()
	await process_frame
	await process_frame
	for b in buttons:
		check(g.hud.zones.has(b),"missing "+b)
		if not g.hud.zones.has(b):continue
		var r:Rect2=g.hud.zones[b]
		check(Rect2(Vector2.ZERO,g.hud.size).encloses(r) and r.size.y>=51.,"small or clipped "+b)
		for other in buttons:
			if b!=other and g.hud.zones.has(other):check(not r.intersects(g.hud.zones[other]),"overlap "+b+" and "+other)
	if not capture.is_empty():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(capture+"/"+label+".png")

func stage(answer:int):
	var start:int=t.step
	var chapter:Dictionary=t.Story.JOURNEYS[t.index]
	var script_step:String=t.steps23()[start]
	check(t.kind in t.LABEL,"named stage")
	if script_step=="fork":check(t.kind==t.living.answer(t,t.index,1 if t.index==21 else answer)[1],"personal route")
	if script_step=="echo":
		var echo:Array=t.Story.ECHOES[t.index]
		var expected:String="trace" if t.index==30 and t.ford.bell==2 and start==0 else echo[answer+1][0]
		check(t.kind==expected,"old decision changed stage")
	if t.kind in t.QUIET:
		calm+=1
		check(g.foes.is_empty() and t.traps.is_empty() and t.cleared,"hazard in quiet stage")
	if t.kind=="infiltrate":
		stealth+=1
		check(g.watch.sneaking and not g.watch.alert() and g.alive_count()==2,"sentries asleep")
		for f in g.foes:check(f.get("road19",false) and not f.active,"stealth patrol")
		if answer==1:
			var first=g.foes[0]
			g.hero.position=first.node.position
			check(g.watch.sees(first,.1) and not g.watch.sneaking,"close sighting")
			t.tick(.1)
			check(g.foes[1].active and not t.may_walk(),"alert blocks pickup")
	if t.kind=="meet":
		g.command("trail_use")
		g.command("trail_decide0")
		check(g.page=="" and t.choice(t.index)<0,"no remote or stale decision")
		g.hero.position=g.floor_pos(t.destination)
		t.tick(.05)
		check(t.can_touch() and g.page=="","talk waits for input")
		if t.index==0 and answer==0:
			await screen("witness",["trail_use","trail_go"])
		g.command("trail_use")
		if g.page=="trail_film23":g.command("film23_skip")
		if t.index in [12,13,14,15]:
			check(g.page=="trail_imprint24","court interaction")
			var actions:Array={
				12:["up","left","left","left","find","push","left","left","left","left","find","mel" if answer==0 else "hall"],
				13:["wax","turn","edge"],14:["heel" if answer==0 else "nib"],
				15:["right","right","right","beam"] if answer==0 else ["tap","tap","beat"]
			}[t.index]
			for key in actions:g.command("ink24_"+key)
			check(t.imprint.solved(t.index),"palace evidence")
			g.command("ink24_"+("a" if answer==0 else "b"))
			g.command("ink24_"+("b" if answer==0 else "a"))
			check(t.choice(t.index)==answer and t.step==start+1,"palace answer committed once")
			visited+=1
			return
		if t.index in [16,17,18,19]:
			check(g.page=="trail_ford25","ford interaction")
			if t.index==19 and answer==0:
				g.command("ford25_arm")
				t.ford.tick(t,.81)
				g.command("ford25_parry")
			else:
				var key:String={16:"mark",17:"witness",18:"letter_b",19:"flag"}[t.index]
				g.command("ford25_"+key)
			g.command("ford25_"+("a" if answer==0 else "b"))
			check(t.choice(t.index)==answer and t.step==start+1,"ford answer committed")
			visited+=1
			return
		if t.house.covers(t.index):
			check(g.page==t.house.PAGE,"house interaction")
			if t.index==21:
				for i in 2:g.command("house26_a")
			if t.index<=22:
				g.command("house26_"+("a" if t.index==21 or answer==1 else "b"))
				g.command("house26_"+("b" if t.index==21 or answer==1 else "a"))
			else:g.command("house26_"+("a" if answer==0 else "b"))
			check(t.choice(t.index)==(1 if t.index==21 else answer) and t.step==start+1,"house answer")
			visited+=1
			return
		if t.name27.covers(t.index):
			check(g.page==t.name27.PAGE,"name hearing")
			if t.index==34:
				for n in 7:g.command("name27_call%d"%n)
			g.command("name27_inspect")
			g.command("name27_"+("a" if answer==0 else "b"))
			if t.index==35:g.command("name27_signed")
			check(t.choice(t.index)==answer and t.step==start+1,"name answer committed")
			visited+=1
			return
		check(g.page=="trail_case","case")
		if t.index==0 and answer==0:
			await screen("case",["trail_decide0","trail_decide1","trail_back"])
			t.back()
			check(g.page=="" and t.choice(t.index)==-1,"back leaves decision open")
			g.command("trail_use")
		g.command("trail_decide"+str(answer))
		g.command("trail_decide"+str(1-answer))
		check(t.choice(t.index)==answer and t.step==start+1,"answer committed once")
		visited+=1
		return
	if t.kind in t.living.DEVICES:
		g.hero.position=g.floor_pos(t.destination)
		t.tick(.05)
		g.command("trail_use")
		check(g.page=="trail_device","device opened")
		var solution:Array={"weigh":["1","2","check"],"knock":["short","short","long","send"],"trial":["fight"],"sluice":["01","12","20","clear"],"oath":["release"]}[t.kind]
		for action in solution:g.command("device23_"+action)
		check(t.step==start+1 and g.page=="","device resolved")
		visited+=1
		return
	if t.kind=="listen":
		var bad:int=(t.signal_id+1)%3
		g.hero.position=g.floor_pos(t.points[bad].at)
		t.tick(.05)
		g.command("trail_use")
		check(t.points[bad].used and not t.done,"wrong sign recoverable")
		g.hero.position=g.floor_pos(t.points[t.signal_id].at)
		t.tick(.05)
		g.command("trail_use")
		check(t.done,"listened")
	for tick in 240:
		if t.step!=start:break
		if not t.done:
			if t.kind!="infiltrate" or answer==1:
				for f in g.foes:
					if not f.dead:g.damage_foe(f,10000.,Vector2.UP)
			g.hero.position=g.floor_pos(t.next_goal())
		t.tick(.10)
		if t.kind=="craft" and t.can_touch():g.command("trail_use")
	check(t.step==start+1,"stage completes")
	visited+=1

func ending(choice:int):
	g.command("trail_claim")
	check(g.page=="trail_council" and t.ending()==-1,"council required")
	var possible:Array=t.name27.council_modes(t)
	var commands:=["trail_back"]
	for mode in possible:commands.append("trail_verdict%d"%mode)
	await screen("council",commands)
	if not choice in possible:choice=possible[0]
	t.back()
	check(g.page=="trail_reward" and t.reward,"council back")
	g.command("trail_claim")
	g.command("trail_verdict"+str(choice))
	check(g.page=="trail_final" and t.ending()==choice,"epilogue")
	g.command("trail_verdict3")
	check(t.ending()==choice,"ending is final")

func book(answer:int):
	t.fresh()
	t.voyage.classic=true # New maps have their own spatial route test.
	g.build.job=answer+1
	for branch in 4:
		if branch>0:
			g.command("trail_route"+str(branch))
			check(t.route==branch,"route changed")
		for i in range(t.first(),t.limit()):
			check(t.index==i,"chapter")
			t.road.ingress=g.wild.center(i/4)+t.road.ENTRY[i%4]
			t.begin()
			for k in t.parts():
				if t.step!=k:
					check(false,"no skipped step")
					return
				await stage(answer)
			if t.has_seal():
				check(g.page=="trail_lock","seal")
				g.command("lock_skip")
				g.command("lock_confirm")
			check(g.page=="trail_reward","claim")
			var silver:int=g.town.data.silver+t.silver_reward()
			if i==35:await ending(answer)
			else:g.command("trail_claim")
			g.command("trail_claim")
			check(g.town.data.silver==silver and t.index==i+1 and not t.reward,"paid once")
			await process_frame
		check(g.page=="trail_final","route finished")
	check(t.overall()==48 and t.decisions.size()==48,"all routes")
	g.command("trail_memories")
	await screen("memory",["trail_older","trail_back","trail_epilogue"])
	g.command("trail_epilogue")
	check(g.page=="trail_epilogue","ending after side routes")
	t.back()
	for i in 15:g.command("trail_older")
	check(t.memory_page==0,"oldest page")
	for i in 15:g.command("trail_newer")
	check(t.memory_page==11,"newest page")
	t.back()
	check(g.page=="trail_final","back to completed route")
	g.save_game()
	var data:=ConfigFile.new()
	check(data.load(g.save_path)==OK,"load config")
	var transfer=g.profiles.transfer
	var imported=transfer.decode(transfer.encode(data))
	check(imported!=null,"export transfer")
	var clone=t.get_script().new()
	clone.read_save(data if imported==null else imported)
	check(clone.overall()==48 and clone.ending()==t.ending(),"restore ending")
	for i in 48:check(clone.choice(i)==(1 if i==21 else answer),"restore answer")

func legacy():
	var data:=ConfigFile.new()
	data.set_value("path","quest",36)
	data.set_value("chronicle","answer_1",22)
	data.set_value("chronicle","ending",88)
	for conclusion in [2,3]:
		t.read_save(data)
		check(t.progress(0)==36 and t.choice(1)==-1 and t.ending()==-1,"legacy neutral")
		g.panel("trail_final")
		var coins:int=g.town.data.silver
		g.command("trail_memories")
		g.command("trail_council")
		g.command("trail_verdict"+str(conclusion))
		check(t.ending()==conclusion and g.town.data.silver==coins,"legacy political ending")
		check(g.watch.defense(0)>=t.WALL_BONUS[conclusion],"wall bonus")
		t.back()
		t.back()
	data.set_value("path","quest",5)
	data.set_value("path","part",4)
	data.set_value("path","continue",true)
	t.read_save(data)
	check(t.resolve_stage()=="trace" and t.step==4 and t.resume_trail,"legacy past choice")

func sneak():
	# Approach on the blind side, bend back to the marked chest and finish
	# without attacking any sentinel. Use real movement and vision.
	t.fresh()
	t.index=7
	t.begin()
	check(t.kind=="infiltrate" and g.watch.sneaking,"stealth start")
	var flank:Vector2=t.base.direction_to(t.destination).orthogonal()
	var kills:int=t.kills
	for target in [t.base.lerp(t.destination,.3)-flank*6.,t.base.lerp(t.destination,.72)-flank*6.,t.destination]:
		target=target.clamp(Vector2(-14,-18),Vector2(14,18))
		for tick in 900:
			if t.step!=0:break
			var here:Vector2=g.xz(g.hero.position)
			if here.distance_to(target)<.3:break
			g.move_dir=here.direction_to(target)
			g.step(1./30.)
	g.move_dir=Vector2.ZERO
	for tick in 36:
		if t.step==0:g.step(1./30.)
	check(t.step==1 and t.kills==kills and g.hp>0 and not g.watch.sneaking,"unseen exit")
	g.command("pause")
	g.command("home")

func run():
	root.size=Vector2i(1280,720)
	g=load("res://world.tscn").instantiate()
	g.save_path="user://chronicle19-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.sound.set_enabled(false)
	g.set_process(false)
	g.set_physics_process(false)
	g.draft.preset()
	g.command("enter")
	t=g.trail
	await process_frame
	check(t.Story.TRACES.size()==48 and t.Story.RHYTHM.size()==48,"environmental hints")
	var dilemmas:={}
	for i in 48:
		var q:Dictionary=t.Story.JOURNEYS[i]
		check(q.steps.size()==6 and q.steps.count("meet")==1 and q.steps.find("meet")<q.steps.find("fork"),"steps")
		check(not dilemmas.has(q.scene) and q.answers[0][1]!=q.answers[1][1],"distinct routes")
		if q.steps.has("echo"):
			var row:Array=t.Story.ECHOES[i]
			check(row[0]<i and row[1][0]!=row[2][0],"delayed consequence")
		dilemmas[q.scene]=true
	g.command("trail_map")
	await screen("price",["talents","trail_memories","trail_begin","trail_back","company23","notes23"])
	g.command("trail_back")
	await book(0)
	await book(1)
	legacy()
	sneak()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.queue_free()
	await process_frame
	print("CHRONICLE19 ",checks," checks, ",visited," stages, ",calm," peaceful, ",stealth," patrols, ",failures," failures")
	quit(0 if failures==0 else 1)
