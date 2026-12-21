extends SceneTree

var g
var r
var count:=0
var errors:=0
var cfg_path:="user://relics_"+str(Time.get_ticks_usec())+".cfg"
var dest:=OS.get_environment("CAPTURE")

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(result:bool,what:String):
	count+=1
	if not result:
		errors+=1
		push_error(what)

func frame():
	await process_frame
	await process_frame

func snap(label:String):
	if dest.is_empty() or DisplayServer.get_name()=="headless":return
	await frame()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(dest+"/"+label+".png")

func tap(key:String):
	await frame()
	var zones:Dictionary=g.hud.zones
	check(zones.has(key),"Missing "+key+" on "+g.page)
	if not zones.has(key):return
	var b:Rect2=zones[key]
	check(Rect2(Vector2.ZERO,g.hud.size).encloses(b) and b.size.y>=51,"Size "+key)
	for other in zones:
		if other!=key:check(not b.intersects(zones[other]),key+" overlaps "+other)
	for down in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.pressed=down
		e.position=b.get_center()
		e.index=1
		g.hud._input(e)
	await frame()

func equip_and_ui():
	g.command("gear_open")
	await tap("rel15_open")
	check(g.page=="rel15" and paused,"Paused in soul forge")
	await tap("rel15_wake")
	check(not r.active,"Cannot bind before requirement")
	await tap("rel15_view")
	check(r.preview and not g.hero._rig.has_node("SoulForge"),"Preview stays off hero")
	await snap("preview")
	await tap("rel15_right")
	await tap("rel15_left")
	await tap("rel15_tab1")
	await tap("rel15_style2")
	check(r.style==2,"Heavy selected")
	await snap("balance")
	await tap("rel15_tab2")
	await tap("rel15_set1")
	check(g.gear.worn==[0,0,0,0],"Empty templates grant nothing")
	g.gear.made=[3,2,3,1,3,3,3,0,1,2,2,1]
	await tap("rel15_set0")
	check(g.gear.worn==[3,3,3,3] and r._full(0),"Full Dawn")
	check(is_equal_approx(r.blade({"grip":0},{"hp":100,"maximum":100},2,false,100.),114.),"Dawn finisher")
	await tap("rel15_set1")
	check(g.gear.worn==[5,4,6,3] and not r._full(1),"Incomplete set keeps earlier cloak")
	var ratio:float=g.hp/g.max_hp
	g.gear.made[7]=3
	await tap("rel15_set1")
	check(g.gear.worn==[5,4,6,6] and is_equal_approx(g.hp/g.max_hp,ratio),"Set equip preserves HP ratio")
	g.hp=g.max_hp*.38
	check(is_equal_approx(r.guard(100.),85.),"Dusk wounded")
	await tap("rel15_set2")
	check(g.gear.worn==[7,8,8,7] and is_equal_approx(g.gear.sailing(),.2),"Tide boat")
	await snap("sets")
	await tap("rel15_back")
	check(g.page=="workshop","Return to workshop")
	await snap("workshop")
	await tap("gear_back")
	check(g.page=="" and g.visible,"Return to town")
	g.panel("atlas15")
	await tap("rel15_open")
	check(g.menu_back() and g.page=="atlas15","Hardware back to atlas")
	g.panel("")

func award():
	g.quest_taken=true
	g.spawn_stage(1)
	g.cooldown[2]=1.
	var foe=g.foes[0]
	g.damage_foe(foe,100000.,Vector2.UP)
	check(r.souls==1 and is_equal_approx(g.cooldown[2],.55),"Soul and Tide cooldown on real kill")
	r.fallen(foe)
	check(r.souls==1,"Fallen body count once")
	g.arena14.active=true
	r.fallen(g.foes[1])
	check(r.souls==1,"Arena cannot farm souls")
	g.arena14.active=false
	for i in 4:r.fallen({"kind":"archer","node":foe.node})
	check(r.level()==1,"First soul threshold")
	g.spawn_stage(0,true)
	g.panel("atlas15")
	g.command("rel15_open")
	g.command("rel15_wake")
	check(r.live()==1 and g.hero._rig.has_node("SoulForge"),"Soul attached")
	g.command("rel15_back")
	g.panel("")
	g.hp-=20.
	g.mana-=12.
	r.fallen({"kind":"knight","node":g.hero})
	check(is_equal_approx(g.hp,g.max_hp-16.) and is_equal_approx(g.mana,g.max_mana-9.),"Restoration")
	for i in 12:r.fallen({"kind":"archer","node":g.hero})
	check(r.level()==1,"Need seal at 18")
	r.event("siege",1,"defend")
	check(r.level()==2 and r.wakes==1,"Siege seal")
	for i in 2:r.fallen({"kind":"boss","node":g.hero})
	check(r.souls==26 and r.wakes==3,"Boss souls")
	for i in 30:r.fallen({"kind":"knight","node":g.hero})
	check(r.souls==48 and r.level()==3 and r.wakes==3,"Max level")
	check(r.embers.size()==5,"Bound simultaneous spirits")
	r.step(.3)
	g.hud.queue_redraw()
	await frame()
	r.step(.3)
	check(r.embers.is_empty(),"Spirit lifetime")
	g.panel("atlas15")
	await tap("rel15_open")
	await tap("rel15_oath1")
	await snap("ward")
	r.parry()
	check(is_equal_approx(r.guard(100.),60.) and r.guard(100.)==100.,"Ward once")
	r.parry()
	r.step(5.1)
	check(r.guard(100.)==100.,"Ward expires")
	await tap("rel15_oath2")
	check(is_equal_approx(r.bolt(100.,0,true,false,0),125.),"Echo benefit")
	check(is_equal_approx(r.bolt(100.,0,true,true,0),100.),"Weak shot cannot proc")
	g.mana=0.
	r.bolt(1.,2,false,false,0)
	check(g.mana==5.,"Third cast refunds mana")
	await tap("rel15_wake")
	check(not g.hero._rig.has_node("SoulForge") and not r.active,"Unequip")
	await tap("rel15_wake")
	check(g.hero._rig.has_node("SoulForge") and r.rarity(0,7)==4,"Legend restored")
	await tap("rel15_back")
	g.panel("")

