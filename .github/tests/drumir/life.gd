extends SceneTree

var profile:="user://drumir_life_%d.cfg"%Time.get_ticks_usec()
var capture:=OS.get_environment("CAPTURE")
var checks:=0
var failed:=0
var game
var life
var w

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failed+=1
		push_error("%s   [%s / %s / %d]"%[what,game.page,life.page,life.selected])

func frames():
	await process_frame
	await process_frame

func snap(name:String):
	if capture.is_empty() or DisplayServer.get_name()=="headless":return
	await frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(capture+"/life_"+name+".png")

func cmd(action:String):
	game.command("life_"+action)

func tap(action:String):
	await frames()
	var zones:Dictionary=game.hud.zones
	var key:="life_"+action
	check(zones.has(key),"Touch target "+key)
	if not zones.has(key):return
	var box:Rect2=zones[key]
	check(Rect2(Vector2.ZERO,game.hud.size).encloses(box),"Button fits "+key)
	for down in [true,false]:
		var event:=InputEventScreenTouch.new()
		event.index=1
		event.position=box.get_center()
		event.pressed=down
		game.hud._input(event)

func spawn():
	game=load("res://world.tscn").instantiate()
	game.save_path=profile
	root.add_child(game)
	game.sound.set_enabled(false)
	game.set_process(false)
	game.set_physics_process(false)
	life=game.life
	w=game.wild
	await frames()

func room(kind:String,region:=0):
	game.locals.enter(region,kind)
	game.hero.position=game.floor_pos(game.locals.sites[kind].pos)
	game.locals.use(kind)
	check(game.page=="life" and life.page==kind and life.city==region,"Interaction "+kind)

func city(key:String,region:=0):
	game.locals.enter(region,"city")
	game.hero.position=game.floor_pos(game.locals.sites[key].pos)
	game.locals.use(key)
	check(game.page=="life","Town action "+key)

func migration():
	var cfg:=ConfigFile.new()
	life.read_save(cfg)
	check(life.home==-1 and life.reputation.size()==w.count() and life.power()==0.,"Older profile")
	cfg.set_value("life","home",999)
	cfg.set_value("life","relics",[-2,"",0])
	cfg.set_value("life","reputation",[2,"unexpected","-8"])
	cfg.set_value("life","order",{"kind":7,"from":1})
	life.read_save(cfg)
	check(life.home==-1 and life.relics==[0,0,0] and life.reputation[1]==0 and life.order.is_empty(),"Reject bad data")
	life.fresh()
	var details:={}
	for region in w.count():
		for kind in ["citizen","merchant","guard","board","inn","forge","market","house","cellar","castle","temple","log"]:
			life.open(kind,region)
			var menu:Dictionary=life.pages.make(life)
			if kind=="citizen":details[menu.text]=true
			var ok:bool=menu.rows.size() in range(1,8)
			for i in menu.rows.size():
				life.selected=i
				menu=life.pages.make(life)
				ok=ok and not menu.text.is_empty() and not menu.heading.is_empty() and menu.actions.size()<=2 and menu.facts.size()<=3
			check(ok,"Panel %s in %d"%[kind,region])
		check(life.destination(region)!=region,"Unique convoy destination")
	check(details.size()==w.count(),"A local story for every town")
	cmd("back")

func farm():
	room("house")
	var house=game.locals.root
	check(not house.get_node("HouseStove").visible,"Unfurnished house")
	var hearth:Vector2=game.xz(house.get_node("HouseStove").position)
	check(game.locals.nav.valid(hearth,.3),"No invisible furnishings")
	await tap("deed")
	check(life.home==-1 and game.town.data.silver==12,"No purchase without funds")
	game.town.data.silver=500
	game.gear.materials=[36,40,36,36,24,24]
	game.gear.pearls=3
	await tap("deed")
	check(life.home==0 and game.town.data.silver==465,"Buy home")
	for i in [1,2,3]:
		cmd("row%d"%i)
		cmd("build")
	check(life.built==[1,1,1] and house.get_node("HouseStove").visible and house.get_node("HouseTray").visible and house.get_node("HouseRack").visible,"Three visible furnishings")
	check(not game.locals.nav.valid(hearth,.3),"Furnished house collision")
	await snap("house")
	await tap("go_bed")
	await tap("plant")
	cmd("row2")
	cmd("plant")
	life.tick(200.)
	check(life.crops[0]==50. and life.crops[2]==130.,"Menus pause growth")
	cmd("back")
	cmd("back")
	life.tick(53.)
	check(life.crops[0]<=.01 and life.crops[2]==77.,"Plots grow independently")
	room("house")
	cmd("row3")
	cmd("go_bed")
	var flax:int=game.gear.stock(3)
	cmd("harvest")
	cmd("harvest")
	check(game.gear.stock(3)==flax+3 and life.crops[0]==0.,"Harvest only once")
	room("cellar")
	await tap("row6")
	await tap("deposit")
	check(game.gear.pearls==2 and life.chest[6]==1,"Pearl transfer")
	await snap("cellar")
	room("house",1)
	cmd("move")
	check(life.home==1 and life.chest[6]==1 and life.built==[1,1,1] and life.crops[2]==77.,"Move home without losses")
	game.hp=10.
	game.mana=2.
	game.potions=0
	cmd("row1")
	cmd("sleep")
	check(game.hp==game.max_hp and game.mana==game.max_mana and game.potions>=3,"Hearth restores supplies")

