extends SceneTree
const Plan=preload("res://delves/strata.gd")
const Vault=preload("res://delves/vaults.gd")
const Nav=preload("res://journey/navigation.gd")
const District=preload("res://journey/locations.gd")
var capture:=OS.get_environment("CAPTURE")
var g
var l
var checks:=0
var fail:=0
var path:="user://vaults_%d.cfg"%Time.get_ticks_usec()

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		fail+=1
		push_error(label)

func snap(label:String):
	if capture.is_empty() or DisplayServer.get_name()=="headless":return
	if g.page=="":g.update_camera(1.)
	g.hud.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(capture+"/vault_"+label+".png")

func clearance(nav,from:Vector2,to:Vector2)->bool:
	var steps:PackedVector2Array=nav.plan(from,to)
	if steps.is_empty() or steps[-1].distance_to(to)>.01:return false
	var at:=from
	for p in steps:
		if not nav.clear(at,p,.345):return false
		at=p
	return true

func connected(p)->bool:
	var stack:=[Vector2i(p.result.start)]
	var found:={}
	while not stack.is_empty():
		var cell:Vector2i=stack.pop_back()
		if found.has(cell) or not p.open(cell):continue
		found[cell]=true
		for dir in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:stack.append(cell+dir)
	return found.size()==p.cells.count(1)

func maps():
	var titles:={}
	var geometry:={}
	var rules:={}
	for i in 36:
		var p:=Plan.new(i,0,Vault.ID)
		var d:Dictionary=p.result
		var label:String=d.title+" / "
		check(not titles.has(d.title),label+"Unique title")
		titles[d.title]=true
		rules[Vault.rule(i)]=true
		var shape:=hash(p.cells)
		check(not geometry.has(shape),label+"Unique route")
		geometry[shape]=true
		check(Plan.new(i,0,Vault.ID).cells==p.cells,label+"Stable route on reload")
		check(connected(p),label+"No isolated floor cells")
		check(p.cells.count(1)>1450 and d.bounds.size.x==90.,label+"Vault size")
		check(d.enemies.size()>=5 and d.traps.size()>=3,label+"Enough guards and traps")
		var nav=Nav.new()
		nav.setup(d)
		nav.walls.append(d.gate)
		var sites:={}
		for s in d.sites:
			sites[s.key]=s.pos
			var barred:bool=s.key=="relic" or (s.key=="boss" and Vault.rule(i)==Vault.WARDEN)
			if barred:check(nav.plan(d.start,s.pos).is_empty(),label+"Gate blocks "+s.key)
			else:check(clearance(nav,d.start,s.pos),label+"Navigation to "+s.key)
		check(sites.has_all(["exit","secret","chest","chest2","relic"]) and not sites.has("down"),label+"Single floor")
		for point in d.enemies+d.traps:
			check(clearance(nav,d.start,point),label+"Guard or trap accessible")
		nav.walls.erase(d.gate)
		nav.grids.clear()
		check(clearance(nav,sites.secret,sites.relic),label+"Route from lever to prize")
		check(clearance(nav,sites.relic,sites.exit),label+"Route back to surface")
		if sites.has("boss"):check(clearance(nav,d.start,sites.boss),label+"Boss accessible")
	check(rules.size()==6,"All objective types present")

func use_point(key:String):
	g.hero.position=g.floor_pos(l.sites[key].pos)
	l.use(key)

func roundtrip():
	var cfg:=ConfigFile.new()
	l.write(cfg)
	var restored=District.new()
	restored.setup(g)
	restored.read_save(cfg)
	check(restored.vault and restored.saved and restored.region==l.region,"Disk vault flag")
	check(restored.done("chest")==l.done("chest") and restored.done("secret")==l.done("secret"),"Independent vault marks")
	check(restored.layouts==l.layouts and restored.marks==l.marks,"Legacy progress preserved")

func exercise(i:int):
	var label:=Vault.title(i)+" / "
	l.layouts[i]=4
	var old:="%d/0/chest"%i
	l.marks[old]=true
	l.enter_vault(i)
	check(l.vault and l.kind=="dungeon" and l.data.layout==Vault.ID,label+"Separate expedition")
	check(l.data.title==Vault.title(i) and l.vault_goal()!="",label+"Objective visible")
	check(not l.done("chest") and not l.vault_done(i),label+"No legacy marks leaked")
	check(not l.root.get_node("Реликвия").visible and l.root.get_node("Решётка").visible,label+"Sealed room")
	roundtrip()
	if i in [0,2,4,13,30,35] and not capture.is_empty():
		await snap("entry_%d"%i)
		g.command("guide_open")
		await snap("map_%d"%i)
		g.command("guide_back")
	if Vault.rule(i)!=Vault.WARDEN:
		use_point("secret")
		check(not l.done("secret"),label+"Lever needs objective")
	if Vault.rule(i)==Vault.ORDER:
		use_point("chest2")
		check(not l.done("chest2"),label+"Runes must be touched in order")
	use_point("chest")
	roundtrip()
	if i==0:
		g.command("pause")
		g.command("title")
		var disk:=ConfigFile.new()
		check(disk.load(path)==OK,label+"Read saved hero")
		var code:String=g.profiles.transfer.encode(disk)
		var restored=g.profiles.transfer.decode(code)
		check(restored!=null and restored.get_value("district","vault",0)==1,label+"Portable profile")
		g.load_profile()
		g.command("continue")
		check(l.active and l.vault and l.region==i and l.level==0 and l.near("chest"),label+"Resume on the same tile")
		check(l.done("chest") and not l.done("chest2") and l.root.get_node("chest").rotation.x<-.5,label+"Return to opened cache")
	use_point("chest2")
	for f in g.foes:
		if f.local_key=="boss" and Vault.rule(i)==Vault.WARDEN:continue
		if f.local_key!="boss" and Vault.rule(i)!=Vault.RAID:continue
		g.damage_foe(f,999999.,Vector2.RIGHT)
	check(not l._locked("secret"),label+"Objective unlocks lever")
	use_point("secret")
	check(l.done("secret") and not l.root.get_node("Решётка").visible,label+"Lever opens real gate")
	if Vault.rule(i)==Vault.WARDEN:
		use_point("relic")
		check(not l.done("relic"),label+"Undefeated guardian bars reward")
		for f in g.foes:
			if f.local_key=="boss":g.damage_foe(f,999999.,Vector2.RIGHT)
	var coins:int=g.town.data.silver
	use_point("relic")
	use_point("relic")
	check(l.vault_done(i) and g.town.data.silver==coins+56,label+"Claim reward once")
	check(not l.root.get_node("Реликвия").visible,label+"Relic removed")
	roundtrip()
	check(l.marks.has(old) and l.layouts[i]==4,label+"Original expedition untouched")
	if i==0:
		l.enter(i,"dungeon")
		check(not l.vault and l.data.layout==4 and l.done("chest") and not l.done("relic"),label+"Legacy floor resumes")
		l.enter_vault(i)
		check(l.done("relic") and not l.root.get_node("Реликвия").visible and not l.root.get_node("Решётка").visible,label+"Cleared vault persists")
	await process_frame

func run():
	maps()
	g=load("res://world.tscn").instantiate()
	g.save_path=path
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	l=g.locals
	for i in [0,1,2,3,4,5,13,30,35]:await exercise(i)
	g.queue_free()
	await process_frame
	for file in [path,path+".profiles"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	print("VAULTS ",checks," checks, ",fail," failures")
	quit(1 if fail>0 else 0)
