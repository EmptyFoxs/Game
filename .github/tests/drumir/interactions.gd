extends SceneTree

# End-to-end object tests, independently of the geometry tests in delves.gd.
# Use the floor guide, normal walking and the game's own arrival callback.
# Combat AI stays paused. Required kills go through the actual damage pipeline.
# Restore health before each leg, but leave spikes armed. A non-lethal
# trap in a quiet corridor must hurt without swallowing the route.
const Vault=preload("res://delves/vaults.gd")
const Hollows=preload("res://delves/hollows.gd")
const DT:=.05
const KEYS:=["chest","chest2","secret","relic"]
var g
var l
var uid:="user://interactions_%d.cfg"%Time.get_ticks_usec()
var label:=""
var checks:=0
var failures:=0
var visits:=0
var steps:=0
var spikes:=0
var resumes:=0
var normal:=0
var expeditions:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,what:String):
	checks+=1
	if ok:return
	failures+=1
	if failures<=20:push_error(label+" / "+what)

func purse()->Array:
	return [g.town.data.silver,g.town.data.xp,g.gear.pearls,g.gear.materials.duplicate()]

func unchanged(key:String):
	var before:=purse()
	var pos:Vector3=g.hero.position
	g.hero.position=g.floor_pos(l.sites[key].pos)
	var taken:bool=l.done(key)
	l.use(key)
	check(l.done(key)==taken and before==purse(),"unexpected use of "+key)
	g.hero.position=pos

func verify_disk(key:String):
	var disk:=ConfigFile.new()
	check(disk.load(uid)==OK,"load after "+key)
	check(disk.get_value("district","marks",{}).has(l._tag(key)),"missing flag "+key)
	check(disk.get_value("district","floor",-1)==l.level,"floor after "+key)
	check(disk.get_value("district","vault",-1)==int(l.vault),"kind after "+key)
	check(disk.get_value("city","silver",-1)==g.town.data.silver,"silver after "+key)
	check(disk.get_value("workshop","pearls",-1)==g.gear.pearls,"pearls after "+key)

func reload_here():
	var before:=purse()
	var at:Vector2=l._pos()
	var marks:Dictionary=l.marks.duplicate()
	var id:=[l.region,l.level,l.vault]
	g.command("pause")
	g.command("title")
	g.load_profile()
	g.command("continue")
	resumes+=1
	check(g.page=="" and l.active and id==[l.region,l.level,l.vault],"resume district")
	check(l._pos().distance_to(at)<.01 and marks==l.marks,"resume progress")
	check(before==purse(),"resume inventory")
	check(l.root.get_node("Решётка").visible==not l.done("secret"),"resume gate")
	check(l.root.get_node("Реликвия").visible==(l.done("secret") and not l.done("relic")),"resume relic")
	for k in ["chest","chest2"]:
		check((l.root.get_node(k).rotation.x<-.5)==l.done(k),"resume lid "+k)

func visit(key:String)->bool:
	var before:=purse()
	var dest:Vector2=l.sites[key].pos
	g.hp=g.max_hp
	check(not l.done(key) and l.usable(key),"unexpected lock "+key)
	g.command("guide_open")
	var cmd:="guide_walk:"+key
	var present:=false
	for item in l.display._actions(l):
		if item[0]==cmd:present=true
	check(present,"guide missing "+key)
	g.command(cmd)
	check(g.page=="","guide didn't close")
	for frame in 1600:
		if l.done(key) or l.target=="":break
		steps+=1
		g.invulnerable-=DT
		g.update_hero(DT)
		var before_hp:float=g.hp
		l.tick(DT)
		if g.hp<before_hp:
			spikes+=1
			check(l.done(key) or l.target==key,"spikes lost route to "+key)
	if not l.done(key):
		check(false,"arrival failed %s %s -> %s, near %s, danger %s, notice %s"%[key,l._pos(),dest,l.near(key),l.danger(),g.notice])
		return false
	check(l.near(key),"action out of range "+key)
	if key=="secret":
		check(not l.root.get_node("Решётка").visible,"gate not raised")
		check(l.root.get_node("Реликвия").visible,"missing relic")
		check(before==purse(),"lever paid loot")
	else:
		var prize:bool=l.vault and key=="relic"
		check(g.town.data.silver==before[0]+14+l.level*3+(42 if prize else 0),"payout "+key)
		check(g.town.data.xp==before[1]+55+l.level*15+(120 if prize else 0),"experience "+key)
		check(g.gear.pearls==before[2]+int(prize),"pearl "+key)
		var slot:int=5 if key=="relic" else g.wild.resources(l.region)[l.level%3]
		check(g.gear.materials[slot]==before[3][slot]+2+l.level,"material "+key)
		if key=="relic":check(not l.root.get_node("Реликвия").visible,"visible after claiming")
		else:check(l.root.get_node(key).rotation.x<-.5,"closed lid "+key)
	unchanged(key)
	verify_disk(key)
	visits+=1
	return true

func defeat(key:String):
	for foe in g.foes:
		if foe.local_key!=key:continue
		g.damage_foe(foe,999999.,Vector2.RIGHT)
		break
	check(l.done(key),"required kill "+key)

func exercise(region:int,level:int,vault:bool):
	l.enter(region,"dungeon",level,"",false,vault)
	label="%d-%d / %s"%[region,level,l.data.title]
	var rule:=Vault.rule(region) if vault else -1
	if vault:expeditions+=1
	else:normal+=1
	for key in KEYS:check(not l.done(key),"mark leaked from another expedition "+key)
	check(l.nav.plan(l._pos(),l.sites.relic.pos).is_empty(),"gate bypass")
	unchanged("relic")
	if vault and rule!=Vault.WARDEN:unchanged("secret")
	if rule==Vault.ORDER:unchanged("chest2")
	if not visit("chest"):return
	if rule in [Vault.ORDER,Vault.PAIR]:
		unchanged("secret")
		reload_here()
		unchanged("chest")
	if not visit("chest2"):return
	if rule==Vault.DUEL:
		unchanged("secret")
		defeat("boss")
	if rule==Vault.RAID:
		for j in 5:
			unchanged("secret")
			defeat("mob"+str(j))
	if not visit("secret"):return
	if rule==Vault.WARDEN:
		unchanged("relic")
		defeat("boss")
	if not visit("relic"):return
	reload_here()
	for key in KEYS:
		check(l.done(key),"lost mark on reload "+key)
		unchanged(key)
	check(not l.nav.plan(l._pos(),l.sites.exit.pos).is_empty(),"exit blocked after reload")

func run():
	var started:=Time.get_ticks_msec()
	g=load("res://world.tscn").instantiate()
	g.save_path=uid
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	l=g.locals
	var floors:=Hollows.new()
	for i in 36:
		exercise(i,0,true)
		await process_frame
		for level in floors.floors(i):
			exercise(i,level,false)
			await process_frame
		if i%6==5:print("Finished ",i+1," regions, ",steps," steps, ",failures," failures in ",Time.get_ticks_msec()-started," ms")
	check(normal==85 and expeditions==36 and visits==484,"coverage")
	check(spikes>0,"traps should still deal damage")
	g.queue_free()
	await process_frame
	for file in [uid,uid+".profiles"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	print("INTERACTIONS ",expeditions," vaults, ",normal," floors, ",visits," objects, ",resumes," resumes, ",checks," checks, ",spikes," spike hits, ",failures," failures")
	quit(1 if failures>0 else 0)
