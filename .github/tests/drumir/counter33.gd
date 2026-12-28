extends SceneTree
# Placed fights exercise the live Godot animation, input and swept contacts.
# The opposing blow in duel() is a real blade sweep, not a call to take_hit.
var g
var f:Dictionary
var checks:=0
var failures:=0
var dt:=1./60.

func _initialize():
	OS.set_environment("ECHO_QA","1")
	run.call_deferred()

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",what," job ",g.build.job," dt ",dt)

func setup(job:int,distance:=1.22):
	g.build.job=job
	g.build.race=0
	g.build.preset()
	g.quest_taken=true
	g.spawn_stage(1)
	g.panel("")
	g.hero.position=Vector3.ZERO
	g.gift=-1
	g.mana=24.
	for i in g.foes.size():
		var foe=g.foes[i]
		foe.node.position=Vector3(0,0,4.+i*1.6)
		foe.hp=500
		foe.maximum=500
		foe.stun=8.
	f=g.foes[0]
	f.node.position=Vector3.FORWARD*distance
	f.stun=0.
	g.update_camera(1.)

func tick(n:int):
	for j in n:
		g.elapsed+=dt
		g.update_hero(dt)
		g.update_ghost(dt)
		g.update_spells(dt)
		g.buffer=maxf(0.,g.buffer-dt)

func tap(skill:int):
	var at:Vector2=g.hud.action_center(skill)
	for pressed in [true,false]:
		var event:=InputEventScreenTouch.new()
		event.index=4
		event.position=at
		event.pressed=pressed
		g.hud._input(event)

func duel(job:int):
	setup(job)
	g.hud.zone_page=""
	g.hud.touch=true
	g.windup(f,Vector2.DOWN)
	# Defend just before the cleave begins, then use a new screen touch.
	for i in ceili(1.2/dt):
		if f.wind<=f.duration*.42 and g.state=="idle":tap(1)
		g.step(dt)
		if f.connected:break
	check(f.connected and g.reply33.ready(g) and g.state=="block","real sword parry")
	check(g.hp==g.max_hp and f.stun>0. and f.hp<500,"original parry effect")
	check(g.reply33.remaining(g,f)>.95 and g.reply33.remaining(g,g.foes[1])==0.,"one marked foe")
	var old:float=f.hp
	var boots:Vector3=g.hero.position
	var stamina:float=g.tempo.stamina
	var mana:float=g.mana
	tap(0)
	check(g.state=="attack" and g.hero_hit.has("reply_id"),"new attack cancels guard")
	check(g.hero.position==boots and f.hp==old and not g.reply33.ready(g),"no warp, no instant damage")
	for i in ceili(.61/dt):
		g.step(dt)
		if f.hp<old:break
	check(f.hp<old and g.hero_hit.done,"real follow-up contact")
	check(g.history.size()==1 and not g.history[0].has("reply_id"),"plain history for shadow")
	if job==0:check(g.tempo.stamina==stamina+14.,"guard gains stamina on contact")
	elif job==1:check(g.mana>=mana and g.mana<mana+3.,"caster wins back mana")
	else:
		var found:=0
		for row in g.floating:
			if row.text=="Выпад  +20%":found+=1
		check(found==1,"one duelist bonus")
	print("DUEL ",job," / ",roundi(1./dt)," Hz, hit ",old-f.hp," at ",g.hero.position.distance_to(f.node.position))

func defend():
	g.action(1,Vector2.UP)
	g.take_hit(15.,f)
	check(g.reply33.ready(g),"opening")

