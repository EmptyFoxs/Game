extends SceneTree

const PROFILE:="user://drumir_pearls_qa.cfg"
var game
var gear
var checks:=0
var failed:=0
var capture:=OS.get_environment("CAPTURE")

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(what)

func frames():
	await process_frame
	await process_frame

func snap(name:String):
	if capture.is_empty() or DisplayServer.get_name()=="headless":return
	await frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(capture+"/"+name+".png")

func tap(cmd:String):
	await frames()
	var zones:Dictionary=game.hud.zones
	check(zones.has(cmd),"Missing button "+cmd)
	if not zones.has(cmd):return
	var box:Rect2=zones[cmd]
	check(Rect2(Vector2.ZERO,game.hud.size).encloses(box),"Button fits "+cmd)
	for down in [true,false]:
		var event:=InputEventScreenTouch.new()
		event.index=1
		event.position=box.get_center()
		event.pressed=down
		game.hud._input(event)

func spawn():
	game=load("res://world.tscn").instantiate()
	game.save_path=PROFILE
	root.add_child(game)
	gear=game.gear
	game.sound.set_enabled(false)
	game.set_process(false)
	game.set_physics_process(false)
	await frames()

func old_inventory():
	var cfg:=ConfigFile.new()
	var old:=[3,6,3,6]
	for i in 4:
		cfg.set_value("workshop","equip%d"%i,old[i])
		cfg.set_value("workshop","made%d"%(i*2+i%2),3)
	for i in 6:cfg.set_value("workshop","stock%d"%i,i+2)
	gear.read_save(cfg)
	check(gear.worn==old and gear.pearls==0 and gear.materials==[2,3,4,5,6,7],"Import 0.7 stock and all four pieces")
	check(gear.bonuses(old)==[29,18,72,7],"Mixed 0.7 bonuses unchanged")
	check(gear.bonuses([3,3,3,3])==[38,8,20,15],"Dawn bonuses unchanged")
	check(gear.bonuses([6,6,6,6])==[13,26,120,7],"Dusk bonuses unchanged")
	check(gear.sailing()==0.,"No boat bonus from old gear")
	cfg.set_value("workshop","pearls",-3)
	cfg.set_value("workshop","equip0",7)
	cfg.set_value("workshop","equip2",99)
	gear.read_save(cfg)
	check(gear.pearls==0 and gear.worn==[0,6,0,6],"No negative stock or unearned items")

func run():
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROFILE))
	await spawn()
	old_inventory()
	game.command("enter")
	check(game.in_city and gear.pearls==0 and gear.made.count(0)==12,"New hero resets workshop")
	game.command("gear_open")
	await tap("gear_line2")
	check(gear.pattern==2 and gear.cost()=={0:5,6:1},"First tide pattern")
	await tap("gear_info0_need")
	await tap("gear_info6")
	check(gear.help_id==6 and gear.materials.size()==6,"Pearl source help and regular market stock")
	await snap("tide-source")
	var stock:Array=gear.materials.duplicate()
	game.command("gear_forge")
	game.command("gear_start")
	check(not gear.temper.striking,"shortage blocks forging")
	game.command("gear_back")
	check(gear.materials==stock and gear.worn[0]==0,"No partial payment on shortage")
	gear.add_pearl(43)
	gear.add_pearl(-5)
	check(gear.pearls==43,"Adding pearls is independent of trade")
	gear.materials.fill(100)
	game.town.data.silver=500
	game.town.data.xp=game.town.Growth.threshold(48)
	game.refresh_gear()
	for id in ["stone","ember","thunder"]:game.crafting.bag[id]=4
	await tap("gear_grade3")
	await tap("gear_previous")
	check(gear.tier==2,"Step back to required rank")
	game.command("gear_wear")
	check(gear.pearls==43 and gear.worn[0]==0,"No rank skipping")
	var hp:float=game.max_hp
	game.hp=hp*.5
	for i in 4:
		await tap("gear_slot%d"%i)
		await tap("gear_line2")
		for t in range(1,4):
			game.command("gear_grade%d"%t)
			var before:int=gear.pearls
			if i==2 and t==3:await snap("tide-recipe")
			if t>1:
				for n in gear.temper.FIELD[t-1]:gear.temper.gain(gear,"kill")
			if t==1:await tap("gear_forge")
			else:game.command("gear_forge")
			game.command("gear_start")
			for n in 3:
				gear.temper.clock=0.
				game.command("gear_hit")
			check(gear.worn[i]==6+t and gear.pearls==before-[1,3,5][t-1],"Paid once for each tier")
			game.command("gear_wear")
			check(gear.pearls==before-[1,3,5][t-1],"No double spend")
			var attachment=game.hero._rig.get_node_or_null("EquippedPiece"+str(i))
			check(attachment!=null and attachment.get_child(0).mesh.get_surface_count()==1,"Single surface per equipment socket")
		check(is_equal_approx(gear.sailing(),[0.,.1,.1,.2][i]),"Two and four piece ship bonuses")
	check(gear.materials==[67,67,67,67,64,88] and gear.pearls==7 and game.town.data.silver==84,"All four recipes paid from separate stocks")
	check(gear.bonuses(gear.worn)==[32,11,54,26],"All tide bonuses")
	check(is_equal_approx(game.max_hp,hp+54.) and is_equal_approx(game.hp,game.max_hp*.5),"No health refill through wardrobe changes")
	await snap("tide-back")
	await tap("gear_remove")
	check(gear.worn[3]==0 and is_equal_approx(gear.sailing(),.1),"Removing breaks full bonus")
	await tap("gear_wear")
	check(gear.worn[3]==9 and gear.pearls==7,"Free re-equip")
	await tap("gear_back")
	game.queue_free()
	await frames()
	await spawn()
	check(gear.worn==[9,9,9,9] and gear.pearls==7 and gear.made.slice(8)==[3,3,3,3],"Reload tide inventory from disk")
	game.command("continue")
	check(is_equal_approx(game.max_hp,hp+54.),"Bonus applied exactly once on reload")
	for job in 3:
		game.build.job=job
		game.build.preset()
		gear.apply()
		game.command("gear_open")
		game.command("gear_slot0")
		check(gear.item_name(0,9).begins_with(gear.WEAPON[job]),"Correct weapon for class")
		check(game.hero._rig.get_node("EquippedPiece0").get_meta("design")==Vector3i(0,9,job),"Correct weapon mesh")
		await snap("tide-class"+str(job))
		game.command("gear_back")
	game.wild.enter(Vector2(-420,16))
	var start:Vector2=game.wild.pos()
	check(game.wild.sail(),"Boat is active before the sea trial")
	game.move_dir=Vector2.RIGHT
	# Ship acceleration takes 225 ms. Check distance during acceleration and again at full speed.
	for tick in 6:game.update_hero(1./60.)
	check(absf(start.distance_to(game.wild.pos())-(8.64*.1*.1/(2.*.225)))<.002,"Ship accelerates with the tide set")
	for tick in 10:game.update_hero(1./60.)
	start=game.wild.pos()
	for tick in 6:game.update_hero(1./60.)
	check(absf(start.distance_to(game.wild.pos())-.864)<.002,"Four pieces increase actual boat speed by 20 percent")
	game.queue_free()
	await frames()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROFILE))
	print("PEARLS ",checks," checks, ",failed," failures")
	quit(1 if failed else 0)
