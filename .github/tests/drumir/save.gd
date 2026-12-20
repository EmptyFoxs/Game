extends SceneTree
var g
var failed=0
var checked=0
const PATH="user://drumir_migration.cfg"
func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("test")
func check(b:bool,label:String):
	checked+=1
	if not b:
		push_error(label)
		failed+=1
func open_game():
	g=load("res://world.tscn").instantiate()
	g.save_path=PATH
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	await process_frame
func test():
	var old:=ConfigFile.new()
	old.set_value("story","quest",true)
	old.set_value("story","stage",2)
	old.set_value("story","gift",1)
	old.set_value("hero","name","Старый герой")
	old.set_value("hero","race",0)
	old.set_value("hero","class",2)
	old.set_value("hero","dye",1)
	old.set_value("hero","stats",[7,1,10,2,5])
	old.set_value("game","muted",true)
	old.set_value("game","quality",0)
	old.set_value("game","shadow",false)
	old.save(PATH)
	await open_game()
	check(g.has_save and g.page=="title","legacy detected")
	g.command("continue")
	check(g.in_city and g.hero!=null and g.build.hero_name=="Старый герой","city after migration")
	check(g.build.job==2 and g.muted and not g.shadows and g.quality==0,"legacy stats")
	check(g.checkpoint==2 and g.gift==1 and g.quest_taken,"legacy story")
	g.command("pause")
	g.command("zoom")
	g.command("quality")
	g.command("resume")
	g.town.visit("gate")
	for step in 300:
		if g.page!="":break
		g.step(1./60.)
	check(g.page=="talk","gate")
	g.command("buy_leave")
	check(g.wild.active and g.checkpoint==2, "world preserves previous checkpoint")
	g.command("site:v0_4")
	for step in 300:
		if not g.wild.active:break
		g.step(1./60.)
	check(not g.in_city and g.alive_count()==4 and g.stage==2 and g.gift==1,"field with checkpoint")
	g.queue_free()
	await process_frame
	await open_game()
	g.command("continue")
	check(g.alive_count()==4 and g.stage==2 and g.gift==1,"persistent stage")
	check(g.zoom_mode==1 and g.quality==1,"persistent view")
	g.hp=0
	for step in 92:g.step(1./60)
	check(g.page=="dead","defeat")
	g.command("retry")
	check(g.alive_count()==4 and g.hp==g.max_hp and g.stage==2,"healthy retry")
	g.command("pause")
	g.command("home")
	g.command("pause")
	g.command("title")
	g.command("new")
	g.command("title")
	g.command("continue")
	check(g.in_city and g.build.hero_name=="Старый герой" and g.checkpoint==2,"cancel creation preserves save")
	g.command("pause")
	g.command("title")
	g.command("new")
	g.command("enter")
	check(g.in_city and g.town.data.wins==0 and g.checkpoint==0 and g.gift==-1 and not g.quest_taken and g.town.last_position==g.town.START,"new hero reset")
	g.queue_free()
	await process_frame
	print("SAVES ",checked," checks, ",failed," failed")
	quit(1 if failed>0 else 0)
