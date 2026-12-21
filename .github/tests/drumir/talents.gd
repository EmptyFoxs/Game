extends SceneTree

var g
var failed:=0
var checks:=0
const UP=Vector2.UP
const FORWARD=Vector3.FORWARD

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("start")

func check(pass_test:bool,what:String):
	checks+=1
	if not pass_test:
		failed+=1
		push_error(what)

func open_game():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://class_paths_qa.cfg"
	root.add_child(g)
	g.sound.set_enabled(false)
	g.set_process(false)
	g.set_physics_process(false)
	await process_frame

func tap(cmd:String):
	await process_frame
	await process_frame
	check(g.hud.zones.has(cmd),"Missing button "+cmd)
	if not g.hud.zones.has(cmd):return
	var rect:Rect2=g.hud.zones[cmd]
	check(Rect2(Vector2.ZERO,g.hud.size).encloses(rect),"Clipped "+cmd)
	for other in g.hud.zones:
		if other!=cmd:
			check(not rect.intersects(g.hud.zones[other]),"Overlap "+cmd+" and "+other)
	for pressed in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.pressed=pressed
		e.index=0
		e.position=rect.get_center()
		g.hud._input(e)

func menu():
	await tap("talents")
	check(g.page=="talents" and paused,"City opens path screen and suspends the world")
	await tap("talent_back")
	check(g.page=="" and g.in_city and not paused,"Return to city")
	await tap("pause")
	await tap("sheet")
	await tap("talents")
	check(g.page=="talents" and paused,"Character sheet opens paths")
	await tap("talent_back")
	check(g.page=="sheet" and paused,"Return to sheet")
	await tap("talents")
	var p=g.paths
	check(p.selected==-1 and p.available()==0,"No default perk")
	await tap("talent_path0")
	check(p.selected==0 and p.active()==0,"Free first choice")
	g.command("talent_add1")
	check(p.rank(1)==0,"No points on level 1")
	for i in range(1,10):
		g.town.data.xp=g.town.Growth.threshold(i+1)
		check(p.available()==1,"Level earned a point")
		g.command("talent_add%d"%((i-1)/3))
		check(p.available()==0,"Point charged")
	check(p.rank(0)==3 and p.rank(1)==3 and p.rank(2)==3,"Rank caps")
	await tap("talent_sub0")
	check(p.available()==1,"Refund single rank")
	await tap("talent_add0")
	await tap("talent_path1")
	check(p.active()==1 and p.available()==9,"Swap branch")
	await tap("talent_add1")
	await tap("talent_add1")
	await tap("talent_none")
	check(p.active()==-1 and p.swing_speed()==1.,"No active branch")
	await tap("talent_path0")
	check(p.rank(0)==3 and p.available()==0,"Restore first branch")
	await tap("talent_path1")
	g.queue_free()
	await process_frame
	await open_game()
	p=g.paths
	check(g.has_save and p.active()==1 and p.rank(1)==2 and p.available()==7,"Real disk save roundtrip")
	g.panel("talents")
	await tap("talent_reset")
	check(p.available()==9 and p.rank(1)==0,"Reset current branch")
	await tap("talent_path0")
	check(p.available()==0 and p.rank(0)==3,"Other branch unaffected")
	var old:=ConfigFile.new()
	p.read_save(old)
	check(p.active()==-1,"Legacy profile")
	old.set_value("talents","branch",1)
	old.set_value("talents","job",0)
	old.set_value("talents","p10",30)
	old.set_value("talents","p11",3)
	old.set_value("talents","p12",-2)
	g.town.data.xp=g.town.Growth.threshold(5)
	p.read_save(old)
	check(p.rank(0)==3 and p.rank(1)==1 and p.rank(2)==0,"Sanitise save")
	g.build.job=2
	p.read_save(old)
	check(p.active()==-1,"Ignore mismatched class")

func setup(id:int):
	g.town.fresh()
	g.paths.fresh()
	g.build.race=0
	g.build.job=id/2
	g.build.preset()
	g.quest_taken=true
	g.spawn_stage(1)
	g.hero.position=Vector3.ZERO
	g.gift=-1
	g.weapon_bonus=0.
	g.armor_bonus=0.
	for i in 4:
		var f=g.foes[i]
		f.node.position=Vector3(0,0,1.3+i)
		f.hp=500
		f.maximum=500
	g.town.data.xp=g.town.Growth.threshold(10)
	g.panel("talents")
	g.command("talent_path%d"%(id%2))
	for perk in 3:
		for points in 3:g.command("talent_add%d"%perk)
	g.panel("")
	g.command("talent_none")
	check(g.paths.active()==id and g.paths.available()==0,"Only change paths on their page")
	return g.foes[0]

func tick(count:int):
	for i in count:
		g.elapsed+=1./60.
		g.update_hero(1./60.)
		g.update_ghost(1./60.)
		g.update_spells(1./60.)
		g.buffer=maxf(0.,g.buffer-1./60.)

