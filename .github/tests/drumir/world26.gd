extends SceneTree
var checks:=0
var failures:=0
var g

func _initialize():
	OS.set_environment("ECHO_QA","1")
	run.call_deferred()

func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",msg)

func tap(key:String):
	await process_frame
	await process_frame
	check(g.hud.zones.has(key),"button "+key)
	if not g.hud.zones.has(key):return
	var center:Vector2=g.hud.zones[key].get_center()
	for pressed in [true,false]:
		var tap_event:=InputEventScreenTouch.new()
		tap_event.index=1
		tap_event.position=center
		tap_event.pressed=pressed
		g.hud._input(tap_event)

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://world26-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	var t=g.trail
	var city:int=g.world26.FOREST
	for owner in [1,2,3]:
		t.fresh()
		g.world26.fresh()
		t.ford.route=owner
		t.ford.guard=owner
		t.ford.bell=2 if owner==2 else 1
		t.index=20
		var first:Dictionary=g.world26.profile(city).duplicate()
		check(first.route==(owner==2),"ford route")
		for i in range(20,28):
			t.index=i
			t.step=t.steps23().find("meet")
			t.begin()
			g.hero.position=g.floor_pos(t.destination)
			t.tick(.05)
			check(t.can_touch(),"walk to chapter %d"%(i+1))
			g.command("trail_use")
			check(t.cinema.active and t.cinema.cues.size()>=2,"film %d"%(i+1))
			if t.cinema.active:
				t.cinema.tick(t,2.5)
				g.command("film23_skip")
			check(g.page==t.house.PAGE,"meeting")
			if i==21:
				await tap("house26_b")
				check(t.house.ledger==0,"night window requires following")
				for j in 2:await tap("house26_a")
				check(t.house.lantern==2,"two watch points")
			if i<=22:await tap("house26_a")
			if i==23:
				g.gear.materials[1]=0
				if owner==3:
					await tap("house26_c")
					check(t.house.owner==0,"building material required")
					await tap("house26_boards")
					check(g.gear.stock(1)==3,"one order of boards")
				await tap(["house26_a","house26_b","house26_c"][owner-1])
			else:await tap("house26_a" if i>=24 and owner!=2 else "house26_b")
			check(t.choice(i)>=0 and g.page=="","reaction committed")
		check(t.house.owner==owner,"recorded household")
		check(t.house.lodging==(2 if owner==2 else 1),"rest policy")
		check(g.world26.rest_fee(city,4)==(2 if owner==2 else 0),"rest price")
		check(t.house.copy==(2 if owner==2 else 1),"copy")
		check(g.world26.compact_news(city).contains(t.house.occupant()),"settlement rumor")
		t.active=false
		var next:int=g.world26.NEXT_FOREST
		for area in [city,next]:
			g.locals.enter(area,"inn")
			check(g.locals.sites.has("house_visit26"),"person in tavern")
			var guest:Dictionary=g.locals.sites.house_visit26
			g.hero.position=g.floor_pos(guest.pos)
			g.locals.use("house_visit26")
			var story:Dictionary=g.life.pages.make(g.life)
			var expected:String=t.house.RITA if (owner!=2)==(area==city) else t.house.TIM
			check(story.heading==expected and not story.text.is_empty(),"resident and dialogue by address")
			if area==city and owner!=2:
				g.hp=g.max_hp*.5
				var silver:int=g.town.data.silver
				await tap("life_rest")
				check(g.hp==g.max_hp and g.town.data.silver==silver,"free bed through the resident")
			await tap("life_back")
		g.locals.enter(city,"castle")
		check(g.locals.sites.has("house_register26"),"register in the hall")
		g.hero.position=g.floor_pos(g.locals.sites.house_register26.pos)
		g.locals.use("house_register26")
		var register:Dictionary=g.life.pages.make(g.life)
		check(register.text.contains("Запись закрыта" if owner==2 else "открыта в палате"),"register access matches consent")
		await tap("life_back")
		g.locals.enter(city,"market")
		g.hero.position=g.floor_pos(g.locals.sites.market.pos)
		g.locals.use("market")
		g.town.data.silver=30
		g.gear.materials.fill(9)
		g.politics.damage[city]=40
		await tap("life_row7")
		await tap("life_guard26")
		check(g.life.message.contains("охраной"),"guard supply")
		await tap("life_guard26")
		check(g.life.message.contains("сегодня"),"once per day guard")
		await tap("life_repair26")
		check(g.life.message.contains("отремонтированы"),"repair")
		check(g.politics.damage[city]==15 and not g.world26.profile(city).route,"shorter way and repair")
		await tap("life_deliver26")
		check(g.life.message.contains("сдан"),"delivery")
		await tap("life_deliver26")
		check(g.life.message.contains("сегодня"),"bounded profit")
		await tap("life_back")
		g.save_game()
		var cfg:=ConfigFile.new()
		check(cfg.load(g.save_path)==OK,"saved")
		var transfer=g.profiles.transfer.decode(g.profiles.transfer.encode(cfg))
		check(transfer!=null,"exported hero")
		if transfer!=null:
			g.world26.read_save(transfer)
			check(g.world26.profile(city)==g.world26.profile(city).duplicate(),"stable day")
			check(g.world26.works.get(city)==1 and g.world26.deliveries.get(city)==g.watch.day(),"route saved")
	t.fresh()
	t.index=23
	t.step=t.steps23().find("meet")
	t.begin()
	g.hero.position=g.floor_pos(t.destination)
	t.tick(.05)
	g.command("trail_use")
	g.command("film23_skip")
	await tap("house26_records")
	await tap("house26_b")
	check(t.house.owner==2 and t.choice(23)==1,"a 0.25 checkpoint before the hearing can continue")
	g.queue_free()
	await process_frame
	print("WORLD26 ",checks," checks ",failures," failures")
	quit(int(failures>0))
