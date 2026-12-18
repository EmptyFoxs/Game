extends SceneTree

var game
var failed := false

func _initialize():
	OS.set_environment("ECHO_QA","1")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://smoke.cfg"))
	call_deferred("test")

func touch(id:int,where:Vector2,down:bool):
	var event=InputEventScreenTouch.new()
	event.index=id
	event.position=where
	event.pressed=down
	game.hud._input(event)

func check(value:bool,label:String):
	if not value:
		failed=true
		push_error(label)

func frames():
	for _i in 3:await process_frame

func press_button(cmd:String):
	var h=game.hud
	check(h.zones.has(cmd),"%s missing on %s at %s" % [cmd,game.page,root.size])
	if h.zones.has(cmd):
		var area:Rect2=h.zones[cmd]
		check(Rect2(Vector2.ZERO,h.size).encloses(area),cmd+" inside viewport")
		var center:=area.get_center()
		touch(0,center,true)
		touch(0,center,false)
	await frames()

func create_by_touch():
	var h=game.hud
	check(game.page=="create" and h.creator.step==0,"Open creator")
	var edge:float=h.creator.center.x-h.creator.width*.5-38.
	check(h.zones["spin_right"].end.x<edge,"Portrait controls clear of card frame")
	game.update_portrait()
	var projected:Vector2=game.camera.unproject_position(game.hero.position+Vector3.UP*1.04)
	print("Portrait x ",projected.x," expected ",h.creator.portrait_axis(h.size.x))
	check(absf(projected.x-h.creator.portrait_axis(h.size.x))<2,"Portrait camera and controls aligned")
	var angle:float=game.preview_yaw
	await press_button("spin_right")
	check(not is_equal_approx(angle,game.preview_yaw),"Rotate preview")
	await press_button("origin2")
	await press_button("class0")
	check(game.draft.race==2 and game.draft.job==0,"Race and class selection")
	await press_button("origin1")
	await press_button("class1")
	await press_button("next")
	check(h.creator.step==1 and not h.zones.has("next"),"Block unspent points")
	await press_button("minus0")
	check(game.draft.left()==25,"No negative stats")
	await press_button("plus0")
	check(game.draft.left()==24 and game.draft.stats[0]==1,"Spend a point")
	await press_button("minus0")
	check(game.draft.left()==25 and game.draft.stats[0]==0,"Refund a point")
	await press_button("preset")
	await press_button("plus0")
	check(game.draft.stats==[3,11,0,6,5],"Mage preset, no overspending")
	await press_button("reset")
	check(game.draft.left()==25 and not h.zones.has("next"),"Reset points")
	await press_button("preset")
	await press_button("next")
	check(h.creator.step==2,"Appearance and name")
	await press_button("dye2")
	var old_name:String=game.draft.hero_name
	await press_button("rollname")
	check(game.draft.hero_name!=old_name,"Generate new name")
	await press_button("name_input")
	var field:LineEdit=h.creator.name_field
	check(field.has_focus() and field.is_visible_in_tree(),"Name field focused")
	field.text="   "
	field.text_changed.emit(field.text)
	await frames()
	check(not h.zones.has("enter"),"Reject blank name")
	field.text="Север"
	field.text_changed.emit(field.text)
	field.text_submitted.emit(field.text)
	await frames()
	await press_button("enter")
	check(not field.visible and game.page=="" and game.has_save,"Enter from creator")
	check(game.build.hero_name=="Север" and game.build.dye==2 and game.build.job==1 and game.build.race==1,"Persist character choices")

func play_by_touch():
	var h=game.hud
	await press_button("meet")
	for _i in 75:
		if game.page!="":break
		game.step(1.0/60.0)
	await frames()
	check(game.page=="oath" and paused,"Reach the keeper")
	await press_button("lore")
	await press_button("oath")
	await press_button("accept")
	check(game.page=="" and not paused and game.quest_taken,"Quest accepted")
	var stick=Vector2(220,h.size.y-157)
	var attack=h.size-h.OFFSETS[0]
	touch(0,stick,true)
	touch(1,attack,true)
	await frames()
	check(game.move_dir.length()>.3 and game.attack_held,"Two finger move and attack")
	touch(1,attack,false)
	check(game.move_dir.length()>.3 and not game.attack_held,"Release one finger")
	touch(0,stick,false)
	await press_button("pause")
	check(paused,"Pause")
	var quality:int=game.quality
	for n in 3:
		await press_button("quality")
		check(game.quality==(quality+n+1)%3 and paused,"Cycle graphics without resuming")
	await press_button("sheet")
	check(game.page=="sheet" and paused,"Character and quest page")
	await press_button("pause")
	await press_button("help")
	check(game.page=="help","Help")
	await press_button("pause")
	await press_button("resume")
	check(not paused and game.page=="","Resume")

func test():
	game=load("res://world.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	for dims in [Vector2i(3120,1440),Vector2i(2400,1080),Vector2i(1280,720),Vector2i(1024,768)]:
		root.size=dims
		await frames()
		print("Viewport ",dims," logical HUD ",game.hud.size)
		if game.has_save:
			await press_button("title")
			await press_button("confirm")
			await press_button("new")
		await create_by_touch()
		await play_by_touch()
		root.size=Vector2i(dims.y,dims.x)
		await frames()
		check(paused,"Portrait pause")
		if failed:break
	paused=false
	game.sound.set_enabled(false)
	game.queue_free()
	await create_timer(.3).timeout
	quit(1 if failed else 0)
