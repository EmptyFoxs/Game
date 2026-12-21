extends SceneTree

# Simulate fixed-rate input on the real main scene. No replacement actors, RNG,
# terrain, collisions, AI, quest manager, equipment or XP accounting.
var g
var w
var packs
var failures:=[]
var steps:=0
var peak:=0
var checked:=0
var seen:={}
var active:={}
var slowest:=0

func _initialize():
	call_deferred("run")

func require(ok:bool,what:String)->bool:
	checked+=1
	if not ok and not failures.has(what):
		print("FAIL ",what)
		failures.append(what)
	return ok

func done():
	print("ACTUAL PACKS | pass=",failures.is_empty()," frames=",steps," checks=",checked,
		" peak=",peak," roles=",seen.keys()," max step µs=",slowest," failures=",failures)
	quit(0 if failures.is_empty() else 1)

func step(n:=1):
	for k in n:
		var before:=Time.get_ticks_usec()
		g.step(1./30.)
		slowest=maxi(slowest,Time.get_ticks_usec()-before)
		steps+=1
		var loaded:={}
		var live:=0
		for f in g.foes:
			if not require(f.has("pack"),"old arena roster spawned on open map"):continue
			var id:String=f.pack.key
			require(not loaded.has(id),"two copies of "+id)
			loaded[id]=true
			if active.has(id):
				require(active[id]==f.node.get_instance_id(),"replaced actor mid-combat "+id)
				active.erase(id)
			if f.dead:continue
			seen[f.pack.role]=true
			live+=1
		require(active.is_empty(),"active actors vanished "+str(active.keys()))
		active.clear()
		for f in g.foes:
			if f.has("pack") and f.active and not f.dead:active[f.pack.key]=f.node.get_instance_id()
		peak=maxi(live,peak)
		require(live<=9,"population limit")

func enter(p:Vector2):
	active.clear()
	w.enter(p)
	await process_frame
	step(18)

func find_actor(key:String):
	for f in g.foes:
		if f.has("pack") and f.pack.key==key:return f
	return null

func quest_enemies()->Array:
	return g.foes.filter(func(f):return f.has("pack") and f.pack.story and not f.dead)

func grid():
	var lo:=Vector2i((w.data.LOW/packs.GROUP_STEP).floor())
	var hi:=Vector2i((w.data.HIGH/packs.GROUP_STEP).ceil())
	var count:=0
	var members:=0
	var elites:=0
	var areas:={}
	for x in range(lo.x,hi.x):
		for y in range(lo.y,hi.y):
			var a:Dictionary=packs._field(Vector2i(x,y))
			if a.is_empty():continue
			areas[a.area]=true
			count+=1
			members+=a.roles.size()
			if a.elite:elites+=1
			require(a.pos.distance_to(w.center(a.area))>=26.,"field overlaps protected town")
			require(a.pos.distance_to(packs.lair(a.area))>=15.,"field overlaps den")
			require(w.data.land(a.pos),"field at sea")
	require(areas.size()==w.count(),"roaming encounters in all regions")
	print("GRID | potential groups ",count," actors ",members," elites ",elites," regions ",areas.size())

