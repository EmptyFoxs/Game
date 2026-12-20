extends SceneTree

# Run the same 3D fighter, manual windup/impact loop, patrol generator,
# equipment, loot and dungeon code as a saved game. Only the ground decal
# renderer is a probe, so this also works on a headless CI runner.
const BOOK=preload("res://wild/packs/bestiary.gd")
const TACTICS=preload("res://hunt/tactics.gd")
const ROLES:=["moth","drummer","lantern","jelly","blossom","lynx","bison","toad","cobra","tortoise","owl","ray"]
const DAMAGE:=[9,11,14,14,14,13,18,10,8,14,17,10]
var g
var ai
var warnings:=0
var checks:=0
var dt:=1./60.
var failures:=[]
var peak_surfaces:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,what:String):
	checks+=1
	if not ok and not failures.has(what):
		failures.append(what)
		printerr("FAIL ",what)

func burn(p:Vector2,axis:Vector2,r:float,shape:int,t:float,_color:Color):
	warnings+=1
	check(p.is_finite() and axis.is_finite() and r>0. and t>=0. and t<=1. and shape in [1,2,3],"invalid warning")

func spawn(role:String,x:float,z:=12.)->Dictionary:
	var f=g.spawn_enemy("knight",x,z)
	f.level=1
	f.active=true
	f.cool=0.
	BOOK.outfit(g,g.wild.packs.art,f,role,5,4,false,false)
	f.hunt.delay=0.
	return f

func alone(role:String,x:=3.)->Dictionary:
	for other in g.foes:other.node.free()
	g.foes.clear()
	g.arrows.clear()
	g.floating.clear()
	g.effects.clear()
	g.hero.position=g.floor_pos(Vector2(0,12.))
	g.hp=g.max_hp
	g.state="idle"
	g.phase=0.
	g.invulnerable=0.
	g.grace=0.
	return spawn(role,x)

func step(f,seconds:float):
	for n in ceili(seconds/dt):
		g.invulnerable=maxf(0.,g.invulnerable-dt)
		ai.tick(f,dt)
		g.update_foe(f,dt)
		g.update_arrows(dt)
		if not f.dead:ai.warn(self,f)

func test(role:String):
	var f:=alone(role,1.44)
	var c=f.node.creature
	peak_surfaces=maxi(c._surfaces.size(),peak_surfaces)
	check(c._species==role and c._surfaces.size()<=18 and c._surfaces.size()>=3,"rig "+role)
	check(f.hp>0 and f.hp==BOOK.VITALITY[role] and f.title.begins_with(ai.NAMES[role]),"outfit "+role)
	f.hunt.delay=90.
	step(f,.1)
	var start:PackedVector3Array=f.node.blade_points()
	step(f,.58)
	var end:PackedVector3Array=f.node.blade_points()
	check(end[0].is_finite() and end[1].is_finite() and end[1].distance_to(start[1])>.14,"moving weapon "+role)
	step(f,.51)
	check(f.connected and g.hp==g.max_hp-15.,"melee "+role+" at "+str(roundi(1./dt))+" Hz")
	f.dead=true
	f.clock=0.
	step(f,3.1)
	check(not f.node.visible and g.hp>=g.max_hp-15.,"corpse "+role)
	f=alone(role)
	var warned:=warnings
	step(f,.23)
	check(f.wind>0. and f.style=="sigil" and warnings>warned and not g.floating.is_empty(),"missing warning "+role)
	check(g.hp==g.max_hp,"early hit "+role)
	g.damage_foe(f,3.,Vector2.ZERO,true)
	step(f,1.41)
	check(g.hp==g.max_hp and f.wind<=0. and g.arrows.is_empty(),"uninterruptible "+role)
	f=alone(role)
	step(f,.82)
	g.hero.position=g.floor_pos(Vector2(0,16.77))
	step(f,1.56)
	check(g.hp==g.max_hp,"miss "+role)
	if role in ["lynx","bison"]:check(ai.hit(f,100.)>140.,"counter window "+role)
	f=alone(role)
	if role=="moth":f.hp-=16
	step(f,1.71)
	var expected:int=DAMAGE[ROLES.find(role)]
	check(g.hp==g.max_hp-expected,"single impact "+role+" expected "+str(expected)+" actual "+str(g.max_hp-g.hp))
	match role:
		"moth":check(f.hp>f.maximum-16,"moth drained no health")
		"toad":check(g.hero.position.x>1.5,"tongue missed")
		"tortoise":check(ai.hit(f,100.)>140.,"shell did not break")
		"lynx":check(absf(f.node.position.z-12.)>.98,"flank")
		"bison":check(f.node.position.x<-2.4,"charge")
		"owl":check(g.arrows.size()==2,"not a three-feather fan")
		"cobra":
			step(f,.61)
			check(g.hp==g.max_hp-expected-5 and f.hunt.has("pool"),"poison missed")
			g.hero.position.z=15.8
			f.cool=6. # Isolate the lingering area from a fresh melee attack.
			step(f,2.47)
			check(not f.hunt.has("pool") and g.hp==g.max_hp-expected-5,"poison expiration")
		"ray":
			g.hero.position.x=-1.73
			step(f,.63)
			check(not f.hunt.has("wave") and g.hp==g.max_hp-19,"return wave")
	f=alone(role)
	g.invulnerable=2.3
	step(f,1.87)
	check(g.hp==g.max_hp and absf(g.hero.position.x)<.03,"dodge "+role)

