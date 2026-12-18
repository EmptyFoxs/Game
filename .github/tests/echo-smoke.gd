extends SceneTree

const WORLD = preload("res://world.tscn")
const PROFILE = preload("res://character.gd")
const DT := 1.0 / 60.0
var failed := false
var g

func _initialize():
	OS.set_environment("ECHO_QA","1")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://smoke.cfg"))
	call_deferred("run")

func check(value:bool,label:String):
	if not value:
		failed=true
		push_error(label)

func load_world():
	g=WORLD.instantiate()
	root.add_child(g)
	g.set_process(false)

func unload_world():
	g.sound.set_enabled(false)
	g.queue_free()
	for _i in 6:await process_frame

func create_hero(job:int):
	g.command("new")
	g.draft.race=[2,1,0][job]
	g.draft.job=job
	g.draft.dye=job
	g.draft.preset()
	g.draft.hero_name=["Бран","Арен","Рада"][job]
	g.command("enter")
	check(g.page=="" and g.keeper!=null and g.foes.is_empty(),"Safe start before speaking with the keeper")
	check(g.build.job==job and g.hp==g.max_hp and g.mana==g.max_mana,"Build applied")
	g.command("meet")
	for _i in 90:
		g.step(DT)
		if g.page!="":break
	check(g.page=="oath" and paused,"Reach the keeper")
	g.command("lore")
	check(g.page=="lore" and paused,"Keeper backstory")
	g.command("oath")
	g.command("accept")
	check(g.page=="" and not paused and g.quest_taken and g.keeper==null and g.foes.size()==3,"Start quest on the map")

func check_profile():
	var p=PROFILE.new()
	p.preset()
	check(p.valid() and p.left()==0,"Balanced allocation")
	p.stats=[-1,0,0,0,26]
	check(not p.valid(),"Reject negative values")
	p.preset()
	p.hero_name="  "
	check(not p.valid(),"Reject blank name")
	p.hero_name="Север"
	var mage_power:float=p.damage(true)
	var sword_power:float=p.damage(false)
	var pool:float=p.mana()
	p.adjust(1,-1)
	p.adjust(0,1)
	check(p.damage(true)<mage_power and p.damage(false)>sword_power and p.mana()<pool,"Intellect and strength alter damage and mana")
	var vitality:float=p.health()
	var haste:float=p.attack_speed()
	p.adjust(4,-1)
	p.adjust(2,1)
	check(p.health()<vitality and p.attack_speed()>haste and p.pace()>1.0,"Agility and constitution affect movement, attack and health")

func check_magic():
	create_hero(1)
	var enemy=g.foes[0]
	g.target=enemy
	g.step(DT)
	check(g.cast and g.mana==g.max_mana-g.SPELL_COST,"Cast at range and spend mana")
	for _i in 39:g.step(DT)
	check(enemy.hp<enemy.maximum and g.mana>g.max_mana-g.SPELL_COST,"Ranged damage and mana regeneration")
	g.command("retry")
	g.mana=0
	g.target=g.foes[0]
	g.target.node.position=g.hero.position+Vector3(0,0,-1.45)
	g.step(DT)
	check(g.state=="attack" and not g.cast,"Fallback to melee without mana")

func play_chapter(perk:int):
	create_hero(perk)
	var prev:=-1
	for i in 7200:
		if g.page=="perks":g.command("gift"+str(perk))
		if g.page!="" or g.hp<=0:break
		if g.stage!=prev:
			prev=g.stage
			print(g.build.JOBS[g.build.job]," gift=",perk," step=",i," encounter=",prev+1," health=",g.hp)
			check(g.checkpoint==g.stage,"Checkpoint")
		if g.target==null:g.target=g.nearest(100)
		if g.hp<78:g.action(4)
		if g.elapsed-g.last_hit<.65 and g.history.size()>138:g.action(3)
		for a in g.arrows:
			if not a.reflected and a.p.distance_to(g.xz(g.hero.position))<1.8:g.action(1)
		for foe in g.foes:
			if not foe.dead and foe.wind>foe.duration*.34 and foe.wind<foe.duration*.46 and foe.style!="shot":
				if foe.style=="smash":g.action(2)
				else:g.action(1)
		g.step(DT)
		g.update_camera(DT)
		if i%27==0:await process_frame
	print("End: ",g.page," HP=",g.hp," position=",g.hero.position," chapter seconds=",g.play_time)
	check(g.page=="victory" and g.checkpoint==3 and g.gift==perk,"Reach the victory screen")
	g.command("title")
	g.command("continue")
	check(g.stage==3 and g.foes.size()==1 and g.gift==perk,"Continue boss battle")

func run():
	check_profile()
	load_world()
	check(g.page=="create" and not g.has_save,"First launch opens character creation")
	g.command("enter")
	check(g.page=="create" and not g.has_save,"Reject unspent points")
	check_magic()
	g.command("retry")
	g.command("pause")
	g.command("sound")
	check(g.muted and paused,"Mute in pause menu")
	g.command("sound")
	g.command("shadows")
	check(not g.sun.shadow_enabled,"Shadow settings")
	g.command("shadows")
	g.command("resume")
	g.action(1)
	var shooter=g.foes.back()
	shooter.node.position=g.hero.position+Vector3(0,0,-2.0)
	g.fire(shooter,Vector2.DOWN)
	for _i in 30:g.step(DT)
	check(shooter.dead and g.hp==g.max_hp,"Reflected bolt")
	g.command("retry")
	for _i in 2100:
		g.step(DT)
		if g.page=="dead":break
	check(g.page=="dead","Enemy damage and game over")
	g.command("retry")
	check(g.hp==g.max_hp and g.stage==0 and not paused,"Retry")
	for perk in 3:
		await play_chapter(perk)
	# A cancelled replacement must not overwrite the old hero or the boss checkpoint.
	g.command("title")
	g.command("new")
	g.draft.hero_name="Другой"
	g.command("title")
	await unload_world()
	load_world()
	check(g.page=="title" and g.has_save,"Show continue on restart")
	g.command("continue")
	check(g.build.hero_name=="Рада" and g.build.race==0 and g.build.job==2 and g.build.dye==2,"Restore the saved hero after cancellation")
	check(g.stage==3 and g.gift==2 and g.quest_taken and g.build.stats==PROFILE.BUILDS[2],"Restore quest, gift, stats and last encounter")
	await unload_world()
	await create_timer(.25).timeout
	quit(1 if failed else 0)
