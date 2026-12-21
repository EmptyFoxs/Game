extends SceneTree

# Route every cast through the real loadout. Keep the scene paused between
# samples so collision, range and exact damage assertions are deterministic.
var g
var p
var fx
var checks:=0
var failed:=0
const BASE:=5000
const STEP:=1./60.

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)

func prepare(id:int,branch:=0):
	g.town.fresh()
	g.town.data.xp=g.town.Growth.threshold(13)
	g.build.job=(id-21)/3
	g.build.preset()
	g.quest_taken=true
	p.fresh()
	g.spawn_stage(1)
	g.panel("")
	g.hero.position=Vector3.ZERO
	g.weapon_bonus=0.
	g.gift=-1
	g.mana=g.max_mana
	g.hp=g.max_hp
	for i in g.foes.size():
		var f=g.foes[i]
		f.node.position=Vector3(.0,0.,1.1+i*1.29)
		f.hp=BASE
		f.maximum=BASE
	p.selected=branch
	p.loadout[branch]=[4+(id-21)%3,0]
	g.update_camera(1.)
	return g.foes[0]

func events(id:int)->Array:
	return g.effects.filter(func(e):return e.type=="technique" and e.id==id and e.life>0.)

func damage(f,base:float)->bool:
	return f.hp==BASE-roundi(base*p.power())

func draw(id:int):
	for quality in [0,2]:
		g.quality=quality
		fx._process(STEP)
		check(fx.arcana.mesh.get_surface_count()==1 and not fx.arcana.drawing,"single surface %d / %d"%[id,quality])

func all_moves():
	var labels:={}
	for id in range(21,30):
		prepare(id)
		var index:int=p.loadout[0][0]
		var level:int=[3,7,12][index-4]
		var label:String=p.Arts.MOVES[id][0]
		check(not labels.has(label),label)
		labels[label]=true
		var threshold:int=g.town.Growth.threshold(level)
		g.town.data.xp=threshold-1
		check(not p.equipped(0) and not p.cast(0),"locked "+label)
		g.town.data.xp=threshold
		check(p.equipped(0) and p.skill_id(0)==id and p.skill_name(0)==label,"unlock "+label)
		check(p.skill_tint(0)==p.Arts.COLORS[id],"tint "+label)
		g.mana=p.cost(0)-1.
		check(not p.cast(0) and p.cd[0]==0.,"insufficient mana "+label)
		g.mana=g.max_mana
		if p.Arts.MOVES[id][4]>0.:
			for f in g.foes:f.node.position.z=12.
			check(not p.cast(0) and p.cd[0]==0. and g.mana==g.max_mana and events(id).is_empty(),"no target "+label)
			g.foes[0].node.position.z=1.4
		check(p.cast(0) and not p.cast(0),"single cast "+label)
		check(g.mana==g.max_mana-p.cost(0) and p.cd[0]==p.delay(0) and p.cd[1]==0.,"cost and recovery "+label)
		var effects:=events(id)
		check(effects.size()==1 and effects[0].color==p.skill_tint(0),"signature "+label)
		if effects.is_empty():continue
		effects[0].life=effects[0].max*.72
		draw(id)
		g.panel("pause")
		fx._process(STEP)
		check(fx.arcana.mesh.get_surface_count()==0,"hide on pause "+label)
		g.panel("")
		draw(id)

func guardian():
	var f=prepare(21)
	g.cooldown[1]=.72
	f.wind=.64
	check(p.cast(0) and damage(f,40.) and f.stun==1.1 and f.wind==0.,"ram interrupts")
	check(g.cooldown[1]==0. and f.shove.y>7.,"ram recoil")
	f=prepare(22)
	f.stun=.53
	g.foes[1].node.position.x=1.42
	check(p.cast(0) and damage(f,68.) and damage(g.foes[2],45.) and damage(g.foes[3],45.),"sickle clips a row with stun bonus")
	check(g.foes[1].hp==BASE,"sickle width")
	prepare(22)
	check(p.cast(0) and damage(g.foes[2],45.) and g.foes[3].hp==BASE,"sickle three-target cap")
	prepare(23)
	g.hp=g.max_hp*.5
	check(p.cast(0) and g.hp==g.max_hp*.5 and is_equal_approx(p.received(100.),55.),"redoubt strict half-health threshold")
	p.tick(4.)
	check(is_equal_approx(p.received(100.),100.),"redoubt expiry")
	prepare(23)
	g.hp=g.max_hp*.4
	check(p.cast(0) and is_equal_approx(g.hp,g.max_hp*.6),"redoubt heal")

