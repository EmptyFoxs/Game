extends SceneTree
var game
var fails:=0
var checks:=0
var dump:=OS.get_environment("CAPTURE")
var hz:=1./60.
func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("start")
func check(b:bool,msg:String):
	checks+=1
	if not b:
		fails+=1
		push_error("%s  page=%s  pos=%s"%[msg,game.page,game.hero.position])
func frames(n:=2):
	for i in n:await process_frame
func snap(name:String):
	if dump.is_empty():return
	game.update_camera(1.) if game.page=="" else game.update_portrait() if game.page=="create" else null
	await frames(2)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(dump+"/"+name+".png")
func touch(id:int,at:Vector2,down:bool):
	var e=InputEventScreenTouch.new()
	e.position=at
	e.index=id
	e.pressed=down
	game.hud._input(e)
func press(key:String):
	var h=game.hud
	await frames()
	check(h.zones.has(key),"button "+key+" zones "+str(h.zones.keys()))
	if h.zones.has(key):
		var area:Rect2=h.zones[key]
		var at:=area.get_center()
		check(Rect2(Vector2.ZERO,h.size).has_point(at),"within "+key)
		if dump!="":print("press ",key," ",at)
		touch(1,at,true)
		touch(1,at,false)
	await frames()
func advance(n:int):
	for i in n:
		if game.page!="":break
		game.step(hz)
	if game.page!="create":game.update_camera(1.)
func visit(key:String):
	if game.page=="talk":await press("resume")
	await press("journal")
	await press("go_"+key)
	advance(950)
	check(game.page=="talk" and game.town.speaker==key,"meet "+key)
func spawn():
	game=load("res://world.tscn").instantiate()
	game.save_path="user://drumir_qa.cfg"
	root.add_child(game)
	game.sound.set_enabled(false)
	game.set_process(false)
	game.set_physics_process(false)
	await frames()
func start():
	var wh:=OS.get_environment("SIZE").split("x")
	if wh.size()==2:root.size=Vector2i(int(wh[0]),int(wh[1]))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://drumir_qa.cfg"))
	await spawn()
	print("play viewport ",root.size," logical ",game.hud.size)
	check(game.page=="create","creator")
	await snap("create")
	await press("class0")
	await snap("guard")
	await press("next")
	await press("next")
	await press("dye1")
	await press("enter")
	check(game.in_city,"entered city")
	await snap("street")
	await press("journal")
	await snap("journal")
	await press("atlas")
	await snap("atlas")
	await press("journal")
	await press("guide")
	advance(400)
	check(game.town.speaker=="guard","guard")
	await snap("conversation")
	await press("buy_accept")
	check(game.town.data.patrol==1,"quest")
	await visit("merchant")
	await snap("market")
	await press("buy_seal")
	await visit("smith")
	await press("buy_mend")
	await press("buy_press%d"%(game.town.data.die34-1))
	await press("buy_weapon")
	await press("buy_armor")
	check(game.town.data.weapon==1 and game.town.data.armor==0 and game.town.data.silver==2,"no overdraft")
	await visit("priest")
	await press("buy_bless")
	await press("buy_knot")
	await press("buy_prayer")
	await visit("merchant")
	await press("buy_deliver")
	await press("buy_hyssop")
	await press("buy_bag")
	check(game.town.data.silver==12 and game.town.data.courier==4 and game.town.data.bag==1,"delivery")
	await press("resume")
	game.town.visit("",Vector2(4,4))
	advance(220)
	await snap("square")
	await press("pause")
	await press("sound")
	await press("settings16")
	await press("quality")
	await press("settings16_back")
	await press("sheet")
	await snap("sheet")
	await press("pause")
	await press("title")
	await snap("title")
	game.queue_free()
	await frames()
	await spawn()
	check(game.page=="title","load saved")
	await press("continue")
	check(game.town.data.weapon==1 and game.town.data.courier==4 and game.in_city and game.build.job==0,"persist gear")
	await visit("gravekeeper")
	await snap("north")
	await visit("herald")
	await visit("gate")
	await press("buy_leave")
	check(game.wild.active,"gate leads to open world")
	game.command("site:v0_4")
	advance(270)
	check(not game.in_city and game.keeper!=null and game.potions==4,"field entry")
	await snap("forest")
	await press("meet")
	advance(360)
	await press("accept")
	check(game.alive_count()==3 and game.keeper==null,"3 enemies")
	advance(17)
	await snap("field")
	var pos:Vector2=game.hud.size-game.hud.OFFSETS[5]
	touch(3,pos,true)
	var drag:=InputEventScreenDrag.new()
	drag.index=3
	drag.position=pos+Vector2(75,-28)
	game.hud._input(drag)
	await snap("aim")
	touch(3,drag.position,false)
	check(game.powder_cd>6 and not game.powder_mark.is_empty(),"powder touch")
	advance(22)
	await snap("powder")
	game.action(0,Vector2(.94,-.35))
	advance(18)
	await snap("fight")
	await press("pause")
	await press("home")
	check(game.in_city and game.foes.is_empty(),"retreat")
	await visit("gate")
	await press("buy_leave")
	check(game.wild.active,"gate leads to open world")
	game.command("site:v0_4")
	advance(270)
	check(game.alive_count()==3 and game.keeper==null and not game.in_city,"resume field")
	game.queue_free()
	await frames()
	print("TOUCH ",checks," checks, ",fails," failures")
	quit(1 if fails else 0)
