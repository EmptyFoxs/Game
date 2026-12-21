extends SceneTree

var g
var e
var failed:=0
var checks:=0
var capture:=OS.get_environment("CAPTURE")

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(value:bool,what:String):
	checks+=1
	if not value:
		failed+=1
		push_error(what)

func frames():
	await process_frame
	await process_frame

func snap(label:String):
	if capture.is_empty() or DisplayServer.get_name()=="headless":return
	if g.page=="":g.update_camera(1.)
	await frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(capture+"/estate_"+label+".png")

func press(key:String):
	g.command("estate17:"+key)

func tap(key:String):
	await frames()
	var h=g.hud
	var name_:String="estate17:"+key if not key.begins_with("#") else key.substr(1)
	check(h.zones.has(name_),"Missing "+name_+" on "+g.page)
	if not h.zones.has(name_):return
	var box:Rect2=h.zones[name_]
	for a in h.zones:
		check(Rect2(Vector2.ZERO,h.size).encloses(h.zones[a]),"Off screen "+a)
		for b in h.zones:
			if a!=b:check(not h.zones[a].intersects(h.zones[b]),a+" overlaps "+b)
	for down in [true,false]:
		var touch:=InputEventScreenTouch.new()
		touch.index=1
		touch.pressed=down
		touch.position=box.get_center()
		h._input(touch)
	await frames()

func establish():
	g.command("heirs")
	await tap("#estate17")
	check(g.page=="estate17" and e.here() and not e.objective().done,"New character can see deed at starting town")
	await tap("buy")
	check(g.life.home<0 and g.town.data.silver==12,"Insufficient resources")
	g.town.data.silver=800
	g.gear.materials=[400,400,80,80,80,80]
	g.gear.pearls=6
	await tap("buy")
	press("buy")
	check(g.life.home==0 and g.town.data.silver==765 and g.life.capacity()==30,"One deed")
	await tap("build")
	g.hp=19.
	g.mana=12.
	await tap("use")
	check(g.hp==g.max_hp and g.mana==g.max_mana,"Hearth")
	for i in [1,2]:
		press("item%d"%i)
		press("build")
	check(g.life.built==[1,1,1] and g.life.capacity()==120,"Legacy furnishings")
	await tap("use")
	check(g.page=="life" and g.life.page=="bed","Enter greenhouse")
	g.command("life_plant")
	g.command("life_back")
	check(g.life.crops[0]>0. and g.life.page=="house","Plant crop")
	await tap("#life_estate")
	check(g.page=="estate17","House to estate")
	await tap("enter")
	check(g.locals.active and g.locals.kind=="house" and g.page=="","Visit furnished house")
	check(g.locals.root.get_node("HouseStove").visible,"Visible stove")
	g.command("estate17")
	await snap("house")

func store():
	await tap("tab1")
	await tap("build")
	press("build")
	press("build")
	var old:int=g.town.data.silver
	press("build")
	check(g.town.data.silver==old and g.life.capacity()==300,"Capacity and cap")
	await tap("item6")
	await tap("batch")
	await tap("put")
	check(g.gear.pearls==1 and g.life.chest[6]==5,"Move 5 pearls")
	await tap("take")
	press("take")
	check(g.gear.pearls==6 and g.life.chest[6]==0,"No duplicate withdrawal")
	press("batch")
	press("item0")
	var ore:int=g.gear.stock(0)
	for n in 17:press("put")
	check(e.stored()==300 and g.gear.stock(0)==ore-300,"Enforce 300 total slots")
	for n in 6:press("take")
	press("item1")
	press("put")
	check(g.life.chest[0]==180 and g.life.chest[1]==20,"Batch stock")
	await snap("storage")

