extends SceneTree

var g
var failures:=0
var checks:=0
var capture:=OS.get_environment("CAPTURE")
var path:="user://profiles_"+str(Time.get_ticks_usec())+".cfg"

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("test")

func check(success:bool,label:String):
	checks+=1
	if not success:
		push_error("%s, page=%s"%[label,g.page])
		failures+=1

func frames():
	await process_frame
	await process_frame

func snap(label:String):
	if capture=="":return
	if g.page=="create":g.update_portrait()
	await frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(capture+"/profiles_"+label+".png")

func tap(cmd:String):
	await frames()
	var hud=g.hud
	check(hud.zones.has(cmd),"button "+cmd)
	if not hud.zones.has(cmd):return
	var at:Vector2=hud.zones[cmd].get_center()
	check(Rect2(Vector2.ZERO,hud.size).has_point(at),"visible "+cmd)
	for down in [true,false]:
		var event:=InputEventScreenTouch.new()
		event.index=1
		event.position=at
		event.pressed=down
		hud._input(event)
	await frames()

func spawn():
	g=load("res://world.tscn").instantiate()
	g.save_path=path
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	await frames()

func restart():
	g.queue_free()
	await frames()
	await spawn()

func test():
	var wh:=OS.get_environment("SIZE").split("x")
	if wh.size()==2:root.size=Vector2i(int(wh[0]),int(wh[1]))
	await spawn()
	check(g.page=="create","first launch")
	await snap("create")
	await tap("class0")
	await tap("next")
	await tap("next")
	await snap("identity")
	var initial:String=g.draft.hero_name
	var field:LineEdit=g.hud.creator.name_field
	await tap("name_input")
	check(field.visible and field.has_focus() and field.has_selection(),"name selected")
	await snap("keyboard")
	await tap("nk:clear")
	check(not g.hud.zones.has("nk:ok"),"empty name disabled")
	field.text_submitted.emit("")
	check(g.hud.creator.editing() and g.draft.hero_name==initial,"reject empty")
	for down in [true,false]:
		var event:=InputEventKey.new()
		event.pressed=down
		event.keycode=KEY_R
		event.unicode="Р".unicode_at(0)
		root.push_input(event,true)
	await frames()
	check(field.text=="Р","physical keyboard")
	await tap("nk:cancel")
	check(g.draft.hero_name==initial and not field.visible,"cancel name edit")
	await tap("name_input")
	for c in ["Ё","Ж","-","7","2"]:
		await tap("nk:letter:"+c)
	await tap("nk:back")
	await tap("nk:space")
	await tap("nk:language")
	await tap("nk:letter:A")
	await tap("nk:letter:B")
	await tap("nk:upper")
	await tap("nk:letter:C")
	await snap("english")
	await tap("nk:ok")
	check(g.draft.hero_name=="Ёж-7 AbC","Cyrillic, digits, Latin and case: "+g.draft.hero_name)
	await tap("enter")
	check(g.in_city and g.save_path==path and g.build.hero_name=="Ёж-7 AbC","original save")
	g.town.data.silver=121
	g.wild.known[1]=true
	g.wild.depleted["herbs"]=4242.
	g.hunts14.trophies=5
	g.save_game()
	g.command("pause")
	g.command("title")
	await snap("title")
	await tap("confirm")
	check(g.page=="profiles" and g.profiles.cards.size()==1,"roster")
	await tap("hero_rename0")
	field.text="С отменой"
	g.profiles.back()
	check(g.build.hero_name=="Ёж-7 AbC" and not field.visible,"back cancels rename")
	await tap("hero_rename0")
	field.text="   Норд   "
	await tap("nk:ok")
	check(g.build.hero_name=="Норд","rename")
	var original:String=FileAccess.get_file_as_string(path)
	var code:String=g.profiles.export_hero(0)
	check(code.begins_with("DR34."),"code format")
	var cfg=g.profiles.transfer.decode(code)
	check(cfg!=null and cfg.get_value("hero","name")=="Норд","code round trip")
	if cfg!=null:
		var escort=preload("res://saga/ribbon34.gd").new()
		var transfer=g.profiles.transfer
		for item in [[0,0,null],[1,0,null],[1,0,Vector2(-2.5,3.25)],[2,5,null],[3,7,null],[4,7,null]]:
			escort.reset()
			escort.phase=item[0]
			escort.rub=item[1]
			if item[2]!=null:escort.bearer=item[2]
			escort.write(cfg)
			var bounced=transfer.decode(transfer.encode(cfg))
			check(bounced!=null and bounced.get_value("saga","ribbon34")==item,"DR34 retains parade state "+str(item[0]))
		cfg.set_value("saga","ribbon34",[2,5,Vector2.INF])
		var fixed=transfer.decode(transfer.encode(cfg))
		check(fixed!=null and fixed.get_value("saga","ribbon34")==[2,5,null],"repair old local placeholder")
		check(cfg.get_value("saga","ribbon34")[2]==Vector2.INF,"export leaves local profile intact")
		cfg.set_value("saga","ribbon34",[0,0,null])
		check(cfg.get_value("explore","known").has(1),"int map keys")
		check(cfg.get_value("explore","empty").get("herbs")==4242.,"float")
		check(cfg.get_value("city","position") is Vector2,"vector")
		check(cfg.get_value("beacons","voyage").wheels is Vector2i,"beacon puzzle")
		check(cfg.get_value("hunts14","trophies",0)==5,"hunt trophies survive transfer")
		for value in [-1,8,"5"]:
			cfg.set_value("hunts14","trophies",value)
			check(g.profiles.transfer.decode(g.profiles.transfer.encode(cfg))==null,"reject invalid trophy set")
		cfg.set_value("hunts14","trophies",5)
		cfg.set_value("district","at","invalid")
		check(not g.profiles.import_hero(g.profiles.transfer.encode(cfg)),"reject invalid position")
		cfg.set_value("district","at",Vector2.ZERO)
		cfg.set_value("hero","stats",[42])
		check(not g.profiles.import_hero(g.profiles.transfer.encode(cfg)),"reject invalid stats")
	check(not g.profiles.import_hero(code+"X"),"reject damaged")
	check(not g.profiles.import_hero("DR09."+code.substr(5)),"reject other version")
	check(not g.profiles.import_hero("DR28."+code.substr(5)),"reject legacy roster")
	check(not g.profiles.import_hero("X".repeat(360001)),"reject oversized")
	check(g.profiles.cards.size()==1,"no incomplete save")
	await tap("new")
	await tap("next")
	await tap("next")
	await tap("name_input")
	field.text="1234567890123456789"
	check(field.text.length()==14,"length limit")
	field.text="Другой"
	field.text_submitted.emit(field.text)
	await tap("enter")
	check(g.save_path!=path and g.build.hero_name=="Другой" and g.town.data.silver!=121,"independent second slot")
	check(FileAccess.get_file_as_string(path)==original,"first save unchanged")
	await restart()
	check(g.has_save and g.build.hero_name=="Другой" and g.page=="title","resume latest")
	await tap("confirm")
	await tap("hero_play0")
	check(g.in_city and g.build.hero_name=="Норд" and g.town.data.silver==121 and g.wild.known.has(1),"switch back")
	g.command("pause")
	g.command("title")
	await tap("confirm")
	await tap("hero_copy0")
	await snap("export")
	check(g.profiles.transfer.input.text.begins_with("DR34."),"export dialog")
	await tap("heroes_back")
	await tap("heroes_import")
	g.profiles.transfer.input.text=code
	await snap("import")
	await tap("transfer_confirm")
	check(g.profiles.cards.size()==3 and g.profiles.selected==0,"append copy")
	await snap("roster")
	check(g.profiles.import_hero(code) and g.profiles.cards.size()==4 and g.profiles.page==1,"second page")
	await tap("heroes_prev")
	await tap("heroes_next")
	await tap("hero_play3")
	check(g.in_city and g.town.data.silver==121 and g.save_path!=path,"restored third copy")
	g.command("pause")
	g.command("title")
	await tap("confirm")
	g.profiles.rename("Заря",0)
	await restart()
	check(g.profiles.selected==3 and g.build.hero_name=="Норд","renaming another slot keeps the active one")
	var backup:=ConfigFile.new()
	backup.load(path)
	backup.set_value("hero","name","Из архива")
	backup.save(path)
	await restart()
	check(g.profiles.selected==0 and g.build.hero_name=="Из архива","externally restored save takes priority")
	await tap("confirm")
	check(g.profiles.cards.size()==4,"external restore keeps other saves")
	path+=".clean"
	await restart()
	await tap("open_heroes")
	await tap("heroes_import")
	g.profiles.transfer.input.text=code
	await tap("transfer_confirm")
	await tap("heroes_back")
	check(g.has_save and g.build.hero_name=="Норд" and g.save_path==path,"import on new installation")
	g.command("sound")
	await restart()
	check(g.has_save and g.build.hero_name=="Норд" and g.town.data.silver==121,"settings preserve import")
	g.queue_free()
	await frames()
	print("PROFILES ",checks," checks, ",failures," failures")
	quit(1 if failures>0 else 0)
