extends SceneTree

var profile:="user://drumir_council_%d.cfg"%Time.get_ticks_usec()
var capture:=OS.get_environment("CAPTURE")
var checks:=0
var failed:=0
var g
var c

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failed+=1
		push_error("%s   [%s / %d]"%[what,g.page,c.tab])

func frames():
	await process_frame
	await process_frame

func snap(name:String):
	if capture.is_empty() or DisplayServer.get_name()=="headless":return
	await frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(capture+"/politics_"+name+".png")

func cmd(action:String):
	g.command("pol_"+action)

func tap(key:String):
	await frames()
	var zones:Dictionary=g.hud.zones
	check(zones.has(key),"Touch zone "+key)
	if not zones.has(key):return
	var box:Rect2=zones[key]
	check(Rect2(Vector2.ZERO,g.hud.size).encloses(box),"Button fits "+key)
	for down in [true,false]:
		var event:=InputEventScreenTouch.new()
		event.index=1
		event.position=box.get_center()
		event.pressed=down
		g.hud._input(event)

func spawn():
	g=load("res://world.tscn").instantiate()
	g.save_path=profile
	g.muted=true
	root.add_child(g)
	g.sound.set_enabled(false)
	g.set_process(false)
	g.set_physics_process(false)
	c=g.politics
	await frames()