func bastion():
	var first=setup(0)
	first.node.position=FORWARD
	g.hp-=70.
	var before:float=g.hp
	g.action(1,UP)
	g.take_hit(30,first)
	check(g.hp==before+12,"Bastion heals")
	check(first.hp==420,"Bastion counters")
	check(g.foes[1].stun>=.7 and g.foes[3].stun==0.,"Parry burst radius")
	before=g.hp
	g.take_hit(100,null,true)
	check(g.hp==before-88.,"Damage reduction")

func breaker():
	var first=setup(1)
	first.node.position=FORWARD*1.48
	var normal:float=.46/g.build.attack_speed()
	g.action(0,UP)
	tick(1)
	check(g.length_sec<normal,"Faster swings")
	for i in 3:
		if i>0:
			g.action(0,UP)
			tick(1)
		while g.state=="attack":tick(1)
	check(g.combo==2 and first.stun>=.8 and first.shove.length()>5.,"Third blow knocks away")
	check(first.hp==500-roundi(32.*g.build.damage(false))-roundi(35.*g.build.damage(false))-roundi(54.*g.build.damage(false)*1.36),"Breaker bonus only on third")
	first.kind="boss"
	check(is_equal_approx(g.paths.blade_damage(first,0,false,100.),112.),"Anti-boss perk")

func storm():
	var first=setup(2)
	first.node.position=FORWARD*5.
	g.foes[1].node.position=FORWARD*5.+Vector3.RIGHT*2.7
	g.foes[2].node.position=FORWARD*5.+Vector3.LEFT*2.95
	g.action(0,UP)
	tick(43)
	check(first.hp<500 and g.foes[1].hp==500-roundi(34.*g.build.damage(true)*.6),"Storm splash")
	check(g.foes[2].hp==500,"Storm splash falloff limit")
	g.mana=0.
	var old:float=g.foes[1].hp
	g.action(0,UP)
	tick(43)
	check(g.foes[1].hp==old,"No splash for weak spell")
	g.impact_time=0.
	g.step(1./60.)
	check(is_equal_approx(g.mana,(2.+g.build.stats[3]+3.)/60.),"Storm regeneration")
	first.node.position=FORWARD*.8
	g.foes[1].node.position=FORWARD*1.4
	g.mana=g.max_mana
	g.action(0,UP)
	tick(40)
	check(g.foes[1].hp<old,"Close-range splash")

func shade():
	var first=setup(3)
	first.node.position=FORWARD*4.
	g.cooldown[3]=3.
	g.action(0,UP)
	tick(45)
	check(is_equal_approx(g.cooldown[3],2.4),"Shade recovers shadow")
	var before:float=first.hp
	g.mana=0.
	g.launch_spell(g.hero,UP,0,true)
	tick(20)
	check(g.mana==11.,"Shadow restores mana")
	check(first.hp==before-roundi(34.*g.build.damage(true)*.72*1.54),"Shadow extra damage")

func blood():
	var first=setup(4)
	first.node.position=FORWARD*1.4
	g.hp-=45.
	var before:float=g.hp
	first.hp=249
	g.action(0,UP)
	tick(40)
	check(g.hp==before+10,"Blood heals")
	check(first.hp==249-roundi(28.*g.build.damage(false)*1.3),"Blood extra damage")
	check(g.paths.blade_damage(first,0,true,50.)==50. and g.hp==before+10,"Echo cannot double leech")
	first.hp=250
	check(g.paths.blade_damage(first,0,false,50.)==50. and g.hp==before+10,"Strict health threshold")

func demolition():
	var first=setup(5)
	var at:Vector2=g.powder_target(UP)
	first.node.position=g.floor_pos(at)
	g.action(5,UP)
	tick(31)
	check(first.hp==500-roundi(67.*1.3) and first.stun>=1.26,"Powder bonus and stun")
	first.node.position=FORWARD*1.4
	var before:float=g.powder_cd
	g.action(0,UP)
	tick(40)
	check(is_equal_approx(g.powder_cd,before-.7-40./60.),"Blade charges powder")
	g.paths.fresh()
	check(g.paths.selected==-1 and g.paths.powder_damage(100.)==100.,"Fresh hero")

func start():
	var wh:=OS.get_environment("SIZE").split("x")
	if wh.size()==2:root.size=Vector2i(int(wh[0]),int(wh[1]))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://class_paths_qa.cfg"))
	await open_game()
	g.draft.job=0
	g.draft.preset()
	g.command("enter")
	await menu()
	for suite in [bastion,breaker,storm,shade,blood,demolition]:
		suite.call()
		await process_frame
	g.queue_free()
	await process_frame
	print("TALENTS ",checks," checks, ",failed," failures")
	quit(1 if failed>0 else 0)