func transfer():
	var cfg:=ConfigFile.new()
	g.save_game()
	check(cfg.load(cfg_path)==OK and cfg.has_section("relics"),"Saved in current profile")
	var rebuilt=g.profiles.transfer.decode(g.profiles.transfer.encode(cfg))
	check(rebuilt!=null and rebuilt.has_section("relics"),"Transferred profile")
	if rebuilt!=null:
		r.read_save(rebuilt)
		check(r.souls==48 and r.wakes==3 and r.style==2 and r.live()==3 and r.named==2,"Transfer values")
	r.read_save(ConfigFile.new())
	check(not r.active and not r.souls and not r.style,"Old profile defaults")
	var bad:=ConfigFile.new()
	bad.set_value("relics","active",1)
	bad.set_value("relics","style","x")
	bad.set_value("relics","souls",999999)
	r.read_save(bad)
	check(not r.active and not r.souls and not r.style,"Bad values ignored")
	r.read_save(cfg)

func geometry():
	var models:={}
	for job in 3:
		g.build.job=job
		g.build.preset()
		g.spawn_stage(0,true)
		for level in [1,2,3]:
			r.art.wear(g.hero,level,2)
			var node=g.hero._rig.get_node_or_null("SoulForge")
			check(is_instance_valid(node),"Soul geometry")
			if not node:continue
			var model=node.get_child(0).mesh
			var key:=hash(model.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
			check(not models.has(key),"Distinct forged silhouette")
			models[key]=true
			if job==1 and level>=2:
				var tip=node.get_node("Fang")
				r.pose(g.hero,{"grip":2},0,.53,true,false)
				check(tip.scale.y>.95,"Adamant point extends")
				r.pose(g.hero,{"grip":2},0,.94,true,false)
				check(tip.scale.y<.25,"Adamant point retracts")
		g.panel("atlas15")
		g.command("rel15_open")
		await snap("legend%d"%job)
		g.command("rel15_back")
		g.panel("")
		if job==0:
			r.parry()
			check(is_equal_approx(r.blade({"grip":0},{},0,false,100.),135.),"Parry counter")
			check(r.blade({"grip":0},{},0,false,100.)==100.,"Counter consumed")
		if job==2:
			check(is_equal_approx(r.blade({"grip":0},{"hp":5.,"maximum":10.},0,false,100.),118.),"Duelist execute")

func melee():
	g.gear.fresh()
	r.fresh()
	for job in [0,2]:
		g.build.job=job
		g.build.preset()
		for race in 3:
			g.build.race=race
			for hz in [30,60,120]:
				var durations:=[]
				var swings:=[]
				for grip in [1,0,2]:
					r.style=grip
					g.spawn_stage(1)
					g.hero.position=Vector3.ZERO
					for i in 4:
						g.foes[i].node.position=Vector3.FORWARD*[1.48,.69,3.1,-1.2][i]
						g.foes[i].hp=10000.
						g.foes[i].maximum=10000.
					for chain in 3:
						var before:float=g.foes[0].hp
						var near:float=g.foes[1].hp
						g.begin_swing(Vector2.UP)
						if chain==0:durations.append(g.length_sec)
						var contacts:=0
						var trace:=false
						while g.state=="attack":
							var previous:float=g.foes[0].hp
							g.elapsed+=1./hz
							g.update_hero(1./hz)
							if chain==0 and not trace and g.phase>=.21:
								trace=true
								swings.append(g.hero.blade_points()[1])
							if previous!=g.foes[0].hp:contacts+=1
						var label:=" j%d r%d @%d g%d c%d"%[job,race,hz,grip,chain]
						check(before>g.foes[0].hp and near>g.foes[1].hp,"Reach"+label)
						check(contacts==1 and g.foes[2].hp==10000. and g.foes[3].hp==10000.,"Unique hit"+label)
						check(g.history.back().grip==grip,"Echo memory"+label)
				check(durations[0]<durations[1] and durations[1]<durations[2],"Recovery time")
				check(swings[0].distance_to(swings[2])>.01,"Different poses")
				await process_frame

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path=cfg_path
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.job=1
	g.draft.preset()
	g.command("enter")
	r=g.relics
	await equip_and_ui()
	await award()
	transfer()
	await geometry()
	await melee()
	g.queue_free()
	await frame()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(cfg_path))
	print("RELICS15 %d checks · %d errors"%[count,errors])
	quit(int(errors>0))