func run():
	var main=load("res://world.tscn")
	if not require(main!=null,"scene loaded"):
		done()
		return
	g=main.instantiate()
	g.save_path="user://actualpacks_"+str(Time.get_ticks_usec())+".cfg"
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.command("enter")
	g.command("world_open")
	await process_frame
	w=g.wild
	packs=w.packs
	if not require(w.active and not g.in_city and g.page=="","entered through city action"):
		done()
		return
	grid()
	step(80)
	require(not w.danger(),"starting settlement is safe")
	var target:Vector2=packs.lair(0)
	w.navigate(target)
	var idle_seen:=false
	var first_alert:=Vector2.ZERO
	var loaded_at:=-1.
	var boss=null
	for k in 540:
		step()
		boss=find_actor("b0/0")
		if boss==null:continue
		if loaded_at<0.:loaded_at=w.pos().distance_to(target)
		if not boss.active:
			idle_seen=true
			continue
		first_alert=g.xz(boss.node.position)
		w.stop_walk()
		break
	print("NAV | from the city to ",target," reached ",w.pos()," loaded distance ",loaded_at," alert ",first_alert," note ",g.notice)
	require(idle_seen,"streamed before aggro")
	if not require(boss!=null and boss.active,"guardian aggro approaching its den"):
		done()
		return
	var hp:float=g.hp
	for k in 220:
		step()
		if g.hp<hp-.5:break
	require(g.hp<hp-.5,"enemy inflicts a real hit")
	require(first_alert.distance_to(g.xz(boss.node.position))>.3,"enemy actually closes distance")
	var player_hits:=0
	var silver:int=g.town.data.silver
	var xp:int=g.town.data.xp
	var loot:int=g.gear.materials[5]
	g.hp=g.max_hp
	for k in 510:
		if boss.dead or g.hp<=0.:break
		var p:Vector2=g.xz(boss.node.position)
		var d:Vector2=w.pos().direction_to(p)
		g.move_dir=d if w.pos().distance_to(p)>1.24 else Vector2.ZERO
		if w.pos().distance_to(p)<1.53 and g.state in ["idle","run"]:
			g.action(0,d)
		var before:float=boss.hp
		step()
		if boss.hp<before:player_hits+=1
	g.move_dir=Vector2.ZERO
	print("COMBAT | hits ",player_hits," enemy hp ",boss.hp," hero ",g.hp," xp ∆ ",g.town.data.xp-xp," silver ∆ ",g.town.data.silver-silver)
	require(player_hits>0,"player weapon connects")
	if not require(boss.dead and g.hp>0,"first den can be cleared with basic attacks"):
		done()
		return
	require(g.town.data.xp>xp and g.town.data.silver>silver and g.gear.materials[5]>=loot+2,"boss XP, silver and essence")
	require(packs.boss_down(0),"local boss marked defeated")
	var balance:int=g.town.data.silver
	g.damage_foe(boss,10000.,Vector2.ZERO,true)
	require(g.town.data.silver==balance,"cannot loot the same corpse twice")
	step(120)
	require(find_actor("b0/0")==null and g.page=="","corpse removed and no wave transition")
	var cfg:=ConfigFile.new()
	require(cfg.load(g.save_path)==OK,"load game-written file")
	packs.read_save(cfg)
	require(packs.boss_down(0),"defeat persisted to save")
	w.travel_time+=365.
	step(12)
	require(packs.boss_down(0),"no respawn in sight")
	await enter(w.center(0)+w.START)
	require(not packs.boss_down(0),"respawn after leaving and waiting")
	var pair=packs._field(Vector2i(1,-1))
	w.navigate(pair.pos)
	var pair_key:String=pair.key
	for k in 540:
		step()
		if w.danger():break
	var left=find_actor(pair_key+"/0")
	var right=find_actor(pair_key+"/1")
	if require(left!=null and right!=null,"approach a full patrol"):
		require(left.active and right.active,"all patrol members come to assist")
		var at:Vector2=g.xz(left.node.position)
		w.navigate(w.START)
		for k in 180:
			step()
			if w.pos().length()<21.:break
		require(not w.danger(),"return inside a safe zone ends pursuit")
		require(g.xz(left.node.position).distance_to(at)>.2,"patrol chased player")
		var old_xp:int=g.town.data.xp
		w.navigate(pair.pos)
		for k in 320:
			step()
			if w.danger():break
		left=find_actor(pair_key+"/0")
		right=find_actor(pair_key+"/1")
		if require(left!=null and right!=null,"patrol can be engaged a second time"):
			g.damage_foe(left,10000.,Vector2.RIGHT,true)
			step(115)
			require(not right.dead and right.node.visible and g.foes.has(right),"survivor stays through corpse cleanup")
			require(g.town.data.xp>old_xp,"regular foes award XP")
			g.damage_foe(right,10000.,Vector2.RIGHT,true)
			step(113)
			require(g.page=="" and w.active,"cleared patrol does not end expedition")
			print("PATROL | aggro, retreat, reacquisition and both kills")
	var den_count:=0
	var last_damage:=0.
	for i in w.count():
		var den:Vector2=packs.lair(i)
		require(w.data.land(den) and w.region(den)==i,"valid lair "+str(i))
		await enter(den+Vector2.RIGHT*3.)
		var defender=find_actor("b%d/0"%i)
		if not require(defender!=null,"den loaded "+str(i)):continue
		den_count+=1
		var home:Vector2=defender.pack.home
		require(den.distance_to(home)<.1,"not blocked by scenery "+str(i))
		require(defender.hunt.zone==w.biome(i),"abilities match region "+str(i))
		require(defender.level>=w.level(i) and defender.level<=mini(w.level(i)+4,100),"recommended level "+str(i))
		require(defender.active,"defender responds "+str(i))
		g.invulnerable=0.
		g.grace=0.
		var life:float=g.hp
		g.take_hit(15.,defender)
		var injury:float=life-g.hp
		if i==0:last_damage=injury
		if i==20 or i==w.count()-1:require(injury>3.*last_damage,"late guardian damage scales with level")
		print("DEN ",i," ",defender.title," hp ",defender.hp," damage ",injury," roster ",g.foes.size())
		if w.data.port(i):
			var previous:int=g.gear.pearls
			g.damage_foe(defender,10000.,Vector2.ZERO,true)
			require(packs.guardian_defeated(i) and g.gear.pearls==previous+2,"first island kill "+str(i))
			g.damage_foe(defender,10000.,Vector2.ZERO,true)
			require(g.gear.pearls==previous+2,"no duplicate pearls "+str(i))
		elif i>=w.data.PORT_END:
			var before:int=g.gear.pearls
			g.damage_foe(defender,10000.,Vector2.ZERO,true)
			require(g.gear.pearls==before and not packs.guardian_defeated(i),"mainland kill awards no island pearls "+str(i))
	require(den_count==w.count() and den_count==36,"all dens represented")
	require(cfg.load(g.save_path)==OK,"load all six first clearance rewards")
	packs.read_save(cfg)
	g.gear.read_save(cfg)
	require(g.gear.pearls==12,"guardian rewards and unlocks saved together")
	w.travel_time+=365.
	await enter(w.center(0)+w.START)
	for i in range(w.data.PORT_START,w.data.PORT_END):
		require(packs.guardian_defeated(i) and not packs.boss_down(i),"first clear persists through respawn "+str(i))
	await enter(packs.lair(21)+Vector2.RIGHT*3.)
	var repeated=find_actor("b21/0")
	if require(repeated!=null,"island guardian respawns"):
		g.damage_foe(repeated,10000.,Vector2.ZERO,true)
		require(g.gear.pearls==12,"no second first-clear reward")
	for key in ["guard","salt","bell"]:
		var p:Vector2=w.tales.point(key)
		var roster:Array={"guard":["guard","scout"],"salt":["marsh","marsh"],"bell":["warden","frost"]}[key]
		await enter(p)
		for j in 3:w.ambush(p,roster)
		step(16)
		var list:=quest_enemies()
		if not require(list.size()==2,"one story group at "+key):continue
		g.damage_foe(list[0],10000.,Vector2.RIGHT,true)
		require(cfg.load(g.save_path)==OK,"read partially defeated ambush")
		packs.read_save(cfg)
		await enter(p)
		w.ambush(p,roster)
		step(14)
		list=quest_enemies()
		if not require(list.size()==1,"only the surviving "+key+" guard returns"):continue
		g.damage_foe(list[0],10000.,Vector2.RIGHT,true)
		require(packs._ambushes.is_empty(),"finished ambush "+key)
		print("STORY | ",key," duplicate suppression and partial save OK")
	var bell:Vector2=w.tales.point("bell")
	g.grace=20.
	step(115)
	w.ambush(bell,["warden","frost"])
	step(15)
	require(quest_enemies().size()==2,"live actors before peaceful resolution")
	var money:int=g.town.data.silver
	var other:int=g.foes.size()-quest_enemies().size()
	packs.pacify(bell)
	active.clear()
	require(g.foes.size()==other and quest_enemies().is_empty(),"peaceful branch only dismisses its own group")
	require(g.town.data.silver==money and packs._ambushes.is_empty(),"no kills or loot on peaceful branch")
	await enter(w.center(0)+w.START)
	var health:float=g.hp
	step(120)
	require(not w.danger() and is_equal_approx(g.hp,health),"safe after return")
	done()