func run():
	await spawn()
	c.open()
	check(g.page=="create","No council without hero")
	g.command("enter")
	var cfg:=ConfigFile.new()
	cfg.set_value("council","member",8)
	cfg.set_value("council","owners",[101,"bad"])
	cfg.set_value("council","task",{"kind":6})
	c.read_save(cfg)
	check(c.member==-1 and c.owner(0)==5 and c.task.is_empty(),"Bad data ignored")
	c.read_save(ConfigFile.new())
	check(c.count()==8 and c.owner(18)==0 and c.owner(28)==2,"Book seats")
	for i in g.wild.count():
		check(c.power(i)>=1 and c.power(i)<=5,"Garrison")
		check(c.attacker(i)!=c.owner(i),"Rival distinct")
		var p:Dictionary=c.presentation(i)
		check(p.clan!="" and p.color is Color and p.emblem>=0 and p.emblem<8,"Heraldry")
	g.locals.enter(0,"castle")
	g.life.open("castle",0)
	g.command("life_row3")
	g.command("life_council")
	check(g.page=="politics","Council from castle")
	await snap("map")
	await tap("pol_loc_28")
	check(c.area==28,"Map selection")
	cmd("zoom")
	await snap("zoom")
	cmd("pin")
	check(g.wild.waypoint==g.wild.center(28),"Pin selected land")
	await tap("pol_tab_1")
	await tap("pol_envoy_0")
	await snap("clans")
	await tap("pol_join")
	check(c.member==0 and c.allied(18) and c.tab==2,"Join without affecting guild")
	cmd("found")
	cmd("create")
	cmd("create")
	check(c.member==0 and c.house.is_empty(),"Founding requires silver")
	g.town.data.silver=180
	await tap("pol_seal_5")
	await tap("pol_color_6")
	await tap("pol_name")
	await tap("nk:clear")
	for ch in ["Т","И","Г","Р"]:g.command("nk:letter:"+ch)
	await tap("nk:ok")
	check(c.draft=="Тигр","Name from touch keyboard")
	await snap("found")
	cmd("create")
	check(c.member==0,"Confirm change")
	cmd("create")
	check(c.member==8 and c.count()==9 and c.clan(8)=="Тигр" and c.sigil==5 and c.dye==6 and g.town.data.silver==160,"Create custom clan")
	await snap("mine")
	cmd("tab_0")
	cmd("loc_0")
	cmd("tab_3")
	cmd("job_0")
	cmd("take")
	g.emit_event("kill",1,"worker")
	check(c.task.done==0,"Wrong region")
	for i in 3:g.emit_event("kill",0,"worker")
	check(c.ready(),"Complete order")
	await snap("orders")
	cmd("collect")
	cmd("collect")
	check(c.influence[8]==3 and c.task.is_empty() and g.town.data.silver==172,"No repeat payout")
	cmd("tab_2")
	cmd("upgrade")
	check(c.rank(8,0)==1 and c.influence[8]==0,"Invest influence")
	c.siege_result(0,true,false)
	check(g.locals.root.get_node("ClanStandard").get_meta("owner")==8,"Castle flag follows occupation")
	check(c.owner(0)==8 and c.allied(0) and c.power(0)==2 and c.damage[0]==20,"Conquest and garrison project")
	check(g.life.price(0)>g.life.Lore.PRICES[0],"Own land supports local sellers")
	cmd("tab_0")
	cmd("reinforce")
	cmd("repair")
	check(c.power(0)==3 and c.damage[0]==0,"Fortify and restore")
	c.siege_result(0,true,true)
	check(c.owner(0)==8 and c.influence[8]==8,"Defend")
	cmd("tab_1")
	cmd("envoy_1")
	cmd("ally")
	check(c.treaties[1]==0,"Insufficient favor")
	cmd("gift")
	cmd("gift")
	cmd("ally")
	check(c.allied(1) and c.treaties[1]==1,"Treaty")
	cmd("tab_0")
	cmd("loc_1")
	cmd("claim")
	cmd("claim")
	check(c.owner(1)==8 and c.influence[8]==0,"Peaceful transfer")
	var rival:int=c.attacker(1)
	c.siege_result(1,false,true)
	check(c.owner(1)==rival and not c.allied(1) and c.damage[1]>0,"Lost defense changes ownership")
	cmd("tab_1")
	cmd("envoy_3")
	cmd("war")
	cmd("war")
	check(c.treaties[3]==-1 and c.tariff(9)>0,"War changes prices")
	cmd("truce")
	check(c.treaties[3]==0,"Truce")
	var old:int=c.guard[10]
	c.change(10,true,"Тихая долина")
	check(c.guard[10]>old,"Chapter choice strengthens defenses")
	c.change(10,false,"Сторона соперников")
	check(c.guard[10]==old and c.danger[10]>0,"Opposite choice")
	cmd("tab_4")
	await snap("dispatches")
	cmd("back")
	check(g.page=="life","Return to castle")
	g.life.back()
	c.open()
	cmd("loc_5")
	var original:int=c.owner(5)
	cmd("battle")
	check(not g.siege.active and g.page=="politics","Confirmation protects against a stray touch")
	cmd("battle")
	check(g.siege.active and g.locals.kind=="siege" and not g.siege.defending,"Attack from council")
	g.finish_siege(true)
	await frames()
	check(g.locals.kind=="city" and c.owner(5)==8 and original!=8,"Siege winner takes castle")
	c.open()
	cmd("battle")
	cmd("battle")
	check(g.siege.active and g.siege.defending,"Owned castle triggers defense")
	g.finish_siege(false)
	await frames()
	check(g.locals.kind=="city" and c.owner(5)!=8,"Loss changes hands")
	g.wild.enter(g.wild.center(0)+g.locals.DOOR)
	g.panel("")
	c.tick(.1)
	check(c.flag.attached(g.wild.root),"Visible world flag")
	check(g.xz(c.flag.node.position).distance_to(g.wild.center(0)+g.locals.DOOR)<2.,"Flag beside city entrance")
	var round_number:int=c.turn
	c.tick(c.PERIOD)
	check(c.turn==round_number+1 and not c.news.is_empty(),"Evolving front")
	g.update_camera(1.)
	await snap("world")
	c.open()
	cmd("tab_3")
	cmd("job_3")
	cmd("take")
	g.emit_event("craft",0,"rune")
	g.save_game()
	g.queue_free()
	await frames()
	await spawn()
	check(c.member==8 and c.clan(8)=="Тигр" and c.owner(0)==8 and c.rank(8,0)==1 and c.sigil==5,"Profile restoration")
	check(not c.task.is_empty() and c.task.done==1 and not c.news.is_empty(),"Order and reports saved")
	c.fresh()
	check(c.member==-1 and c.count()==8 and c.owner(0)==5 and c.news.is_empty(),"No data leaks between heroes")
	g.queue_free()
	await frames()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("POLITICS   %d checks   %d failures"%[checks,failed])
	quit(1 if failed>0 else 0)