func special():
	var f:=alone("toad")
	g.state="block"
	g.phase=.76
	g.face=Vector2.RIGHT
	step(f,1.4)
	check(g.hp>g.max_hp-5 and g.hero.position.x==0.,"block did not stop tongue")
	f=alone("tortoise")
	step(f,.4)
	g.hero.position.x=4.
	check(ai.hit(f,100.)==40.,"shell missing")
	g.hero.position.x=0.
	check(ai.hit(f,100.)==100.,"face covered")
	f=alone("lantern")
	step(f,.18)
	g.hero.position.z=13.8
	step(f,.68)
	var axis:Vector2=f.dir
	g.hero.position.z=11.
	step(f,.86)
	check(axis.y>.42 and f.dir.is_equal_approx(axis) and g.hp==g.max_hp,"lantern tracking or lock")
	for role in ["jelly","drummer"]:
		f=alone(role)
		var friend:=spawn("guard",3.,13.7)
		var stranger:=spawn("guard",3.,10.3)
		f.pack={"group":"first"}
		friend.pack={"group":"first"}
		stranger.pack={"group":"second"}
		friend.cool=8.
		stranger.cool=8.
		step(f,1.76)
		if role=="jelly":
			check(g.hp==g.max_hp and f.hunt.has("ward"),"medusa did not choose ward")
			check(ai.hit(friend,100.)<60. and ai.hit(stranger,100.)==100. and ai.hit(f,100.)==100.,"wrong ward group")
			f.stun=.3
			check(ai.hit(friend,100.)==100.,"staggered medusa protecting allies")
			f.stun=0.
			TACTICS.reset(f)
			check(ai.hit(friend,100.)==100.,"ward after leash")
		else:check(friend.cool<.2 and stranger.cool==8.,"drummer crossed group boundary")
	for role in ["ray","cobra"]:
		f=alone(role)
		step(f,1.51)
		TACTICS.reset(f)
		var hp:float=g.hp
		step(f,1.57)
		check(not f.hunt.has("wave") and not f.hunt.has("pool") and g.hp==hp,"leashed hazard "+role)

func population():
	var packs=g.wild.packs
	var lo:=Vector2i((g.wild.data.LOW/packs.GROUP_STEP).floor())
	var hi:=Vector2i((g.wild.data.HIGH/packs.GROUP_STEP).ceil())
	var outdoor:={}
	var underground:={}
	var areas:={}
	var rewards:={}
	for x in range(lo.x,hi.x):
		for y in range(lo.y,hi.y):
			var a:Dictionary=packs._field(Vector2i(x,y))
			if a.is_empty():continue
			for r in a.roles:
				outdoor[r]=outdoor.get(r,0)+1
				if r in ROLES:areas[a.area]=true
	for i in 36:
		g.locals.enter(i,"dungeon",0)
		for f in g.foes:
			if f.role not in ROLES:continue
			underground[f.role]=true
			check(f.node.creature._species==f.role and f.maximum>0,"wrong dungeon rig "+f.role)
			if rewards.has(f.role):continue
			var item:int=BOOK.DROPS[f.role]
			var count:int=g.gear.materials[item]
			g.damage_foe(f,99999.,Vector2.RIGHT,true)
			g.damage_foe(f,99999.,Vector2.RIGHT,true)
			check(g.gear.materials[item]==count+1,"incorrect or duplicate reward "+f.role)
			rewards[f.role]=true
	check(areas.size()==36,"new populations in every region")
	for role in BOOK.VITALITY:
		if role!="warden":check(outdoor.has(role),"missing wild species "+role)
	for role in ROLES:
		check(underground.has(role),"missing dungeon species "+role)
	print("FIELD | ",outdoor," affected regions=",areas.size()," dungeon species=",underground.keys())

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://species_%d.cfg"%Time.get_ticks_usec()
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
		for role in ROLES:test(role)
		special()
	population()
	print("SPECIES | 12 new creatures, 30/60 Hz, peak meshes=",peak_surfaces," checks=",checks," warnings=",warnings," failures=",failures)
	quit(0 if failures.is_empty() else 1)
