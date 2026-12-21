extends SceneTree

var g
var guild
var w
var h
var checks:=0
var errors:=0
var path:="user://guild17-%d.cfg"%Time.get_ticks_usec()

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		errors+=1
		if errors<=12:push_error(label)

func frames():
	h.queue_redraw()
	await process_frame
	await process_frame

func snap(label:String):
	var dest:=OS.get_environment("CAPTURE")
	if dest.is_empty() or DisplayServer.get_name()=="headless":return
	await frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(dest+"/"+label+".png")

func tap(id:String):
	await frames()
	check(h.zones.has(id),"No touch target "+id+" on "+g.page)
	if not h.zones.has(id):return
	var b:Rect2=h.zones[id]
	check(Rect2(Vector2.ZERO,h.size).encloses(b) and b.size.y>=48,"Size "+id)
	for other in h.zones:
		if other!=id:check(not b.intersects(h.zones[other]),id+" overlaps "+other)
	for pressed in [true,false]:
		var event:=InputEventScreenTouch.new()
		event.index=1
		event.pressed=pressed
		event.position=b.get_center()
		h._input(event)
	await frames()

func collect(i:int):
	# Use actual nodes of the matching type and solve every timed strike.
	var area:int=guild.REGION[i]
	var slot:int=guild.MATERIAL[i]
	var harvest=w.harvest
	w.enter(w.center(area)+w.START)
	guild.current=i
	for n in guild.TARGET[i]:
		var point:Vector2=guild.objective().point
		check(w.region(point)==area and w.data.land(point),"Rich region for "+str(i))
		w.stream(point,true)
		var node:={}
		for obj in w.objs.values():
			if obj.get("slot")==slot and obj.pos==point and w.available(obj):
				node=obj
				break
		check(not node.is_empty(),"Available deposit under pin "+str(i))
		if node.is_empty():return
		g.hero.position=g.floor_pos(point)
		if n==0:
			w.use(node.key)
			harvest.cancel()
			check(guild.counts[i]==0,"Cancel without progress")
		w.use(node.key)
		check(harvest.active() and harvest.item==slot,"Gathering started")
		for stroke in harvest.rounds:
			for tick in 240:
				if harvest.recovery<=0 and absf(harvest.cursor()-harvest.center)<.026:break
				harvest.tick(1./60.)
			g.command("harvest_hit")
		check(harvest.final and harvest.perfect==harvest.rounds and w.depleted.has(node.key),"Finished harvesting "+node.key)
		g.command("harvest_hit")
		harvest.tick(.53)
		check(guild.counts[i]==n+1,"A perfect node is only one deposit")
		check(guild.objective().point!=point,"Map moves on after harvest")
	check(guild.objective().point==null,"Go to crafting directly")

func samples():
	g.panel("heirs")
	await tap("guild17")
	for i in 3:
		var id:String=guild.PROOF[i]
		await tap("guild17:"+str(i))
		check(not guild.sample[i] and guild.progress(i)==1,"Awaiting sample")
		await tap("guild17:recipe")
		check(g.page=="crafting" and g.crafting.selected==id,"Selected correct recipe "+id)
		await tap("craft_make")
		check(g.crafting.stock(id)>0 and guild.sample[i],"Direct crafted sample "+id)
		await tap("craft_back")
		check(g.page=="guild17" and guild.progress(i)==2,"Return after sample")
		check(guild.objective().point==w.center(guild.REGION[i])+g.locals.DEPTH,"Enter dungeon")
		guild.act("guild17:enroll")
		check(not guild.learned[i],"Cannot claim before proof")

func expedition():
	var l=g.locals
	l.enter(1,"dungeon",99)
	for f in g.foes:g.damage_foe(f,999999.,Vector2.RIGHT)
	check(guild.deed[1] and l.done("boss"),"Guardian victory")
	for key in ["secret","chest"]:
		g.hero.position=g.floor_pos(l.sites[key].pos)
		g.command("nearby")
		check(l.done(key),"Interacted with "+key)
	check(guild.deed==[true,true,true],"All expedition proofs")
	g.panel("guild17")
	var old:int=g.town.data.silver
	guild.act("guild17:enroll")
	check(guild.learned.count(true)==0 and g.town.data.silver==old,"Can't claim in dungeon")
	check(guild.objective().point==w.center(1)+l.DOOR,"Return to town on map")
	l.enter(1,"city")
	g.panel("guild17")

func awards():
	var before:int=g.town.data.silver
	for i in 3:
		await tap("guild17:"+str(i))
		if i==0:await snap("guild17-ready")
		await tap("guild17:enroll")
		var expected:=before+18*(i+1)
		check(guild.learned[i] and g.town.data.silver==expected and guild.objective().done,"Title and silver")
		guild.act("guild17:enroll")
		check(g.town.data.silver==expected,"No duplicate grant")
		if i==0:
			await tap("guild17:use")
			check(guild.equipped==-1,"School is a supplement to a specialization")
			g.paths.selected=0
		g.paths.swap_lock=1.
		guild.act("guild17:use")
		check(guild.equipped!=i,"Battle lock")
		g.paths.swap_lock=0.
		await tap("guild17:use")
		check(guild.equipped==i and guild.active(),"One school at a time")
		if i==2:await snap("guild17")
	await tap("guild17:use")
	check(guild.equipped==-1,"Can unequip")
	await tap("guild17:use")
	await tap("heirs")
	check(g.page=="heirs","Back to hub")
	check(g.crafting.output("dust")==3,"Third dust")
	check(g.gear.temper.price(g.gear,2,false)==24,"Discount on tempering")
	check(g.crafting.duration("stone")==140 and g.crafting.duration("mist")==5,"Long boon, short invulnerability")
	g.crafting.open("stone")
	g.crafting.use("stone")
	check(g.crafting.buffs.get("stone")==140.,"Longer tonic on use")
	g.save_game()
	g.load_profile()
	check(g.crafting.buffs.get("stone")==140.,"Extended duration survives reload")
	g.crafting.buffs.clear()