func trade():
	room("market")
	var before:int=game.gear.stock(0)
	var stock:int=w.trade._left(0,0,true)
	await tap("buy")
	check(game.gear.stock(0)==before+1 and w.trade._left(0,0,true)==stock-1,"Shared market inventory")
	await tap("sell")
	check(game.gear.stock(0)==before,"Sell back")
	room("forge")
	cmd("row2")
	await snap("forge")
	for i in 3:
		cmd("row%d"%i)
		for count in 5:cmd("craft")
	check(life.goods==[6,6,6] and life.mastery==[5,5,5],"Skill bonus and all trades")
	var hp:float=game.max_hp
	var damage:float=game.weapon_bonus
	var armor:float=game.armor_bonus
	var kit:Array=game.gear.worn.duplicate()
	await tap("row3")
	await tap("go_relics")
	for i in 3:
		cmd("row%d"%i)
		cmd("forge")
	check(life.relics==[2,2,2] and is_equal_approx(game.weapon_bonus,damage+.06) and is_equal_approx(game.armor_bonus,armor+.04) and game.max_hp==hp+24 and game.gear.worn==kit,"Real stat bonuses without replacing kit")
	await snap("relics")
	for slot in 3:
		var mount=game.hero._rig.get_node_or_null("CityRelic%d"%slot)
		check(is_instance_valid(mount) and mount.get_child(0).mesh.get_surface_count()==1,"Wearable relic mesh %d"%slot)
	game.gear.clear_preview()
	check(not game.hero._rig.has_node("CityRelic0"),"Relics hidden on creation preview")
	game.gear.apply()
	check(game.hero._rig.has_node("CityRelic0"),"Restore relics on hero")
	cmd("equip")
	check(game.max_hp==hp and not game.hero._rig.has_node("CityRelic2"),"Remove charm")
	cmd("equip")
	life.open("merchant",0)
	cmd("row1")
	cmd("go_exports")
	var purse:int=game.town.data.silver
	cmd("export")
	check(game.town.data.silver==purse+18 and life.goods[0]==2,"Sell refined goods")
	room("inn")
	game.hp=1.
	cmd("rest")
	check(game.hp==game.max_hp,"Inn")
	room("temple")
	cmd("bless")
	check(is_equal_approx(game.weapon_bonus,damage+.09),"Temple effect")
	cmd("back")
	life.tick(301.)
	check(is_equal_approx(game.weapon_bonus,damage+.06),"Temple effect expires")

func orders():
	city("citizen1",35)
	check(life.speaker==game.locals.sites.citizen1.title and life.message==game.locals.sites.citizen1.say,"Correct local resident and greeting")
	cmd("row1")
	check(life.pages.make(life).heading==life.Lore.TOWNS[35][1],"Local problem in the last region")
	city("merchant1",2)
	cmd("go_market")
	check(life.page=="market" and life.city==2,"Street trader opens local market")
	city("guard1",2)
	cmd("row1")
	cmd("go_board")
	check(life.page=="board" and life.city==2,"Watchman opens local board")
	room("castle")
	await tap("join")
	check(life.guild==0,"First guild")
	city("board")
	await snap("board")
	await tap("take")
	var item:int=life.order.mat
	var quantity:int=life.order.goal
	var before:int=game.gear.stock(item)
	await tap("claim")
	cmd("claim")
	check(life.order.is_empty() and life.reputation[0]==2 and life.standing[0]==1 and game.gear.stock(item)==before-quantity,"Supply consumes materials and cannot be claimed twice")
	cmd("take")
	check(life.order.is_empty(),"Town order cooldown")
	city("board",2)
	cmd("row1")
	cmd("take")
	game.emit_event("kill",1,"worker")
	check(life.progress()==0,"No wrong-region credit")
	for n in 3:game.emit_event("kill",2,"worker")
	life.open("board",1)
	cmd("claim")
	check(not life.order.is_empty(),"Cannot hand in at a different board")
	life.open("board",2)
	cmd("claim")
	city("board",3)
	cmd("row3")
	cmd("take")
	game.emit_event("boss",3,"world")
	check(not life.ready(),"Dungeon order rejects world boss")
	game.locals.enter(3,"dungeon")
	game.hero.position=game.floor_pos(game.locals.sites.secret.pos)
	game.locals.use("secret")
	check(game.locals.done("secret") and life.ready(),"Dungeon secret resolves order")
	life.open("board",3)
	cmd("claim")
	check(life.standing[0]==3 and is_equal_approx(life.armor(),.05),"Guild rank grants defense")
	life.open("castle",3)
	cmd("row1")
	cmd("join")
	check(life.guild==1 and life.standing[0]==3 and is_equal_approx(life.armor(),.04),"Switch guild and retain standing")
	life.open("log",3)
	cmd("buy")
	cmd("go_bed")
	cmd("move")
	check(life.home==1 and life.page=="log","Journal cannot purchase house or access remote shops")

