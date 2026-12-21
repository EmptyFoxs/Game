extends SceneTree

# Covers live input through Paths, damage, line of sight, combo order and
# transient meshes. No frame timing or random damage rolls are required.
var g
var paths
var fx
var checks:=0
var failed:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("start")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)

func setup():
	g.spawn_stage(1)
	g.hero.position=Vector3.ZERO
	g.weapon_bonus=0.
	g.gift=-1
	g.panel("")
	var xs:=[1.1,-1.3,2.,2.7]
	for i in 4:
		var f=g.foes[i]
		f.node.position=Vector3(xs[i],0,0)
		f.hp=5000
		f.maximum=5000
	paths.selected=0
	g.update_camera(1.)

func events(type:String)->Array:
	return g.effects.filter(func(e):return e.type==type)

func draw_spells():
	for quality in [0,2]:
		g.quality=quality
		fx._process(.016)
		check(fx.arcana.mesh.get_surface_count()==1,"All active spells share one surface at quality %d"%quality)
		check(not fx.arcana.drawing,"Mesh submit finished")

func chain_combo():
	setup()
	var foes:Array=g.foes
	var hp:=5000
	var power:float=paths.power()
	var a=foes[0]
	var b=foes[1]
	check(paths.skill_id(0)==2 and paths.skill_id(1)==15,"Storm mage starter moves")
	check(paths.cast(0) and not paths.cast(0),"Cast chain once")
	var links:=events("lightning")
	check(links.size()==3 and events("steel").is_empty() and events("starlight").is_empty(),"Three lightning links, no sword strokes")
	if links.size()!=3:return
	check(links[0].from.is_equal_approx(g.hero.cast_origin()),"Arc starts at staff crystal")
	var prev=g.hero
	for i in 3:
		var f=foes[[0,2,3][i]]
		check(links[i].target==f.node and links[i].source==prev and links[i].hop==i,"Each hop chooses the nearest unvisited foe")
		check(f.hp==hp-roundi(52.*power) and paths.arts.charged(f),"52 damage and charge per target")
		prev=f.node
	check(b.hp==hp and not paths.arts.charged(b),"Unstruck enemy not charged")
	check(paths.empowered_ray(),"Charged target enables combo indicator")
	g.hero.position.z=10.
	check(not paths.empowered_ray(),"Out of range turns indicator off")
	g.hero.position.z=0.
	g.mana=13.
	check(not paths.empowered_ray(),"Insufficient mana turns indicator off")
	g.mana=g.max_mana-22
	a.node.position.z+=.45
	draw_spells()
	check(links[0].to.is_equal_approx(links[1].from) and is_equal_approx(links[0].to.z,.45),"Hops follow moving targets")
	b.node.position.x=-.5
	paths.tick(2.99)
	check(paths.cast(1) and not paths.cast(1),"Cast ray within last frame of charge")
	var rays:=events("starlight")
	check(rays.size()==1 and rays[0].charged and rays[0].target==a.node,"Prefer nearest charged foe")
	check(a.hp==hp-roundi(52.*power)-roundi(80.*power) and b.hp==hp,"80 damage on the one charged target")
	check(not paths.arts.charged(a) and paths.arts.charged(foes[2]),"Only one charge consumed")
	check(not paths.empowered_ray(),"Cooldown turns indicator off")
	check(g.mana==g.max_mana-36 and paths.cd[0]>0. and paths.cd[1]>0.,"Costs and independent cooldowns")
	draw_spells()
	paths.tick(.02)
	check(paths.arts.conductors.is_empty(),"Charges expire after three seconds of combat")
	g.panel("pause")
	fx._process(.016)
	check(fx.arcana.mesh.get_surface_count()==0,"Spells hide behind menus")
	g.panel("")
	draw_spells()

func visibility():
	setup()
	var first=g.foes[0]
	var second=g.foes[1]
	g.hero.position=Vector3(0,0,6.25)
	first.node.position=Vector3(0,0,5.65)
	second.node.position=Vector3(4,0,6.26)
	for i in [2,3]:g.foes[i].node.position=Vector3(0,0,-11)
	check(g.clear_path(g.xz(g.hero.position),g.xz(second.node.position)) and not g.clear_path(g.xz(first.node.position),g.xz(second.node.position)),"Bridge rail blocks only the second leg")
	check(paths.cast(0) and events("lightning").size()==1 and second.hp==5000,"No arc through rail")
	paths.tick(3.)
	check(not paths.empowered_ray(),"Expired charge turns indicator off")
	check(paths.cast(1) and events("starlight").size()==1 and not events("starlight")[0].charged,"Uncharged after expiry")
	check(first.hp==5000-roundi(52.*paths.power())-roundi(64.*paths.power()),"Standard ray hits for 64")
	setup()
	for f in g.foes:f.node.position=Vector3(0,0,8.1)
	check(not paths.cast(0) and not paths.cast(1) and g.mana==g.max_mana and g.effects.is_empty(),"No targets outside ranges")
	g.foes[0].node.position.z=7.5
	check(not paths.cast(0) and paths.cast(1) and g.mana==g.max_mana-14,"Eight-metre ray reaches beyond chain")
	setup()
	g.foes[0].hp=1
	check(paths.cast(0) and g.foes[0].dead and not paths.arts.charged(g.foes[0]),"Dead first foe cannot store charge")
	check(events("lightning").size()==3 and paths.cast(1) and events("starlight")[0].target==g.foes[2].node,"Next valid charged foe gets the ray")
	draw_spells()
	setup()
	check(paths.arts.conductors.is_empty() and g.effects.is_empty(),"Stage change clears transient state")
	paths.selected=2
	check(paths.cast(0) and events("hoarfrost").size()==4 and events("steel").is_empty(),"Frost uses crystals rather than the beam")
	check(is_equal_approx(g.foes[0].stun,2.4),"Frost keeps its original stun")
	draw_spells()
	g.spawn_stage(3)
	g.hero.position=g.foes[0].node.position+Vector3.RIGHT
	check(paths.cast(0) and events("hoarfrost").size()==1 and g.foes[0].stun==0.,"Boss is not frozen")
	draw_spells()

func start():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://spellcraft_"+str(Time.get_ticks_usec())+".cfg"
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.command("enter")
	g.town.fresh()
	g.town.data.xp=g.town.Growth.threshold(13)
	g.build.job=1
	g.build.preset()
	g.quest_taken=true
	paths=g.paths
	paths.fresh()
	for child in g.hud.get_parent().get_children():
		if child.get_script()==g.Fx:fx=child
	check(fx!=null,"Live effects overlay")
	if fx!=null:
		chain_combo()
		visibility()
	g.queue_free()
	await process_frame
	print("SPELLCRAFT ",checks," checks, ",failed," failed")
	quit(1 if failed else 0)