func run():
	root.size=Vector2i(1280,720)
	g=load("res://world.tscn").instantiate()
	g.save_path="user://reply33-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.hud.set_process(false)
	for hz in [30,60,120]:
		dt=1./hz
		for job in 3:
			duel(job)
			await process_frame
	dt=1./60.
	setup(0)
	defend()
	g.panel("pause")
	g._physics_process(3.)
	g.panel("")
	check(g.reply33.ready(g),"pause freezes timing")
	tick(15)
	check(g.state=="block","wait keeps shield")
	tick(32)
	check(not g.reply33.ready(g),"window expires")
	g.action(0,Vector2.UP)
	tick(30)
	check(not g.hero_hit.has("reply_id") and g.tempo.stamina==83.,"late attack ordinary")
	setup(0)
	g.action(1,Vector2.UP)
	g.hud.trigger(7,0)
	g.take_hit(15.,f)
	g.hud.lift(7)
	check(g.state=="block" and g.reply33.ready(g),"old touch does not break shield")
	setup(0)
	g.action(1,Vector2.UP)
	tick(15)
	g.take_hit(15.,f)
	check(not g.reply33.ready(g) and g.hp<g.max_hp,"late guard")
	setup(0)
	g.action(1,Vector2.DOWN)
	g.take_hit(15.,f)
	check(not g.reply33.ready(g) and g.hp<g.max_hp,"rear attack")
	setup(0)
	g.action(1,Vector2.UP)
	g.take_hit(35.,f,true)
	check(not g.reply33.ready(g) and g.hp<g.max_hp,"smash")
	for job in 3:
		setup(job)
		defend()
		var old:float=f.hp
		g.action(0,Vector2.DOWN)
		tick(44)
		check(f.hp==old and g.face==Vector2.DOWN,"manual miss")
		check(g.tempo.stamina==83. and g.mana==(16. if job==1 else 24.),"no refund on miss")
		await process_frame
	# Two swordsmen in one sweep. Only one made the opening.
	setup(2)
	defend()
	var nearby:Dictionary=g.foes[2]
	nearby.node.position=Vector3.FORWARD*.73
	var base:float=f.hp
	g.action(0,Vector2.UP)
	tick(41)
	check(nearby.hp<500 and absf(base-f.hp-(500.-nearby.hp)*1.2)<1.,"duelist bonus isolated to marked victim")
	# Spend the block versus let a second attack strike it.
	for answer in [false,true]:
		setup(0)
		defend()
		tick(4)
		nearby=g.foes[2]
		nearby.node.position=Vector3(.34,0,-1.)
		if answer:g.action(0,Vector2.UP)
		g.take_hit(15.,nearby)
		check((g.hp<g.max_hp)==answer,"risk of cancelling a block")
		if not answer:check(g.reply33.remaining(g,nearby)>0. and g.reply33.remaining(g,f)==0.,"latest parry replaces target")
	setup(1,5.)
	defend()
	g.foes[2].node.position=Vector3.FORWARD*2.7
	var old:float=f.hp
	g.action(0,Vector2.UP)
	tick(49)
	check(g.foes[2].hp<500 and f.hp==old and g.mana==16.,"other target catches missile")
	setup(1,5.)
	defend()
	g.action(0,Vector2.UP)
	tick(20)
	check(g.bolts.size()==1 and g.mana==16.,"no refund for launching")
	tick(22)
	check(g.mana==24. and g.bolts.is_empty(),"missile refund only at impact")
	g.launch_spell(g.hero,Vector2.UP,0,true,false,-1,f.node.get_instance_id())
	tick(29)
	check(g.mana==24.,"echo cannot claim it")
	setup(1,5.)
	defend()
	check(g.elements.props.spawn("door",Vector2(0,-2.5)),"door spawn")
	old=f.hp
	g.action(0,Vector2.UP)
	tick(46)
	check(f.hp==old and g.mana==16.,"door intercepts")
	g.elements.props.clear()
	setup(1,5.)
	g.action(1,Vector2.UP)
	g.arrows.append({"p":Vector2(0,-.55),"dir":Vector2.DOWN,"speed":12.,"reflected":false,"h":1.2,"life":1.6,"source":f})
	g.update_arrows(dt)
	check(g.arrows[0].reflected and g.reply33.ready(g),"reflected arrow marks its shooter")
	old=f.hp
	for k in 27:g.update_arrows(dt)
	check(f.hp<old and g.mana==24. and g.reply33.ready(g),"arrow itself cannot consume the reply")
	setup(0)
	defend()
	g.foes.erase(f)
	check(not g.reply33.ready(g),"streamed out")
	g.reset_combat()
	check(not g.reply33.ready(g),"reset")
	setup(2)
	defend()
	f.veiled=true
	tick(1)
	f.veiled=false
	check(not g.reply33.ready(g),"vanished mark does not return")
	setup(0)
	f.hp=1.
	g.action(1,Vector2.UP)
	g.take_hit(15.,f)
	check(f.dead and not g.reply33.ready(g),"dead target")
	g.queue_free()
	await process_frame
	print("COUNTER33 ",checks," checks, ",failures," failures")
	quit(int(failures>0))
