extends SceneTree

var game
var failures:=0
var checks:=0
const UP=Vector2.UP
const FORWARD=Vector3.FORWARD
const HZ=1./60.
func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("start")

func check(v:bool,msg:String):
	checks+=1
	if not v:
		push_error(msg)
		failures+=1

func setup(job:int,race:=0):
	game.build.race=race
	game.build.job=job
	game.build.preset()
	game.quest_taken=true
	game.spawn_stage(1)
	game.panel("")
	game.hero.position=Vector3.ZERO
	game.gift=-1
	game.weapon_bonus=0
	game.armor_bonus=0
	for i in 4:
		var f=game.foes[i]
		f.node.position=Vector3(0,0,1.3+i)
		f.hp=500
		f.maximum=500

func tick(count:=1,dt:=HZ):
	for _i in count:
		game.elapsed+=dt
		game.update_hero(dt)
		game.update_ghost(dt)
		game.update_spells(dt)
		game.buffer=maxf(0.,game.buffer-dt)

func melee(job:int,race:int,hz:int):
	setup(job,race)
	var target=game.foes[0]
	var far=game.foes[1]
	var behind=game.foes[2]
	var close=game.foes[3]
	target.node.position=FORWARD*1.48
	far.node.position=FORWARD*3.1
	behind.node.position=-FORWARD*1.2
	close.node.position=FORWARD*.69
	var log_text:=""
	for chain in 3:
		var initial:float=target.hp
		var initial2:float=close.hp
		game.action(0,UP)
		tick(1,1./hz)
		check(game.combo==chain,"combo")
		var touches:=0
		while game.state=="attack":
			var prev:float=target.hp
			tick(1,1./hz)
			if prev!=target.hp:
				touches+=1
				check(game.phase>=game.BLADE_LOCK and game.phase<.75,"outside active window")
		log_text+="%d/%d "%[initial-target.hp,initial2-close.hp]
		check(initial>target.hp and initial2>close.hp,"front/close hit %d %d %d @%d "%[job,race,chain,hz]+log_text)
		check(touches==1,"unique hit per swing")
		check(far.hp==500 and behind.hp==500,"unreachable foe struck")
	check(game.history.size()==3,"all strikes recorded")
	print("job ",job," race ",race," hz ",hz," front/close ",log_text)

func staff():
	setup(1)
	game.foes[0].node.position=FORWARD*5.
	game.foes[1].node.position=FORWARD*6.
	var mana:float=game.mana
	game.action(0,UP)
	tick(16)
	check(game.bolts.is_empty() and game.mana==mana,"early spell fire")
	tick(2)
	check(game.bolts.size()==1 and game.mana==mana-game.SPELL_COST,"spell trigger")
	tick(20)
	var damage:float=500.-game.foes[0].hp
	check(damage>0 and game.foes[1].hp==500,"first victim only")
	game.mana=0.
	game.action(0,UP)
	tick(40)
	var weak:float=500.-game.foes[0].hp-damage
	check(weak>0 and weak<damage and game.mana==0.,"weak cast")
	check(game.history.back().weak,"weak cast recorded")
	game.foes[2].node.position=FORWARD*.8
	game.action(0,UP)
	tick(35)
	check(game.foes[2].hp<500 and game.foes[0].hp==500-damage-weak,"no tunneling from staff")
	print("spell ",damage," weak ",weak)

func powder():
	setup(0)
	var p:Vector2=game.powder_target(UP)
	for i in 4:game.foes[i].node.position=game.floor_pos(p+Vector2.RIGHT*i)
	game.action(5,UP)
	tick(27)
	check(game.powder_cd>6 and game.foes[0].hp==500,"preimpact")
	tick(3)
	check(game.foes[0].hp<game.foes[1].hp and game.foes[1].hp<game.foes[2].hp and game.foes[3].hp==500,"powder falloff")
	game.action(5,UP)
	check(game.powder_mark.is_empty(),"cooldown skipped")
	game.hero.position=Vector3(2.42,0,0)
	var wall:Vector2=game.powder_target(Vector2.RIGHT)
	check(wall.x<game.RAIL and wall.x>2.42,"powder through rail")
	tick(400)
	check(game.powder_cd==0.,"cooldown stuck")
	game.action(5,UP)
	game.reset_combat()
	check(game.powder_mark.is_empty() and game.powder_cd==0.,"stale powder")

func instincts():
	setup(0)
	game.action(0,UP)
	game.attack_held=true
	tick(3)
	game.hud.auto_dir=Vector2.RIGHT
	tick(6)
	check(game.face==Vector2.RIGHT,"failed to redirect before contact")
	game.hud.auto_dir=Vector2.DOWN
	game.move_dir=Vector2.LEFT
	tick(10)
	check(game.face==Vector2.RIGHT,"redirected after commitment")
	check(game.hero.position.x<-.2,"cannot strafe")
	game.attack_held=false
	game.move_dir=Vector2.ZERO
	tick(10)
	game.action(3,UP)
	check(game.ghost!=null,"missing ghost")
	if game.ghost!=null:
		var pos:Vector3=game.ghost.position
		tick(18)
		check(game.ghost!=null and pos.is_equal_approx(game.ghost.position),"wandering ghost")
		tick(32)
		check(game.ghost==null,"ghost not dismissed")
	tick(210)
	check(game.history.is_empty(),"expired memory")
	game.action(2,UP)
	var old:float=game.hp
	game.take_hit(30,null)
	check(game.hp==old,"dodge")
	setup(0)
	var f=game.foes[0]
	f.node.position=FORWARD
	game.action(1,UP)
	game.take_hit(30,f)
	check(f.hp<500 and game.hp==game.max_hp,"front parry")
	f.node.position=-FORWARD
	game.take_hit(30,f)
	check(game.hp<game.max_hp,"rear blocked")

func start():
	game=load("res://world.tscn").instantiate()
	game.save_path="user://arsenal.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	root.add_child(game)
	game.sound.set_enabled(false)
	game.set_process(false)
	game.set_physics_process(false)
	for job in [0,2]:
		for race in 3:
			for hz in [30,60,120]:
				melee(job,race,hz)
				await process_frame
	staff()
	powder()
	instincts()
	game.queue_free()
	await process_frame
	print("ARSENAL ",checks," checks, ",failures," failures")
	quit(1 if failures>0 else 0)
