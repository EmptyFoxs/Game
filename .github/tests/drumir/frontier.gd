extends SceneTree
var g
var f
var w
var fail:=0
var checks:=0
var save_file:="user://frontier_%d.cfg"%Time.get_ticks_usec()
var capture:=OS.get_environment("CAPTURE")

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		fail+=1
		push_error("%s   ·  %s / %d / %s  %s"%[label,g.page,f.tab,f.camp,g.hero.position])

func frames():
	await process_frame
	await process_frame

func snap(label:String):
	if capture.is_empty() or DisplayServer.get_name()=="headless":return
	if g.page=="":g.update_camera(1.)
	await frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(capture+"/frontier_"+label+".png")

func press(cmd:String):
	await frames()
	check(g.hud.zones.has(cmd),"Missing "+cmd)
	if not g.hud.zones.has(cmd):return
	var box:Rect2=g.hud.zones[cmd]
	check(Rect2(Vector2.ZERO,g.hud.size).encloses(box),"Overflow "+cmd)
	for down in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.index=1
		e.position=box.get_center()
		e.pressed=down
		g.hud._input(e)

func spawn():
	g=load("res://world.tscn").instantiate()
	g.save_path=save_file
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	f=g.frontier
	w=g.wild
	await frames()

func open():
	await press("adventure_open")
	await press("adv_pet")
	check(g.page=="frontier" and paused,"Adventure menu route")

func test_area():
	var spread:={}
	for i in w.count():
		var site:Vector2=f._find(i)
		check(site!=Vector2.INF and w.data.land(site) and site.distance_to(w.center(i))>23. and w.region(site)==i,"Hunting site %d"%i)
		spread[f.PETS[i]]=spread.get(f.PETS[i],0)+1
	check(spread.size()==6,"Six animal companions")
	for k in spread:check(spread[k]==6,"Six habitats for each animal")

func check_hunt():
	await open()
	await snap("hunt")
	await press("fr_hunt")
	check(g.page=="" and w.active and f.camp==0 and w.travel_target==f.spot,"Track from town")
	for i in 1200:
		g.step(1./60.)
		if w.danger() or g.page!="":break
	var quarry:Dictionary=f._quarry()
	check(not quarry.is_empty(),"Prey spawns in the field")
	if quarry.is_empty():return
	check(not quarry.pack.story and quarry.pack.region==0,"Separate from quest encounters")
	await snap("quarry")
	var saved:=ConfigFile.new()
	f.write(saved)
	f.read_save(saved)
	check(f.camp==0 and not f.rescued and not f._quarry().is_empty(),"Active hunt persists")
	g.damage_foe(quarry,99999.,Vector2.RIGHT)
	check(f.food==1 and f.rescued and f.wins==1 and f.watch[0]>w.travel_time,"Reward once")
	g.damage_foe(quarry,99999.,Vector2.RIGHT)
	check(f.food==1 and f.wins==1,"No second reward")
	g.hero.position=g.floor_pos(f.spot+Vector2.ONE*.9)
	for foe in g.foes:
		if not foe.dead:foe.active=false
	w.stop_walk()
	f.tick(1./60.)
	check(g.page=="" and f.animal!=null,"Meet rescued animal before dialogue")
	await snap("rescue")
	for i in 110:f.tick(1./60.)
	check(g.page=="frontier" and f.animal!=null,"Meet the visible animal")
	await snap("tame")
	await press("fr_call2")
	check(f.trust==0 and f.food==1,"Wrong move does not consume food")
	for i in 3:await press("fr_call%d"%f.signal_id())
	check(f.food==0 and f.party.slots[0]==0 and f.camp==-1 and f.tab==2,"Bond and equip")
	await snap("party")
	g.town.data.silver=0
	await press("fr_friend6")
	await press("fr_select")
	check(f.party.xp[6]<0,"Cannot hire for free")
	g.town.data.silver=120
	await press("fr_select")
	check(g.town.data.silver==96 and f.party.slots==[0,6],"Separate human slot")
	await snap("guard")
	await press("fr_select")
	await press("fr_select")
	check(g.town.data.silver==96,"Rehire is free")
	await press("fr_back")
	check(g.page=="","Return to world")
	w.enter(w.START)
	for i in 45:g.step(.016)
	check(f.party._valid(f.party.models[0]) and f.party._valid(f.party.models[1]),"Visible group after travel")
	await snap("field")

