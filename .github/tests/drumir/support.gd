extends SceneTree
# Baseline shared by the dev8 and dev9 companion rigs. Use the actual party
# commands, aid rules and timers. Inject the incoming wind-up and injuries
# to keep the encounter identical, irrespective of animation or framerate.
var checks:=0
var failures:=0
var g
var c
var t

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL support ",c.party," ",what)

func command(i:int,verb:String):
	g.command("company23_view"+str(i))
	g.command("company23_"+verb+str(i))

func run_pair(a:int,b:int,hz:int):
	var dt:=1./hz
	g=load("res://world.tscn").instantiate()
	g.save_path="user://support_%d_%d.cfg"%[OS.get_process_id(),Time.get_ticks_usec()]
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	t=g.trail
	c=t.company
	t.index=12
	g.command("trail_map")
	g.command("company23")
	for i in [a,b]:
		command(i,"add")
		g.command("company23_talk%d_0"%i)
	g.command("company23_back")
	check(c.party==[a,b] and c.requests[a]==1 and c.requests[b]==1,"accept both requests")
	t.begin()
	t.kind="hunt"
	for f in g.foes:f.active=false
	var at:Vector2=g.xz(g.hero.position)
	var foe=g.spawn_enemy("knight",at.x+1.6,at.y)
	var other=g.spawn_enemy("knight",at.x-1.6,at.y)
	foe.active=true
	foe.wind=.3
	foe.duration=1.
	g.hp=g.max_hp*.6
	g.mana=0.
	c.tick(t,dt)
	check(c.march.members.size()==2 and c.delay[a]==0. and c.delay[b]==0.,"one foe, late swing, healthy hero")
	foe.wind=.85
	other.active=true
	g.hp=g.max_hp*.4
	var wounded:float=g.hp
	c.tick(t,dt)
	var expected:float=wounded+(roundf(g.max_hp*.16) if c.has(3) else 0.)
	check(is_equal_approx(g.hp,expected),"health")
	check(g.mana==(21. if c.has(4) else 0.),"mana")
	check(foe.shove.is_equal_approx(Vector2.RIGHT*(6. if c.has(4) else 0.)) and other.shove.is_equal_approx(-foe.shove),"opposing impulses")
	check(foe.stun==(1.2 if c.has(2) else 0.) and foe.wind==(0. if c.has(2) else .85),"interrupt only with smith")
	check(c.requests[2]==(2 if c.has(2) else 0) and c.requests[3]==int(c.has(3)) and c.requests[4]==int(c.has(4)),"requests")
	for i in [a,b]:
		var expected_delay:float=[0.,0.,13.,21.,18.][i]*(1.-.085*c.trust(t,i))
		check(is_equal_approx(c.delay[i],expected_delay),"delay "+str(i))
	var delays:Array=c.delay.duplicate()
	g.panel("pause")
	for k in 6:c.tick(t,dt)
	check(c.delay==delays,"freeze")
	g.panel("")
	foe.wind=.85
	foe.stun=0.
	for k in hz*2:c.tick(t,dt)
	check(g.hp==expected and g.mana==(21. if c.has(4) else 0.) and foe.wind==.85,"no double application")
	for i in [a,b]:check(is_equal_approx(c.delay[i],delays[i]-2.),"elapsed "+str(i))
	print("ASSIST ",[a,b]," ",hz," Hz, hp ",g.hp," mp ",g.mana," timers ",delays," promises ",c.requests)
	t.set_area(false)
	check(c.march.members.is_empty() and c.party==[a,b],"exit")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.queue_free()
	await process_frame

func run():
	for a in [2,3,4]:
		for b in [2,3,4]:
			if a==b:continue
			for hz in [30,60]:await run_pair(a,b,hz)
	print("SUPPORT ",checks," checks, ",failures," failures")
	quit(0 if failures==0 else 1)
