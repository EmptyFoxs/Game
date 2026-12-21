extends SceneTree

var g
var p
var checks:=0
var failed:=0
var used:={}
var save_path:="user://mastery_"+str(Time.get_ticks_usec())+".cfg"

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("start")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)

func spawn():
	g=load("res://world.tscn").instantiate()
	g.save_path=save_path
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	p=g.paths
	await process_frame

func tap(key:String):
	await process_frame
	await process_frame
	var zones:Dictionary=g.hud.zones
	check(zones.has(key),"Missing "+key)
	if not zones.has(key):return
	var rect:Rect2=zones[key]
	check(Rect2(Vector2.ZERO,g.hud.size).encloses(rect),"Clip "+key)
	for other in zones:
		if other!=key:check(not rect.intersects(zones[other]),"Overlap %s and %s"%[key,other])
	for down in [true,false]:
		var event=InputEventScreenTouch.new()
		event.index=1
		event.position=rect.get_center()
		event.pressed=down
		g.hud._input(event)

func progress():
	g.command("enter")
	await tap("bag_open")
	await tap("bag_paths")
	check(g.page=="talents" and g.path_return=="bag","Open from city satchel")
	await tap("talent_back")
	check(g.page=="bag","Return to satchel")
	await tap("bag_back")
	await tap("talents")
	await tap("talent_path2")
	check(p.active()==p.FROST and p.equipped(0) and not p.equipped(1),"Begin as a cryomancer")
	check(not p.can_fight() and not p.cast(0),"Peaceful city")
	await tap("talent_spells")
	g.command("talent_slot1")
	g.command("talent_skill3")
	check(p.socket==0 and p.skill_id(0)==p.FROST,"Level lock")
	await tap("talent_skill1")
	check(p.skill_id(0)==15,"Replace starter")
	g.town.data.xp=200
	check(p.equipped(1) and p.skill_id(1)==p.FROST,"Unlock second slot")
	await tap("talent_slot1")
	await tap("talent_skill1")
	check(p.skill_id(0)==p.FROST and p.skill_id(1)==15,"Swap two skills")
	g.town.data.xp=10000
	await tap("talent_skill3")
	check(p.skill_id(1)==17,"Equip fourth move")
	await tap("talent_stats")
	for k in 3:
		for i in 6:g.command("talent_add"+str(k))
	check(p.cap()==5 and p.available()==0 and p.points[2]==[5,5,5],"Late game ranks")
	await tap("talent_path3")
	check(p.skill_id(0)==p.SAGE and p.skill_id(1)==15 and p.available()==15,"Independent allocations")
	await tap("talent_add0")
	await tap("talent_path2")
	check(p.points[2]==[5,5,5] and p.skill_id(1)==17,"Previous choices remembered")
	g.queue_free()
	await process_frame
	await spawn()
	check(p.active()==p.FROST and p.skill_id(1)==17 and p.points[3]==[1,0,0],"Disk roundtrip")
	var cfg:=ConfigFile.new()
	cfg.set_value("talents","job",1)
	cfg.set_value("talents","branch",1)
	cfg.set_value("talents","p10",3)
	p.read_save(cfg)
	check(p.active()==p.SHADE and p.rank(0)==3 and p.skill_id(0)==p.SHADE,"Legacy talent file")
	cfg.set_value("talents","s10",2)
	cfg.set_value("talents","s11",2)
	cfg.set_value("talents","p10",999)
	p.read_save(cfg)
	check(p.rank(0)==5 and p.loadout[1]==[0,1,2,4],"Reject duplicate slots and invalid ranks")

func prepare(job:int):
	g.town.fresh()
	g.town.data.xp=10000
	g.build.job=job
	g.build.preset()
	p.fresh()
	g.quest_taken=true
	g.spawn_stage(1)
	g.hero.position=Vector3.ZERO
	g.armor_bonus=0.
	g.weapon_bonus=0.
	g.gift=-1
	g.panel("")
	g.hp=g.max_hp*.45
	g.mana=g.max_mana
	for i in g.foes.size():
		var f=g.foes[i]
		f.node.position=Vector3(0,0,1.3+i*.72)
		f.hp=5000
		f.maximum=5000