func caster():
	var f=prepare(24)
	check(p.cast(0) and damage(f,45.) and is_equal_approx(f.stun,1.4),"ice spear")
	f=prepare(24)
	f.stun=.21
	check(p.cast(0) and is_equal_approx(f.stun,2.4),"ice spear on disabled foe")
	f=prepare(25)
	check(p.cast(0) and f.hp==BASE,"no damage before launch")
	p.tick(.47)
	check(damage(f,26.) and p.arts.orbit.remaining==2 and events(25).size()==2,"first sphere")
	draw(25)
	f.dead=true
	p.tick(.72)
	check(damage(g.foes[1],26.) and p.arts.orbit.remaining==1,"second sphere chooses a live enemy")
	p.tick(.72)
	check(g.foes[1].hp==BASE-2*roundi(26.*p.power()) and p.arts.orbit.is_empty(),"only three spheres")
	f=prepare(25)
	g.hero.position=Vector3(0,0,-9)
	check(p.cast(0),"orbit before contact")
	p.tick(6.1)
	check(p.arts.orbit.is_empty() and f.hp==BASE and events(25).is_empty(),"orbit expires without targets")
	f=prepare(26)
	check(p.cast(0) and damage(f,58.) and damage(g.foes[2],58.) and g.foes[3].hp==BASE,"unprimed area")
	f=prepare(26)
	check(p.cast(1) and p.arts.charged(f),"lightning primed")
	g.foes[3].node.position.z=.67
	var before:float=f.hp
	check(p.cast(0) and events(26)[0].boost and events(26)[0].target==f.node,"nova prefers a charged centre")
	check(before-f.hp==roundi(82.*p.power()) and damage(g.foes[3],82.),"charge powers entire nova")
	check(not p.arts.charged(f) and p.arts.charged(g.foes[1]),"spend just one charge")
	draw(26)

func duelist():
	var f=prepare(27)
	for foe in g.foes:foe.node.position.z=8.
	f.node.position.z=4.8
	check(p.cast(0) and damage(f,32.) and f.shove.y<0. and g.counter_time==2.4,"hook pull")
	for i in 40:g.motion.foe(f,STEP)
	check(absf(f.node.position.z-1.16)<.1,"hook lands at sword distance")
	g.damage_foe(f,20.,Vector2.ZERO)
	check(g.counter_time==0. and f.hp==BASE-roundi(32.*p.power())-30,"counter spent once")
	f=prepare(28)
	f.node.position.z=3.
	check(p.cast(0),"plant mine")
	p.tick(.9)
	check(not p.arts.mine.is_empty() and f.hp==BASE,"wait until approached")
	g.hero.position.z=5.6
	f.node.position.z=1.2
	p.tick(.1)
	check(damage(f,58.) and f.stun==1.2 and damage(g.foes[1],58.) and g.foes[2].hp==BASE,"detonation at original location")
	check(f.shove.y>0. and g.foes[1].shove.y>0.,"blast shoves from the mine")
	check(p.arts.mine.is_empty() and events(28).size()==1 and events(28)[0].burst,"detonate once")
	draw(28)
	p.tick(5.)
	check(damage(f,58.),"no repeated hit")
	f=prepare(28)
	g.hero.position.z=-6.
	check(p.cast(0),"plant outside encounter")
	p.tick(5.1)
	check(p.arts.mine.is_empty() and events(28).is_empty() and f.hp==BASE,"empty trap expires")
	f=prepare(29)
	g.foes[2].maximum=BASE*3
	check(p.cast(0) and damage(g.foes[2],72.) and f.hp==BASE,"verdict uses health fraction")
	f=prepare(29,3)
	check(p.cast(1) and p.arts.poison_steps==5,"poison applied")
	p.tick(.3)
	var before:float=f.hp
	check(p.cast(0) and before-f.hp==roundi(105.*p.power()) and events(29)[0].boost,"verdict bonus")
	draw(29)

func cleanup():
	prepare(23)
	p.cast(0)
	p.reset_combat()
	check(events(23).is_empty() and p.arts.ward==0.,"no phantom shield after a path change")
	for id in [25,28]:
		var f=prepare(id)
		p.cast(0)
		g.hp=0.
		p.tick(.55)
		check(f.hp==BASE and events(id).is_empty(),"dead caster cannot trigger %d"%id)

func safety():
	for id in [21,24,27,28]:
		var f=prepare(id)
		f.kind="boss"
		check(p.cast(0),"boss cast %d"%id)
		p.tick(.6)
		check(f.stun==0. and f.shove==Vector2.ZERO and f.hp<BASE,"boss control immunity %d"%id)
	for id in [21,22,24,25,26,27,28,29]:
		prepare(id)
		g.hero.position=Vector3(2.6,0,5.66)
		for f in g.foes:f.node.position=Vector3(3.59,0,6.61)
		check(not g.clear_path(g.xz(g.hero.position),g.xz(g.foes[0].node.position)) and g.hero.position.distance_to(g.foes[0].node.position)<1.6,"obstructed but inside mine radius")
		var delayed:bool=id in [25,28]
		check(p.cast(0)==delayed,"no direct cast through a rail %d"%id)
		p.tick(1.)
		check(g.foes[0].hp==BASE,"no damage through a rail %d"%id)
	for id in [25,28]:
		var f=prepare(id)
		check(p.cast(0),"begin field %d"%id)
		p.reset_combat()
		p.tick(1.)
		check(p.arts.orbit.is_empty() and p.arts.mine.is_empty() and f.hp==BASE and events(id).is_empty(),"fields clear %d"%id)
		prepare(id)
		p.cast(0)
		g.spawn_stage(1)
		check(g.effects.is_empty() and p.arts.orbit.is_empty() and p.arts.mine.is_empty(),"stage change %d"%id)

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://new_arts_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	p=g.paths
	for child in g.hud.get_parent().get_children():
		if child.get_script()==g.Fx:fx=child
	check(fx!=null,"battle renderer")
	if fx!=null:
		all_moves()
		guardian()
		caster()
		duelist()
		safety()
		cleanup()
	g.queue_free()
	await process_frame
	print("ARTS ",checks," checks, ",failed," failed")
	quit(int(failed>0))