func convoy():
	city("board",4)
	cmd("row2")
	cmd("take")
	check(life.is_escort(),"Convoy accepted")
	var finish:int=life.order.to
	life.open("board",finish)
	cmd("claim")
	check(life.is_escort() and not life.ready(),"No free delivery by portal")
	w.enter(w.center(4))
	game.panel("")
	life.tick(.016)
	check(not life.cart.safe(w),"No ambush in town")
	game.hero.position=game.floor_pos(w.center(4)+Vector2(12,0))
	life.tick(.016)
	check(life.order.metres==0.,"No shortcut mileage")
	for i in range(13,67):
		if game.page!="":break
		game.hero.position=game.floor_pos(w.center(4)+Vector2(i,0))
		w.stream(w.pos(),true)
		life.tick(.10)
	check(life.page=="road" and life.order.stage==1,"Road incident after walking on land")
	check(is_instance_valid(life.cart.wagon) and life.cart.wagon.visible,"Cart follows on land")
	await snap("road")
	cmd("back")
	game.update_camera(1.)
	await snap("convoy")
	life.open("log",4)
	cmd("go_contracts")
	cmd("road")
	cmd("fight")
	var key:String=life._key()
	check(life.escort_pack(key) and w.packs._ambushes.has(key),"Real bandits")
	var mid:=ConfigFile.new()
	life.write(mid)
	life.read_save(mid)
	check(life.escort_pack(key) and life.order.stage==2 and life.order.to==finish,"Persist unfinished ambush")
	w.packs.tick(.3)
	var killed:=0
	for f in game.foes:
		if f.has("pack") and f.pack.group==key:
			w.packs.kill(f)
			killed+=1
	life.tick(.1)
	check(killed==2 and life.ready(),"Both bandits defeated")
	life.open("board",finish)
	cmd("claim")
	check(life.order.is_empty() and life.reputation[finish]>=2 and life.reputation[4]>=1,"Delivery at destination")

func alternatives():
	w.enter(w.center(4)+Vector2(42,0))
	for choice in 4:
		life.open("board",6)
		cmd("row2")
		cmd("take")
		life.order.event=choice
		life.order.stage=1
		life.open("log",4)
		cmd("go_contracts")
		w.sea.mode=true
		cmd("road")
		check(life.page=="contracts" and life.order.stage==1,"No incident at sea")
		w.sea.mode=false
		cmd("road")
		check(life.page=="road","Reopen road choice %d"%choice)
		var before:Array=[game.town.data.silver,game.gear.stock(1),game.gear.stock(3),game.gear.stock(4)]
		if choice==0:
			game.town.data.silver=0
			cmd("resolve")
			check(life.order.stage==1 and game.town.data.silver==0,"Cannot spend missing coins")
			game.town.data.silver=before[0]
		cmd("resolve")
		var after:Array=[game.town.data.silver,game.gear.stock(1),game.gear.stock(3),game.gear.stock(4)]
		check(life.ready() and before[choice]-after[choice]==[8,1,2,0][choice],"Peaceful choice %d"%choice)
		life.open("log",4)
		cmd("go_contracts")
		cmd("row1")
		cmd("go_cancel")
		cmd("cancel")
		check(life.order.is_empty() and life.page=="log" and not life.pages.make(life).rows.is_empty(),"Cancel from journal %d"%choice)
	life.open("board",6)
	cmd("row2")
	cmd("take")
	life.order.stage=1
	life.open("road",4)
	cmd("fight")
	var key:String=life._key()
	check(w.packs._ambushes.has(key),"Ambush before cancellation")
	var other:Vector2=w.pos()+Vector2(20,0)
	w.packs.ambush(other,["guard"])
	life.open("log",4)
	cmd("go_contracts")
	cmd("row1")
	cmd("go_cancel")
	cmd("cancel")
	check(not w.packs._ambushes.has(key) and w.packs._ambushes.has(w.packs._quest_key(other)),"Dismiss only own group on cancellation")
	w.packs.pacify(other)

func run():
	await spawn()
	game.command("enter")
	check(game.has_save,"New game")
	migration()
	await farm()
	await trade()
	await orders()
	await convoy()
	alternatives()
	game.save_game()
	game.queue_free()
	await frames()
	await spawn()
	check(life.home==1 and life.crops[2]<=.01 and life.crops[2]>0. and life.chest[6]==1,"Persist goods and crop")
	check(life.guild==1 and life.standing[0]==3 and life.relics==[2,2,2] and life.mastery==[5,5,5],"Persist guild, relics and skills")
	check(life.order.is_empty() and life.cooldown[4]>0.,"Persist contract cooldown")
	game.command("continue")
	room("cellar",1)
	cmd("row6")
	cmd("withdraw")
	check(life.chest[6]==0 and game.gear.pearls==3,"Take back stored pearl")
	game.queue_free()
	await frames()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("LIFE   %d checks   %d failures"%[checks,failed])
	quit(1 if failed>0 else 0)