func move_test(branch:int,index:int):
	p.selected=branch
	p.reset_combat()
	p.loadout[branch]=[index,1 if index!=1 else 0]
	var id:int=p.skill_id(0)
	var label:String=p.skill_name(0)
	var f=g.foes[0]
	var old:float=f.hp
	var old_health:float=g.max_hp*.45
	g.hp=old_health
	g.mana=g.max_mana*.6
	g.cooldown[1]=5.
	g.cooldown[2]=5.
	g.cooldown[3]=5.
	g.powder_cd=6.
	g.invulnerable=0.
	g.counter_time=0.
	check(p.can_fight() and p.equipped(0) and not label.is_empty(),"Ready "+label)
	check(p.cast(0),"Cast "+label)
	used[id]=true
	check(not p.cast(0) and p.cd[0]>0. and p.cd[1]==0.,"Personal recovery "+label)
	if id in [1,2,4,5,7,8,13,15,16,18,20]:check(f.hp<old,"Damage "+label)
	if id in [0,17,19]:check(g.invulnerable>1.,"Protection "+label)
	match id:
		0:check(g.cooldown[1]==0.,"Shield ready")
		1,8:check(f.stun>1.,"Disabled foes")
		2:check(g.foes[2].hp<5000,"Third lightning arc")
		3:check(p.outgoing(f,100.)>139. and g.cooldown[3]==0.,"Mark and summon")
		4,20:check(g.hp>old_health,"Life gained")
		5:check(g.powder_cd==0.,"Powder recovered")
		6:
			p.tick(1.)
			check(g.hp>old_health,"Regeneration")
		9:check(g.mana>g.max_mana*.9 and p.outgoing(f,100.)>129.,"Mana and power")
		10:check(g.cooldown[2]==0. and g.counter_time>0.,"Feint")
		11:
			p.tick(.5)
			check(f.hp<old,"Poison")
		12:check(is_equal_approx(p.received(100.),55.),"Armor")
		13:check(f.shove.y<0.,"Pull")
		14:check(p.swing_speed()>1.2,"Haste")
		17:check(g.cooldown[3]==0.,"Summon recovered")
	p.tick(30.)
	check(p.cd[0]==0. and is_equal_approx(p.received(100.),100.),"Recovery "+label)
	check(p.arts.poison_steps==0 and p.arts.exposed==0.,"Temporary effects expire")

func start():
	var wh:=OS.get_environment("SIZE").split("x")
	if wh.size()==2:root.size=Vector2i(int(wh[0]),int(wh[1]))
	await spawn()
	await progress()
	for job in 3:
		prepare(job)
		for branch in 4:move_test(branch,0)
		for slot in range(1,4):move_test(0,slot)
	check(used.size()==21,"All skills cast")
	prepare(0)
	p.selected=2
	await tap("mastery0")
	check(p.cd[0]>0. and p.arts.regen>0.,"Cast from touch HUD")
	var hp:float=g.hp
	var remaining:float=p.cd[0]
	g.step(1./60.)
	check(g.hp>hp and p.cd[0]<remaining,"Effects and recovery on combat clock")
	await tap("mastery1")
	check(p.cd[1]>0. and p.arts.ward>0.,"Second move remains available")
	await tap("bag_open")
	await tap("bag_paths")
	await tap("talent_spells")
	await tap("talent_skill2")
	await tap("talent_slot1")
	await tap("talent_skill0")
	await tap("talent_back")
	await tap("bag_back")
	check(p.skill_id(1)==p.BANNER and p.cd[1]>0. and not p.cast(1),"Rebinding keeps recovery")
	prepare(1)
	p.selected=2
	p.points[2]=[5,5,5]
	var first=g.foes[0]
	first.stun=0.
	p.on_bolt(first,30.,false,false)
	check(first.stun>=1. and p.outgoing(first,100.)>129.,"Frost fracture combination")
	g.mana=0.
	check(not p.cast(0) and p.cd[0]==0.,"No mana")
	g.mana=g.max_mana
	for foe in g.foes:foe.node.position=Vector3(0,0,14.)
	check(not p.cast(0) and p.cd[0]==0. and g.mana==g.max_mana,"No target")
	g.panel("pause")
	check(not p.cast(1),"No casting during menus")
	g.panel("")
	p.selected=3
	g.trail.begin()
	check(g.trail.active and p.can_fight() and p.cast(0),"Chronicle skills")
	g.wild.enter(g.wild.START)
	check(g.wild.active and p.can_fight() and p.cast(0),"Open world skills")
	g.locals.enter(28,"city")
	check(not p.can_fight() and not p.cast(0),"No combat inside a peaceful town")
	g.locals.enter(28,"dungeon")
	check(g.locals.hostile() and p.can_fight() and p.cast(0),"Dungeon skills")
	g.locals.enter(28,"city")
	g.start_siege(28,true)
	check(g.siege.active and p.can_fight() and p.cast(0),"Siege skills")
	g.queue_free()
	await process_frame
	print("MASTERY ",checks," checks, ",failed," failed, ",used.size()," unique skills")
	quit(1 if failed>0 else 0)
