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

func basilisk(job:int):
	# A fresh hero, the unmodified king, both wards and the reward. All
	# damage comes from the game, only the attack and block controls are used.
	g.command("new")
	g.draft.job=job
	g.draft.preset()
	g.command("enter")
	g.panel("legends14")
	g.command("hunt_basilisk")
	var hunt=g.hunts14
	check(hunt.active and hunt.phase=="duel" and g.build.job==job,"king encounter")
	if not hunt.active:return
	f=hunt.beast
	var floor_hp:=ceili(.03*f.maximum)
	var answers:=0
	var stone_frames:=0
	var thawed:=false
	var protected:=true
	var clean:=true
	check(f.hp==f.maximum and not hunt.won(0),"king starts whole")
	for i in 1800:
		if hunt.finished():break
		if hunt.phase=="shell":
			stone_frames+=1
			if f.hp!=floor_hp or not f.dead or hunt.won(0) or g.reply33.remaining(g,f)>0.:
				protected=false
			if g.state=="idle":
				var ward=g.nearest(1.54)
				if ward!=null:g.action(0,hunt._hero().direction_to(hunt._point(ward)))
		else:
			if stone_frames>0 and not thawed:
				thawed=true
				check(hunt.answered==2 and f.hp==floor_hp and not f.dead and not g.reply33.ready(g),"thawed without stale reply")
			var axis:Vector2=hunt._hero().direction_to(hunt._point(f))
			if f.warn>0. and f.warn<.13 and g.state=="idle":
				g.action(1,axis)
			elif g.reply33.ready(g):
				g.action(0,axis)
				if g.hero_hit.get("reply_id",0)!=f.node.get_instance_id():clean=false
				answers+=1
			elif g.state=="idle" and f.warn<=0. and hunt._hero().distance_to(hunt._point(f))<1.53:
				g.action(0,axis)
		g.step(dt)
	check(answers>0 and clean,"counter strikes target king")
	check(stone_frames>0 and protected,"stone holds exactly three percent")
	check(thawed and hunt.answered==2,"both wards interrupted")
	check(hunt.finished() and hunt.won(0) and f.hp==0 and g.hp>0,"victory after shield")
	print("KING ",job," full ",f.maximum," floor ",floor_hp," counters ",answers," wards ",hunt.answered)
	g.command("hunt_exit")
	check(g.in_city and not hunt.active,"leave king")

func protected_archer():
	# Arena rune is still closed, even an accurately reflected arrow must
	# not pay a reply against the protected hunter.
	g.paths.selected=0
	g.town.data.xp=g.town.Growth.threshold(20)
	g.refresh_gear()
	g.panel("trials17")
	g.command("trials17:go")
	check(g.arena14.active and g.arena14.trial,"arena exam")
	if not g.arena14.active:return
	f=g.foes[2]
	check(g.arena14.shielded(f),"rune shield")
	var old:float=f.hp
	var serial:int=g.reply33.serial
	var axis:Vector2=g.xz(g.hero.position).direction_to(g.xz(f.node.position))
	g.aim(f.node,-axis)
	g.fire(f,-axis)
	for i in 65:
		if g.arrows.is_empty():break
		if g.arrows[0].p.distance_to(g.xz(g.hero.position))<1.38 and g.state=="idle":g.action(1,axis)
		tick(1)
		g.update_arrows(dt)
		if not g.arrows.is_empty() and g.arrows[0].reflected:break
	check(not g.arrows.is_empty() and g.arrows[0].reflected and not g.reply33.ready(g),"shielded hunter cannot be marked")
	for i in 50:g.update_arrows(dt)
	check(f.hp==old and g.arrows.is_empty(),"protected hunter absorbs reflected arrow")
	check(g.reply33.serial==serial,"no latent reply to claim once the rune opens")
	g.command("pause")
	g.command("vet_stop")
	check(not g.arena14.active and not g.reply33.ready(g),"leave arena")
	g.panel("")

func reflect(job:int,late:bool)->float:
	setup(job)
	f.node.position.z=6.
	f=g.foes[1]
	f.node.position=Vector3.FORWARD*1.22
	g.aim(f.node,Vector2.DOWN)
	g.action(1,Vector2.UP)
	if late:tick(12) # 200 ms into the 260 ms reflection, beyond the precise 180 ms
	g.fire(f,Vector2.DOWN)
	for i in 10:
		if g.arrows.is_empty() or g.arrows[0].reflected:break
		tick(1)
		g.update_arrows(dt)
	check(not g.arrows.is_empty() and g.arrows[0].reflected,"arrow reflected")
	check(g.reply33.ready(g)!=late,"mark limited to precise parry")
	for i in 15:g.update_arrows(dt)
	check(f.hp<500 and g.mana==24. and g.tempo.stamina==83. and g.reply33.ready(g)!=late,"no award on reflected hit")
	var old:float=f.hp
	if late:tick(20) # let the ordinary guard end before the control attack
	g.action(0,Vector2.UP)
	tick(48)
	check(f.hp<old,"follow-up hit")
	check(g.tempo.stamina==(97. if job==0 and not late else 83.),"reflection stamina")
	check(g.mana==(16. if job==1 and late else 24.),"reflection mana")
	return old-f.hp

func replace_and_expire(job:int):
	setup(job)
	defend()
	var second:Dictionary=g.foes[2]
	second.node.position=Vector3(.34,0,-1.)
	g.hud.trigger(7,0)
	tick(4)
	g.take_hit(15.,second)
	g.hud.lift(7)
	check(g.state=="block" and g.reply33.remaining(g,f)==0.,"first touch cannot spend the replacement")
	check(g.reply33.remaining(g,second)>.99,"second parry restarts window")
	var opened:float=g.elapsed
	tick(44)
	check(g.reply33.remaining(g,second)>0. and g.reply33.remaining(g,f)==0.,"only second mark survives at 733 ms")
	g.elapsed=opened+.75
	check(not g.reply33.ready(g),"second mark expires at 750 ms")
	g.action(0,Vector2.UP)
	tick(40)
	check(not g.hero_hit.has("reply_id") and g.tempo.stamina==83. and g.mana==(16. if job==1 else 24.),"expired reply has no bonus")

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
	for job in 3:
		replace_and_expire(job)
		var normal:float=reflect(job,true)
		var precision:float=reflect(job,false)
		check(absf(precision-normal*(1.2 if job==2 else 1.))<1.1,"reflection damage")
		await process_frame
	for job in 3:
		basilisk(job)
		protected_archer()
		await process_frame
	for i in 3:DirAccess.remove_absolute(ProjectSettings.globalize_path(g.profiles.path(i)))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.profiles.base+".profiles"))
	g.queue_free()
	await process_frame
	print("COUNTER33 ",checks," checks, ",failures," failures")
	quit(int(failures>0))
