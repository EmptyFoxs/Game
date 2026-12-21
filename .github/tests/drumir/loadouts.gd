extends SceneTree
var g
var p
var errors:=[]
var checks:=0
var uid:="user://loadout-"+str(Time.get_ticks_usec())+".cfg"

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func test(ok:bool,label:String):
	checks+=1
	if not ok:
		errors.append(label)
		if errors.size()<8:push_error(label)

func setup():
	g=load("res://world.tscn").instantiate()
	g.save_path=uid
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
	test(zones.has(key),"missing "+key)
	if not zones.has(key):return
	for name in zones:
		test(Rect2(Vector2.ZERO,g.hud.size).encloses(zones[name]),"bounds "+name)
		for other in zones:
			if name<other:test(not zones[name].intersects(zones[other]),"overlap "+name+" "+other)
	var center:Vector2=zones[key].get_center()
	for down in [true,false]:
		var event=InputEventScreenTouch.new()
		event.index=0
		event.position=center
		event.pressed=down
		g.hud._input(event)

func menus():
	g.command("enter")
	await tap("talents")
	await tap("talent_path0")
	await tap("talent_traits")
	await tap("talent_trait0")
	test(p.has_trait(0),"passive on level 1")
	g.command("talent_slot1")
	g.command("talent_trait5")
	test(p.traits[0]==[0,-1] and p.socket==0,"locked second trait and skill")
	await tap("talent_remove")
	test(not p.has_trait(0),"clear passive")
	g.town.data.xp=g.town.Growth.threshold(20)
	await tap("talent_trait2")
	await tap("talent_slot1")
	await tap("talent_leaf1")
	await tap("talent_trait5")
	test(p.has_trait(2) and p.has_trait(8),"bind common and mage abilities")
	await tap("talent_slot0")
	await tap("talent_trait5")
	test(p.traits[0]==[5,2],"passive swap")
	await tap("talent_spells")
	await tap("talent_leaf1")
	await tap("talent_slot1")
	await tap("talent_skill6")
	test(p.skill_id(0)==2 and p.skill_id(1)==26,"storm and nova")
	await tap("talent_kit1")
	test(p.traits[0]==[3,-1] and p.skill_id(1)==24,"independent second loadout")
	await tap("talent_leaf2")
	await tap("talent_skill8")
	test(p.skill_id(0)==8,"ice skill without changing path")
	await tap("talent_traits")
	await tap("talent_trait1")
	var cfg=ConfigFile.new()
	test(cfg.load(uid)==OK,"read saved kits")
	p.fresh()
	p.read_save(cfg)
	test(p.kit[0]==1 and p.skill_id(0)==8 and p.has_trait(1),"kit II on disk")
	await tap("talent_spells")
	await tap("talent_kit0")
	test(p.kit[0]==0 and p.traits[0]==[5,2] and p.skill_id(1)==26,"kit I on disk")
	cfg.set_value("talents","t000",3)
	cfg.set_value("talents","t001",3)
	cfg.set_value("talents","r00",456)
	p.read_save(cfg)
	test(p.traits[0]==[3,-1] and p.spare_moves[0].slice(0,2)==[0,1],"corrupt entries")
	await tap("talent_back")

func combat(job:int):
	g.build.job=job
	g.build.preset()
	g.town.data.xp=g.town.Growth.threshold(23)
	g.quest_taken=true
	g.spawn_stage(1)
	g.panel("")
	g.hero.position=Vector3.ZERO
	g.mana=g.max_mana
	g.hp=g.max_hp*.6
	p.fresh()
	p.selected=0
	for i in g.foes.size():
		var f=g.foes[i]
		f.node.position=Vector3(0,0,1.3+i*.64)
		f.hp=4000.
		f.maximum=4000.
		f.wind=0.
	for branch in 4:
		p.selected=branch
		var ids:={}
		for n in 10:
			var id:int=p.id_for(n)
			test(p.unlocked(n) and id>=0 and id<30,"ten active moves")
			ids[id]=true
		test(ids.size()==10,"distinct list")
		for j in 3:
			var id:int=p.id_for(7+j)
			test(id<12 and id!=p.active(),"borrowed "+str(id))
			p.loadout[branch]=[7+j,1]
			p.reset_combat()
			g.mana=g.max_mana
			test(p.cast(0),"cross path "+str(id))
		p.loadout[branch]=[0,1]
	p.selected=0
	p.reset_combat()
	g.mana=g.max_mana
	var f=g.foes[0]
	var a=p.instinct
	p.traits[0]=[0,1]
	g.hp=g.max_hp*.2
	test(is_equal_approx(p.received(100.),80.),"low health guard")
	a.kill(p)
	a.kill(p)
	test(is_equal_approx(g.hp,g.max_hp*.27),"kill healing cooldown")
	a.tick(6.)
	a.kill(p)
	test(is_equal_approx(g.hp,g.max_hp*.34),"heal rearmed")
	p.traits[0]=[2,3]
	g.mana=0.
	if job==0:
		g.cooldown[2]=2.
		p.on_parry()
		test(g.mana==10. and g.cooldown[2]==1.,"parry")
		p.traits[0]=[4,5]
		f.wind=.25
		p.cd=[3.,3.,3.,3.]
		test(is_equal_approx(p.blade_damage(f,2,false,100.),122.),"intercept")
		p.blade_damage(g.foes[1],2,false,20.)
		test(is_equal_approx(p.cd[0],2.2),"one recovery per swing")
	elif job==1:
		for i in 3:a.bolt(p,false,false)
		test(g.mana==12.,"mana cycle")
		p.traits[0]=[4,5]
		f.stun=.7
		p.cd=[3.,3.,3.,3.]
		a.bolt(p,true,false)
		a.bolt(p,true,false)
		test(p.cd[0]==2.,"echo")
		test(a.bolt_power(p,f,100.,false,false)==130. and a.bolt_power(p,f,100.,true,false)==100.,"winter echo")
		g.mana=g.max_mana
		p.reset_combat()
		p.traits[0]=[2,3]
		p.loadout[0]=[0,6]
		test(p.cast(0) and p.empowered_ray(26),"lightning leads to nova")
		var prior:float=p.cd[0]
		test(p.cast(1) and is_equal_approx(p.cd[0],prior-2.),"two-skill combo")
		p._kit(1)
		test(p.cd[2]>0. and not p.cast(2),"cooldown across kits")
		p._kit(0)
		test(not p.cast(1),"return cooldown")
	else:
		g.powder_cd=3.
		a.dodge(p)
		test(g.mana==8. and g.powder_cd==1.,"evade")
		p.traits[0]=[4,5]
		for n in 3:
			test(is_equal_approx(a.blade(p,f,0,100.),140. if n==2 else 100.),"third strike")
		p.arts.poison=f
		p.arts.poison_steps=3
		test(a.blade(p,f,1,100.)==125.,"poison")
		a.tick(4.1)
		test(a.blade(p,f,1,100.)==125.,"duel timeout")
	p.reset_combat()
	test(a.flash.is_empty() and a.locks.is_empty() and a.last_move==-1,"clear at end")

func run():
	await setup()
	await menus()
	for j in 3:combat(j)
	g.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(uid))
	print("LOADOUTS ",checks," checks, errors ",errors.slice(0,10))
	quit(0 if errors.is_empty() else 1)
