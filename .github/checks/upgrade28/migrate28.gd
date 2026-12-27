extends SceneTree
# run.sh creates real 0.27 profiles and transfer codes in disposable storage.
const OLD="user://names19.cfg"
const NEW="user://trail28.cfg"
var failures:=[]
var checks:=0
var g

func _initialize():
	OS.unset_environment("ECHO_QA")
	run.call_deferred()

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures.append(label)
		push_error(label)

func launch():
	g=load("res://world.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	await process_frame
	await process_frame
	check(g.save_path==NEW and g.profiles.selected==0,"current profile path")

func shutdown():
	# Playing a transferred profile restores unmuted output synchronously.
	# Let the audio thread retire pending streams before freeing the scene.
	g.sound.set_enabled(false)
	g.trail.speech.stop()
	await create_timer(.15,true,false,true).timeout
	g.queue_free()
	g=null
	await process_frame
	await process_frame

func previous_settings(guard:bool):
	check(g.quality==(3 if guard else 0) and g.display16.shadow_mode==int(guard) and g.shadows==guard,"display")
	check(g.zoom_mode==(3 if guard else 2) and g.display16.rate==(60 if guard else 30),"zoom and fps")
	check(g.display16.battery!=guard and g.display16.adaptive!=guard,"power and adaptive quality")
	var s=g.trail.speech
	check(g.muted!=guard and s.mode==(1 if guard else 2) and s.loudness==(1 if guard else 3),"sound and speech")
	check(s.speed==(0 if guard else 2) and s.accent==(2 if guard else 4),"speech speed and accent")
	var p=g.touchpad
	check(p.button_size==(2 if guard else 0) and p.reach==(0 if guard else 2),"touch size and reach")
	check(p.rise==(2 if guard else 0) and p.minimal==guard,"touch height and layout")

func changed_settings():
	check(g.quality==2 and g.display16.shadow_mode==2 and g.zoom_mode==1,"new display survives")
	check(g.touchpad.button_size==1 and g.trail.speech.mode==0,"new controls and voice survive")

func fresh_hero():
	var t=g.trail
	check(g.town.data.xp==0 and g.town.level()==1 and g.town.data.silver==g.town.DEFAULTS.silver,"fresh level and inventory")
	check(g.in_city and g.checkpoint==0 and not g.quest_taken and g.saved_gift==-1,"city and prologue")
	check(t.index==0 and t.overall()==0 and t.decisions.is_empty() and g.saga.answers.is_empty(),"campaign and saga")
	check(not t.name27.signed_name and t.name27.proof==0 and t.name27.charter==-1,"no charter")
	check(t.ford.guard==0 and t.house.owner==0,"no guard or family outcome")
	check(g.watch.elapsed<1. and g.watch.restored==0,"no inherited clock or repairs")
	check(g.wild.known=={0:true} and not g.wild.saved,"no visited regions")
	var road=g.wild.wander
	check(road.clues==0 and road.result==0 and road.last_meal==-1,"no old lamp")
	check(not road.grotto.opened and road.grotto.choice==0 and road.grotto.claimed<0,"new spring")
	check(not road.reunion.ready(road) and road.reunion.request==0 and not road.reunion.tied,"no old sign or visitors")
	check(not road.village.evidence and not road.village.ending and not road.village.paid and road.village.workday<0,"new cottage")
	check(not road.pier.work and not road.pier.repair and not road.pier.story and not road.pier.found and not road.pier.answer and not road.pier.paid,"new landing")
	check(road.survey.enabled and road.survey.tiles==0,"blank map")

func run():
	var folder:=OS.get_environment("DRUMIR_QA_27")
	# Never stage the fixtures over a player's real directory.
	if folder.is_empty() or not OS.get_user_data_dir().begins_with(folder+"/"):
		quit(2)
		return
	var scenario:=OS.get_environment("DRUMIR_QA_CASE")
	var guard:=scenario!="first"
	root.size=Vector2i(2400,1080) if guard else Vector2i(1280,720)
	var cfg:=ConfigFile.new()
	if cfg.load(folder.path_join("case0.cfg"))!=OK:quit(3);return
	check(not cfg.has_section_key("explore","light28"),"0.27 source")
	check(cfg.save(OLD)==OK and cfg.save("user://heirs.cfg")==OK,"previous and archive")
	var before:=[OLD,"user://heirs.cfg"]
	if guard:
		if cfg.load(folder.path_join("case1.cfg"))!=OK:quit(3);return
		if scenario=="preview":
			# Early 0.28 previews wrote their lamp state into the old roster.
			for key in ["ferry28","light28","light_day28","spring28","mist28","sign28","ink28_1"]:
				cfg.set_value("explore",key,0 if key=="mist28" else 1)
			cfg.set_value("explore","tied28",true)
			cfg.set_value("explore","sluice28",true)
		check(cfg.save(OLD+".hero2.cfg")==OK,"second old profile")
		var index:=ConfigFile.new()
		index.set_value("heroes","active",1)
		index.set_value("heroes","original",FileAccess.get_sha256(OLD))
		check(index.save(OLD+".profiles")==OK,"old active profile")
		before.append_array([OLD+".hero2.cfg",OLD+".profiles"])
	var hashes:={}
	for file in before:hashes[file]=FileAccess.get_sha256(file)
	var old_code:=FileAccess.get_file_as_string(folder.path_join("case%d.txt"%int(guard)))
	check(old_code.begins_with("DR09."),"real previous transfer code")
	await launch()
	check(g.page=="create" and not g.has_save and g.profiles.fresh_start,"new roster on update")
	check(g.hud.zones.has("open_heroes") and g.hud.zones.has("next"),"creation buttons available")
	previous_settings(guard)
	var prefs:=ConfigFile.new()
	check(prefs.load(NEW)==OK and prefs.get_sections().size()==2,"only preference sections")
	check(not prefs.has_section("hero") and not prefs.has_section("chronicle") and not prefs.has_section("explore"),"no old progress")
	for key in ["pin16","civil","rebuilt","veil","lit"]:check(not prefs.has_section_key("game",key),"skip "+key)
	g.hud.creator.press("open_heroes")
	await process_frame
	await process_frame
	check(g.page=="profiles" and g.profiles.cards.is_empty() and not g.hud.zones.has("heroes_archive"),"no old cards")
	check(not g.profiles.import_hero(old_code),"reject old code")
	check(not g.profiles.import_hero("DR28."+old_code.substr(5)),"renaming an old code cannot restore it")
	check(not g.has_save and g.profiles.cards.is_empty(),"rejected code leaves roster empty")
	g.command("new")
	check(g.page=="create","return to creation")
	g.quality=2
	g.display16.shadow_mode=2
	g.zoom_mode=1
	g.touchpad.button_size=1
	g.trail.speech.mode=0
	g.save_game()
	await shutdown()
	await launch()
	check(not g.has_save and g.page=="create" and not g.profiles.fresh_start,"no second migration after settings")
	changed_settings()
	g.draft.preset()
	g.draft.hero_name="Искра"
	g.command("enter")
	check(g.has_save and g.build.hero_name=="Искра" and g.save_path==NEW,"first new hero")
	fresh_hero()
	# A new-generation hero may have left both puzzles unfinished.
	g.wild.wander.village.stitches=2
	g.wild.wander.village.die=1
	g.wild.wander.pier.work=3
	g.wild.wander.pier.step=1
	g.wild.wander.pier.story=2
	g.town.data.silver=137
	g.command("world_open")
	check(g.wild.active,"travel")
	g.command("world_map")
	g.command("wander28_open")
	g.command("wander28_mist")
	check(not g.wild.wander.survey.enabled,"change survey in fresh profile")
	g.save_game()
	await shutdown()
	await launch()
	check(g.has_save and g.page=="title" and g.build.hero_name=="Искра","continue new hero")
	changed_settings()
	g.command("continue")
	check(g.wild.active and g.town.data.silver==137 and not g.wild.wander.survey.enabled,"world survives real restart")
	check(g.wild.wander.village.stitches==2 and g.wild.wander.village.die==1,"new workshop progress after restart")
	check(g.wild.wander.pier.work==3 and g.wild.wander.pier.step==1 and g.wild.wander.pier.story==2,"partial landing after restart")
	g.command("pause")
	g.command("title")
	g.command("profiles")
	check(g.profiles.cards.size()==1,"only the new hero")
	var code:String=g.profiles.export_hero(0)
	check(code.begins_with("DR28.") and g.profiles.import_hero(code),"0.28 transfer")
	check(g.profiles.cards.size()==2 and g.profiles.selected==0,"new transfer appends")
	g.command("hero_play1")
	check(g.build.hero_name=="Искра" and g.town.data.silver==137 and g.profiles.selected==1,"load transferred new hero")
	check(g.wild.wander.village.stitches==2 and g.wild.wander.village.die==1,"new workshop progress in DR28")
	check(g.wild.wander.pier.work==3 and g.wild.wander.pier.step==1 and g.wild.wander.pier.story==2,"partial landing in DR28")
	await shutdown()
	for file in before:check(FileAccess.get_sha256(file)==hashes[file],"untouched "+file)
	print("UPGRADE27_28 ",scenario," ",checks," checks, failures ",failures)
	quit(int(not failures.is_empty()))