func workshops():
	await tap("tab2")
	await tap("build")
	press("build")
	press("build")
	await tap("source")
	await tap("batch")
	press("batch")
	await snap("workshop")
	var goods:int=g.life.goods[0]
	var have:int=g.gear.stock(0)
	var made:int=e.product()
	await tap("craft")
	check(g.life.chest[0]==170 and g.life.chest[1]==15 and have==g.gear.stock(0),"Pay only from selected stock")
	check(g.life.mastery[0]==5 and g.life.goods[0]==goods+made,"Count mastery and goods")
	press("craft")
	check(g.life.mastery[0]==10 and g.life.goods[0]==goods+11,"Double output at sixth")
	press("item1")
	press("craft")
	check(g.life.goods[1]==0,"Cannot silently use bag")
	press("source")
	press("craft")
	press("item2")
	press("craft")
	check(g.life.goods[1]==5 and g.life.goods[2]==5,"Canvas and runes")
	await tap("tab3")
	await tap("build")
	press("build")
	press("build")
	var before:int=g.town.data.silver
	await tap("ride")
	press("ride")
	check(g.stable.saddle==1 and g.stable.levels[1]==0 and g.town.data.silver==before-g.stable.COST[1],"Uses transport ownership")
	press("train")
	check(e.lessons[1]==0,"No training before riding")
	g.wild.enter(g.wild.START)
	g.state="run"
	g.stable.tick(0.)
	g.hero.position.x+=.08
	g.stable.tick(1./60.)
	check(e.ridden[1]>0. and e.ridden[1]<1.,"Actual ride")
	var dist:float=e.ridden[1]
	g.hero.position.x+=6.
	g.stable.tick(1./60.)
	check(e.ridden[1]==dist,"No teleport credit")
	g.locals.enter(0,"city")
	g.command("estate17")
	press("tab3")
	var skins:int=g.gear.stock(2)
	for i in 3:
		e.ride(1,e.RIDES[i]-e.ridden[1])
		await tap("train")
		check(e.lessons[1]==i+1 and e.lessons[2]==0,"Separate training")
	press("train")
	check(g.gear.stock(2)==skins-6,"No overtraining")
	await snap("stable")
	await tap("tab0")
	var pearls:int=g.gear.pearls
	await tap("claim")
	press("claim")
	press("claim")
	press("claim")
	check(g.gear.pearls==pearls+6 and e.awarded==3 and e.objective().done,"One reward per milestone")

func migration():
	g.save_game()
	var cfg:=ConfigFile.new()
	check(cfg.load(g.save_path)==OK,"Disk save")
	var bridge=preload("res://profiles/transfer.gd").new()
	var data=bridge.decode(bridge.encode(cfg))
	check(data!=null and data.has_section("estate17"),"Profile transport")
	if data==null:return
	e.fresh()
	g.life.fresh()
	g.stable.fresh()
	g.life.read_save(data)
	g.stable.read_save(data)
	e.read_save(data)
	check(e.total()==12 and e.awarded==3 and e.lessons[1]==3 and e.ridden[1]==900.,"Progress retained")
	check(g.life.chest[0]==160 and g.life.goods[0]==11 and g.life.crops[0]>0.,"Stock and greenhouse retained")
	var pearls:int=g.gear.pearls
	press("claim")
	check(g.gear.pearls==pearls,"No reward after reload")
	var older:=ConfigFile.new()
	older.set_value("life","home",2)
	older.set_value("life","built",[1,1,0])
	older.set_value("life","chest",[1,0,0,1,0,0,9])
	g.life.read_save(older)
	e.read_save(older)
	check(e.total()==2 and g.life.chest[6]==9 and g.life.capacity()==120 and not e.here(),"0.16 chest and furnishings")
	press("tab1")
	press("take")
	check(g.life.chest[0]==1,"No remote withdrawal")
	older.set_value("estate17","ranks",[999,"x",3])
	older.set_value("estate17","ridden",[0.,NAN,INF])
	older.set_value("estate17","lessons",[3,3,3])
	e.read_save(older)
	check(e.ranks==[3,0,3] and e.lessons==[0,0,0] and e.ridden[1]==0.,"Validate profile")
	g.life.read_save(data)
	g.stable.read_save(data)
	e.read_save(data)

func courtyard():
	var l=g.locals
	for area in 6:
		g.domain.home=area
		g.life.home=area
		l.enter(area,"estate")
		check(l.streets.yard_mount!=null,"Visible named mount")
		for i in 4:
			var key:="house17_%d"%i
			check(l.sites.has(key),"Missing building %s in %d"%[key,area])
			if not l.sites.has(key):continue
			var p:Vector2=l.sites[key].pos
			var path:PackedVector2Array=l.nav.plan(l.data.start,p)
			check(not path.is_empty() and path[-1].distance_to(p)<.01 and l.valid(p,.345),"Route to "+key)
			g.hero.position=g.floor_pos(p)
			l.use(key)
			check(g.page=="estate17" and e.tab==i,"Use "+key)
			g.panel("")
		if area==0:await snap("yard")
		await process_frame
	g.life.home=1
	l.enter(5,"estate")
	check(not l.sites.has("house17_0"),"Distinct town and castle retained")
	g.life.open("house",5)
	g.command("life_move")
	check(g.life.home==5 and g.life.chest[0]==160 and e.total()==12 and e.awarded==3,"Relocating keeps stock and rewards")
	g.life.fresh()
	e.fresh()
	l.enter(5,"estate")
	g.command("estate17")
	press("buy")
	check(g.life.home==5 and l.sites.has("house17_3") and l.valid(l._pos(),.345),"Buying from own castle adds new sites without trapping the hero")

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://estate_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	e=g.estate17
	await establish()
	await store()
	await workshops()
	migration()
	await courtyard()
	g.queue_free()
	await frames()
	print("Estate 0.17 · ",checks," checks · ",failed," failures")
	quit(0 if failed==0 else 1)
