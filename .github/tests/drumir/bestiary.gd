extends SceneTree

# The real character rig, contact sweep, damage, enemy controller and region
# streaming run on a fixed clock. Only the warning renderer is replaced here.
const BOOK=preload("res://wild/packs/bestiary.gd")
const ROLES:=["drake","weaver","prism","treant","shade","mantis"]
var g
var ai
var dt:=1./60.
var checks:=0
var warnings:=0
var failures:=[]

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,what:String):
	checks+=1
	if not ok and not failures.has(what):
		failures.append(what)
		printerr("FAIL ",what)

func burn(p:Vector2,_axis:Vector2,r:float,_style:int,t:float,_tint:Color):
	check(p.is_finite() and r>0. and t>=0. and t<=1.,"invalid telegraph")
	warnings+=1

func spawn(role:String,x:float,z:=12.)->Dictionary:
	var f=g.spawn_enemy("knight",x,z)
	f.level=1
	f.active=true
	f.cool=0.
	BOOK.outfit(g,g.wild.packs.art,f,role,13,9,false,false)
	f.hunt.delay=0.
	return f

func alone(role:String,x:=3.)->Dictionary:
	for enemy in g.foes:enemy.node.free()
	g.foes.clear()
	g.effects.clear()
	g.floating.clear()
	g.hero.position=g.floor_pos(Vector2(0,12.))
	g.state="idle"
	g.invulnerable=0.
	g.grace=0.
	g.hp=g.max_hp
	return spawn(role,x)

func step(f,seconds:float):
	for n in ceili(seconds/dt):
		ai.tick(f,dt)
		g.update_foe(f,dt)
		ai.warn(self,f)

func individual(role:String):
	var f=alone(role,1.38)
	f.hunt.delay=100.
	var c=f.node.creature
	check(c!=null and c._species==role and c._surfaces.size()<=20,"species rig "+role)
	var first:PackedVector3Array=f.node.blade_points()
	step(f,.68)
	var tip:PackedVector3Array=f.node.blade_points()
	check(tip[0].is_finite() and tip[1].is_finite() and tip[1].distance_to(first[1])>.1,"articulated weapon "+role)
	step(f,.53)
	check(f.connected and g.hp==g.max_hp-15,"melee contact "+role+" dt="+str(dt))
	f.dead=true
	f.clock=0.
	step(f,3.2)
	check(not f.node.visible,"dead rig visible "+role)
	var warned:=warnings
	f=alone(role)
	step(f,.31)
	check(warnings>warned and f.style=="sigil" and f.wind>0.,"no warning "+role)
	check(g.hp==g.max_hp,"early damage "+role)
	g.hero.position.z+=4.2
	step(f,.98)
	check(g.hp==g.max_hp,"moved out of mark but struck "+role)
	f=alone(role)
	step(f,.25)
	g.damage_foe(f,6.,Vector2.ZERO,true)
	step(f,1.06)
	check(g.hp==g.max_hp and f.wind==0. and ai.footing()==1.,"interrupted spell "+role)
	f=alone(role)
	step(f,1.35)
	var damage:=9 if role in ["mantis","weaver"] else 15
	check(g.hp==g.max_hp-damage,"expected one spell impact "+role)
	if role in ["drake","shade"]:check(f.node.position.x<-.75,"missed reposition "+role)

func tactics():
	var f=alone("weaver")
	step(f,1.29)
	check(ai.footing()==.5,"web did not stick")
	f.active=false
	check(ai.footing()==1.,"leashed web")
	f.active=true
	g.hero.position.z+=4.3
	check(ai.footing()==1.,"web beyond radius")
	g.hero.position.z=12.
	f.dead=true
	check(ai.footing()==1.,"dead spider slowing hero")
	f.dead=false
	step(f,3.8)
	check(ai.footing()==1.,"expired web")
	f=alone("mantis")
	step(f,.99)
	check(f.hunt.sequence==1,"missing first cut")
	g.hero.position.z+=1.3
	g.invulnerable=0.
	step(f,1.21)
	check(f.hunt.sequence==2 and f.hunt.mode=="cross" and g.hp==g.max_hp-18,"second cut did not retarget")
	f=alone("prism")
	step(f,.11)
	check(ai.hit(f,100.)<60.,"armour front")
	g.hero.position.x=4.2
	check(ai.hit(f,100.)==100.,"armour back")
	g.hero.position.x=2.
	step(f,1.37)
	check(g.hp==g.max_hp and ai.hit(f,100.)==160. and f.node.creature._exotic.open,"safe core + armour break")
	step(f,3.32)
	check(not f.node.creature._exotic.open,"expired armour break")
	f=alone("treant")
	f.pack={"group":"a"}
	var friend=spawn("guard",2.,13.)
	var stranger=spawn("guard",2.,11.)
	friend.pack={"group":"a"}
	stranger.pack={"group":"b"}
	friend.hp=35
	stranger.hp=31
	step(f,.12)
	check(f.hunt.mode=="heal","healer failed to prioritise wounded group")
	friend.cool=.5
	var pos:Vector3=friend.node.position
	ai.tick(friend,dt)
	check(friend.node.position!=pos,"guard did not screen healer")
	step(f,1.46)
	check(friend.hp>35 and stranger.hp==31 and g.hp==g.max_hp,"healing crossed group boundary")
	f=alone("shade")
	g.hero.position=g.floor_pos(Vector2(-1.,12.))
	g.invulnerable=.2
	step(f,1.38)
	check(g.hp==g.max_hp,"dodge failed")

func population():
	var packs=g.wild.packs
	var lo:=Vector2i((g.wild.data.LOW/packs.GROUP_STEP).floor())
	var hi:=Vector2i((g.wild.data.HIGH/packs.GROUP_STEP).ceil())
	var seen:={}
	for x in range(lo.x,hi.x):
		for y in range(lo.y,hi.y):
			var a:Dictionary=packs._field(Vector2i(x,y))
			if a.is_empty():continue
			for r in a.roles:
				if r in ROLES:seen[r]=true
	for role in ROLES:check(seen.has(role),"missing surface population "+role)
	seen.clear()
	for region in [13,17,20,29]:
		g.locals.enter(region,"dungeon",0)
		for f in g.foes:
			if not f.role in ROLES:continue
			seen[f.role]=true
			check(f.node.creature._species==f.role and f.maximum>0 and BOOK.DROPS.has(f.role),"bad dungeon spawn "+f.role)
	for role in ROLES:check(seen.has(role),"missing dungeon population "+role)

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://bestiary_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.command("enter")
	g.spawn_stage(0)
	g.panel("")
	ai=g.trail.ai
	await process_frame
	for fps in [30.,60.]:
		dt=1./fps
		for role in ROLES:individual(role)
		tactics()
	population()
	print("BESTIARY | 6 animated species, 30 and 60 Hz | checks=",checks," warnings=",warnings," failures=",failures)
	quit(0 if failures.is_empty() else 1)