func combat():
	g.spawn_stage(1)
	g.panel("")
	g.grace=0.
	g.max_hp=1000.
	g.armor_bonus=0.
	g.weapon_bonus=0.
	var schools:={}
	for job in 3:
		g.build.job=job
		g.build.preset()
		for branch in 4:
			g.paths.selected=branch
			g.paths.reset_combat()
			for prof in 3:
				guild.equipped=prof
				schools[guild.mask(prof)]=true
				check(guild.active() and g.paths.loadout[branch].size()==4,"Additive school for "+g.paths.title())
				match prof:
					0:
						g.hp=450.
						g.invulnerable=0.
						g.take_hit(100.,null)
						check(g.hp==359.,"9 percent reduction at 45 percent health")
						g.hp=451.
						check(guild.mitigation()==0.,"No reduction beyond threshold")
					1:
						var enemy=g.spawn_enemy("knight",0.,3.)
						enemy.hp=5000.
						enemy.maximum=5000.
						var hunter:bool=g.paths.active()==g.paths.HUNTER
						g.damage_foe(enemy,100.,Vector2.UP)
						var hp:float=enemy.hp
						check(hp==5000.-(130. if hunter else 108.),"Opening hit "+g.paths.title())
						g.damage_foe(enemy,100.,Vector2.UP)
						check(enemy.hp==hp-100.,"Opener does not repeat")
					2:
						var enemy=g.spawn_enemy("knight",0.,3.)
						g.paths.clock=7.
						g.paths.cd=[1.,.2,0.,1.5]
						g.paths.ready_at={1:8.,2:7.2,3:6.,4:8.5,13:10.}
						g.damage_foe(enemy,9999.,Vector2.UP)
						check(is_equal_approx(g.paths.cd[0],.55) and g.paths.cd[1]==0. and g.paths.cd[2]==0. and is_equal_approx(g.paths.cd[3],1.05),"Cooldown reduction and lower bound")
						check(is_equal_approx(g.paths.ready_at[13],9.55) and g.paths.ready_at[2]==7.,"Reserve skills also recover")
						g.damage_foe(enemy,9999.,Vector2.UP)
						check(is_equal_approx(g.paths.cd[0],.55),"No bonus from a dead target")
	check(schools.size()==9,"Three class names for each trade")
	g.build.job=1
	g.build.preset()
	g.paths.selected=0
	g.spawn_stage(0,true)
	g.panel("guild17")

func storage():
	g.save_game()
	var cfg:=ConfigFile.new()
	check(cfg.load(path)==OK,"Persist saved game")
	var dec=g.profiles.transfer.decode(g.profiles.transfer.encode(cfg))
	check(dec!=null,"Character code round trip")
	var cash:int=g.town.data.silver
	guild.fresh()
	check(guild.learned.count(true)==0 and guild.equipped==-1 and guild.counts==[0,0,0],"No cross-profile leak")
	if dec!=null:
		guild.read_save(dec)
		check(guild.learned==[true,true,true] and guild.equipped==2 and guild.counts==[3,5,3],"Transferred all three")
		for i in 3:
			guild.act("guild17:"+str(i))
			guild.act("guild17:enroll")
		check(g.town.data.silver==cash,"Transfer cannot repeat rewards")
	cfg.set_value("guild17","counts",[-1,"5",1])
	cfg.set_value("guild17","current",-3)
	guild.read_save(cfg)
	check(guild.learned.count(true)==0 and guild.equipped==-1 and guild.current==0,"No phantom awards or invalid indexes")
	cfg.erase_section("guild17")
	guild.read_save(cfg)
	check(guild.deed.count(true)==3 and guild.learned.count(true)==0 and not guild.active(),"0.16 cleared dungeon proof without rewards")
	guild.read_save(ConfigFile.new())
	check(guild.deed.count(true)==0 and guild.counts==[0,0,0],"0.16 unplayed profile starts at zero")

func run():
	OS.set_environment("ECHO_QA","1")
	g=load("res://world.tscn").instantiate()
	g.save_path=path
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	h=g.hud
	w=g.wild
	guild=g.guild17
	g.draft.preset()
	g.command("enter")
	g.panel("heirs")
	await tap("guild17")
	await snap("guild17-start")
	await tap("guild17:pin")
	check(g.page=="tracker" and g.tracker.active()==g.tracker.Pin.GUILD17 and g.tracker.point()==guild.objective().point,"Journal and map")
	g.tracker._action(g.tracker.active())
	check(g.page=="guild17","Return from journal")
	var sea:Vector2=guild.deposit(21,6)
	check(not w.data.land(sea) and w.salvage_site(w.cell(sea)).get("pos")==sea,"Reachable sea cache")
	for i in 3:collect(i)
	await samples()
	expedition()
	await awards()
	combat()
	storage()
	g.queue_free()
	await process_frame
	for f in [path,path+".profiles"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	print("GUILD17 ",checks," checks, ",errors," failures")
	quit(1 if errors>0 else 0)