func fish():
	w.enter(Vector2(-420,16))
	g.step(.016)
	check(w.sail(),"At sea")
	await open()
	await press("fr_cast")
	f.menu_tick(.02)
	await press("fr_pull")
	check(f.food==0 and f.fish_total()==0 and not f.waiting,"Miss gives no reward")
	await press("fr_cast")
	f.menu_tick(13.01)
	check(not f.waiting and f.food==0,"Line timeout")
	await press("fr_cast")
	for j in 3:
		for i in 210:
			f.menu_tick(1./60.)
			if absf(f.hook-f.center)<.027:break
		if j==1:await snap("fishing")
		await press("fr_pull")
	var before:int=g.town.data.silver
	check(f.food==3 and f.fish_total()==1 and f.fish_id>=6 and not f.waiting,"Precise catch")
	g.command("fr_pull")
	check(g.town.data.silver==before and f.food==3,"Catch rewarded once")
	check(f.left()==2,"One fish used from the local school")
	var tile:Vector2i=w.cell(w.pos())
	f.schools[tile][1]=3
	g.command("fr_cast")
	check(not f.waiting and f.left()==0,"Empty school stops casts")
	f.schools[tile][1]=1
	await press("fr_tab2")
	for i in 6:
		await press("fr_friend%d"%i)
		await snap("pet%d"%i)
	await press("fr_friend0")
	for j in 3:await press("fr_feed")
	check(f.party.rank(0)==2 and f.food==0,"Experience from feeding")
	await press("fr_back")
	check(g.page=="adventure","Navigation stack")
	g.save_game()
	var cfg:=ConfigFile.new()
	cfg.load(save_file)
	var transfer=preload("res://profiles/transfer.gd").new()
	var copy=transfer.decode(transfer.encode(cfg))
	check(copy!=null and copy.get_value("frontier","xp",[])[0]==6,"Profile transfer")
	g.queue_free()
	await frames()
	await spawn()
	check(f.party.xp[0]==6 and f.party.slots==[0,6] and f.wins==1 and f.fish_total()==1 and f.stock_at(tile)==2,"Save and restart")

func combat():
	g.command("continue")
	w.enter(w.START)
	var enemy=g.spawn_enemy("knight",1.,5.)
	enemy.active=true
	enemy.maximum=1000.
	enemy.hp=1000.
	var p=f.party
	for id in 9:
		p.reset()
		p.xp[id]=12
		p.choose(id)
		p.locks.fill(0.)
		g.hp=g.max_hp*.35
		g.mana=0.
		g.invulnerable=0.
		enemy.wind=.96
		enemy.stun=0.
		enemy.pressure=0.
		g.paths.cd=[6.,4.]
		var hp:float=enemy.hp
		for i in 20:p.tick(.016)
		check(p.locks[int(id>=6)]>0,"Cooldown %d"%id)
		match id:
			0,3:check(enemy.hp<hp,"Animal damage")
			1:check(enemy.pressure>.3,"Wolf pressure")
			2,7:check(g.hp>g.max_hp*.35,"Healing")
			4:check(g.invulnerable>0.,"Protection")
			5:check(g.mana>0.,"Mana")
			6:check(enemy.stun>0.,"Interruption")
			8:check(g.paths.cd[0]<6.,"Shorter cooldowns")
		f.kill({"kind":"boss"})
		check(p.xp[id]==15,"Three experience for a boss")
	g.spawn_stage(0,true)
	f.read_save(ConfigFile.new())
	check(p.slots==[-1,-1] and f.camp==-1 and f.wins==0 and f.food==0,"Existing heroes start fresh")

func run():
	await spawn()
	g.draft.preset()
	g.command("enter")
	test_area()
	await check_hunt()
	if fail==0:await fish()
	if fail==0:combat()
	g.queue_free()
	await frames()
	for path in [save_file,save_file+".profiles"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("FRONTIER ",checks," checks, ",fail," failures")
	quit(1 if fail>0 else 0)
