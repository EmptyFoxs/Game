extends "duration.gd"
## Play from chapter checkpoints through the next real objective with an
## equipped melee hero. Do not inject any enemies, pickups or completion flags.
var errors:=0
var checks:=0

func verify(ok:bool,what:String):
	checks+=1
	if not ok:
		errors+=1
		printerr("FAIL requests10 ",what)

func encounter(chapter:int,part:int,kind:String,team:Array,promises:Array,want:Array):
	game=load("res://world.tscn").instantiate()
	game.save_path="user://promises_%d.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	await process_frame
	game.sound.set_enabled(false)
	game.set_process(false)
	game.set_physics_process(false)
	game.draft.job=job
	game.draft.preset()
	game.command("enter")
	game.town.data.weapon=3
	game.town.data.armor=3
	game.town.data.oath=1
	game.town.data.bag=2
	game.town.data.xp=game.town.Growth.threshold(10)
	var t=game.trail
	t.index=chapter-1
	t.step=part-1
	t.voyage.classic=true
	t.decisions[0]=0
	t.decisions[5]=1
	game.command("trail_map")
	game.command("company23")
	for i in team:
		game.command("company23_view%d"%i)
		game.command("company23_add%d"%i)
		t.company.requests[i]=promises[team.find(i)]
		game.command("company23_talk%d_%d"%[i,t.company.requests[i]])
	game.command("company23_back")
	t.begin()
	verify(t.kind==kind and t.company.party==team,"checkpoint "+kind)
	walk_anchor=Vector2.INF
	blocked_for=0.
	var kills:=0
	var seen:=[]
	var start:Vector2=game.xz(game.hero.position)
	var tick:=0
	while game.page=="" and t.step==part-1 and not t.done and tick<6300:
		drive(t)
		game.step(HZ)
		for i in team:
			if t.company.delay[i]>0. and i not in seen:seen.append(i)
		tick+=1
		if tick%240==0:await process_frame
	for f in game.foes:kills+=int(f.dead)
	var life:float=game.hp/game.max_hp
	var metres:=start.distance_to(game.xz(game.hero.position))
	if chapter==25:
		var earned:int=t.company.requests[3]
		t.company.requests[3]=4
		verify(not t.company._fulfilled(t,3),"a rescue has no chest")
		t.company.requests[3]=earned
	verify(t.done and t.completed>0 and metres>5.,"walk and collect "+kind)
	if kind=="ambush":verify(t.second_party and kills>=4,"both waves")
	if kind=="boss":verify(kills>=2,"boss defeated")
	if kind=="rescue":verify(t.points[0].used,"cage opened")
	if kind=="beacon":verify(t.completed==3 and t.light_clock<=15.,"lights within 15 s")
	if kind=="ambush" and team.has(2):verify(2 in seen,"interrupted a real attack")
	for j in 4:game.step(HZ)
	if chapter in [24,31]:
		verify(game.notice=="Ждут ответа   ·   %s и %s"%[t.company.name_of(team[0]),t.company.name_of(team[1])],"both names")
		var current:float=game.hp
		var earned:int=t.company.requests[3]
		t.company.requests[3]=4
		game.hp=.799*game.max_hp
		verify(not t.company._fulfilled(t,3),"below 80%")
		game.hp=.8*game.max_hp
		verify(t.company._fulfilled(t,3),"80% inclusive")
		game.hp=current
		t.company.requests[3]=earned
	verify(t.company.requests==want,"ledger "+str(t.company.requests)+" expected "+str(want))
	print("REQUEST ",chapter,".",part," ",kind," start to goal %.1f m, %.1f%% health, "%[metres,100*life],kills," killed, support ",seen," requests ",t.company.requests)
	for j in 39:game.step(HZ)
	verify(t.step==part and t.company.requests==want,"once only, next checkpoint")
	t.set_area(false)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	game.queue_free()
	await process_frame

func start():
	job=2
	await encounter(16,1,"ambush",[2,4],[0,3],[0,0,2,0,5])
	await encounter(23,1,"beacon",[4,2],[0,0],[0,0,1,0,2])
	await encounter(24,6,"boss",[2,3],[3,3],[0,0,5,5,0])
	await encounter(25,6,"rescue",[3,4],[0,0],[0,0,0,2,1])
	await encounter(31,2,"ambush",[4,3],[3,3],[0,0,0,5,5])
	print("REQUESTS10 ",checks," checks, ",errors," failures")
	quit(int(errors>0))
