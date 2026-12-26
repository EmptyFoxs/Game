extends SceneTree

var game
var failures:=0
var checks:=0

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(label)

func _initialize():
	OS.set_environment("ECHO_QA","1")
	run.call_deferred()

func tap(cmd:String):
	await process_frame
	await process_frame
	var hud=game.hud
	check(hud.zones.has(cmd),"touch target "+cmd)
	if not hud.zones.has(cmd):return
	var position:Vector2=hud.zones[cmd].get_center()
	for pressed in [true,false]:
		var event:=InputEventScreenTouch.new()
		event.position=position
		event.index=1
		event.pressed=pressed
		hud._input(event)

func run():
	game=load("res://world.tscn").instantiate()
	game.save_path="user://light-save22-%d.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.sound.set_enabled(false)
	game.draft.hero_name="Торен"
	game.command("enter")
	game.town.data.xp=game.town.Growth.threshold(23)+12
	game.save_game()
	var cfg:=ConfigFile.new()
	check(cfg.load(game.save_path)==OK,"initial save")
	# Legacy profiles only carry the boolean. Exercise both choices.
	cfg.erase_section_key("game","shadow_mode22")
	var settings=game.display16
	for enabled in [false,true]:
		cfg.set_value("game","shadow",enabled)
		check(cfg.save(game.save_path)==OK,"legacy save")
		game.load_profile()
		game.tune_rendering()
		check(game.has_save and game.build.hero_name=="Торен","legacy hero")
		check(game.town.level()==23 and game.town.progress()==12,"legacy XP")
		check(settings.shadow_mode==(2 if enabled else 0),"legacy shadow setting")
		check(game.sun.shadow_enabled==enabled,"legacy sun")
	await tap("pause")
	await tap("settings16")
	check(game.page=="settings16","display settings")
	var transfer=preload("res://profiles/transfer.gd").new()
	for mode in [0,1,2]:
		await tap("shadows")
		check(settings.shadow_mode==mode and game.quality==1,"shadow cycle")
		for preset in [2,3,0,1]:
			await tap("quality")
			check(game.quality==preset and settings.shadow_mode==mode,"independent preset")
			check(game.sun.shadow_enabled==(mode!=0),"dynamic light")
			check(settings.lighting.post.visible==(preset>0),"post-processing")
			check(game.hero._parts[0].has_meta("court_original")==(preset>0),"hero detail")
			check(cfg.load(game.save_path)==OK,"saved")
			check(cfg.get_value("game","shadow_mode22",-1)==mode,"saved shadows")
			check(cfg.get_value("game","quality",-1)==preset,"saved graphics")
		var copy=transfer.decode(transfer.encode(cfg))
		check(copy is ConfigFile and copy.get_value("game","shadow_mode22",-1)==mode,"profile export")
		settings.shadow_mode=-1
		game.load_profile()
		check(settings.shadow_mode==mode and game.build.hero_name=="Торен","restore settings")
	for invalid in [-1,3,true,"1"]:
		cfg.set_value("game","shadow_mode22",invalid)
		check(transfer.decode(transfer.encode(cfg))==null,"reject invalid shadow setting")
	await tap("settings16_reset")
	check(settings.shadow_mode==1 and game.quality==1,"moderate defaults")
	print("LIGHT_SAVE22 ",checks," checks, ",failures," failures")
	game.queue_free()
	await process_frame
	quit(int(failures>0))
