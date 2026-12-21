extends SceneTree
const Saga=preload("res://saga/saga.gd")
const Geo=preload("res://wild/geo.gd")
const Growth=preload("res://progression/growth.gd")

# Deterministic reward model, not a timed playthrough. Each routed chest
# or switch has two guards, a boss has six. Count only fresh discoveries.
# Optional encounters here stand for regular same-level field enemies.
func pace(encounters:int)->Array:
	var s=Saga.new()
	var seen:={0:true}
	var xp:=0
	var path:=[]
	for i in s.TOTAL:
		var goal:Array=s.BOOK.CHAPTERS[i][3]
		var region:int=goal[1]
		var lv:int=Geo.LEVELS[region]
		if not seen.has(region):
			seen[region]=true
			xp+=Growth.discovery_reward(Geo.DISCOVERY_TIERS[region])
		var hero:=Growth.level(xp)
		var count:int=goal[3] if goal.size()>3 else 1
		if goal[0] in ["secret","chest","boss"]:
			var floor_lv:=Growth.scene_level(lv,hero,i,false)
			var fights:=6 if goal[0]=="boss" else 2
			xp+=fights*Growth.adjusted(Growth.dungeon_reward(floor_lv,false),hero,floor_lv)
		match goal[0]:
			"siege":xp+=Growth.siege_reward(lv)
			"boss":
				var enemy:=Growth.scene_level(lv+2,hero,i,true)
				xp+=Growth.adjusted(Growth.dungeon_reward(enemy,true),hero,enemy)
			"chest":xp+=44
			"kill":
				var enemy:=Growth.scene_level(lv,hero,i,false)
				xp+=count*Growth.adjusted(Growth.field_reward(enemy,false,false),hero,enemy)
			"gather":xp+=count*6
		xp+=s.xp(i)+encounters*Growth.field_reward(hero,false,false)
		if (i+1)%30==0:
			path.append(Growth.level(xp))
	print("SAGA ",encounters," ",path," XP ",xp)
	return path

const Town=preload("res://town.gd")
var checks:=0
var errors:=0
var game
var capture:=OS.get_environment("CAPTURE")

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("test")

func check(ok:bool,line:String):
	checks+=1
	if not ok:
		if errors<12:push_error("Growth "+line)
		errors+=1

func migration():
	var t=Town.new()
	var old:=ConfigFile.new()
	var start:=0
	for lv in range(1,40):
		var price:=100 if lv<10 else 105+(lv-10)*5
		for within in price:
			var xp:=start+within
			var scaled:=Growth.migrate(xp)
			t.data.xp=scaled
			check(t.level()==lv and absf(t.xp_ratio()-float(within)/price)<.0051,"legacy XP "+str(xp))
		start+=price
	check(start==6225 and Growth.threshold(40)==11215,"preserved 40")
	for surplus in [0,1,734,40000]:
		old.set_value("city","xp",6225+surplus)
		t.read_save(old)
		check(t.level()==40 and t.data.legacy_xp==surplus and t.progress()==0,"bank "+str(surplus))
		t.earn(3)
		var now:=ConfigFile.new()
		t.write(now)
		var imported=Town.new()
		imported.read_save(now)
		check(imported.data==t.data,"migration persisted once")
		imported.earn(1)
		check(imported.progress()==4+mini(surplus,1) and imported.data.legacy_xp==maxi(0,surplus-1),"quarter XP carried across save")
		imported.fresh()
		check(imported.level()==1 and imported.data.legacy_xp==0,"new hero")

func curve():
	var t=Town.new()
	for lv in range(1,101):
		var target:=Growth.threshold(lv)
		t.data.xp=target
		check(t.level()==lv and t.progress()==0 and t.xp_ratio()==0.,"level threshold "+str(lv))
		if lv==1:continue
		var hp:int=t.bonus_health()
		var mana:int=t.bonus_mana()
		var attack:float=t.bonus_power()
		t.data.xp-=1
		check(t.level()==lv-1 and t.progress()==t.span()-1 and t.xp_ratio()<1.,"boundary "+str(lv))
		check(t.bonus_health()<hp and t.bonus_mana()<mana and t.bonus_power()<attack,"no dead level "+str(lv))
	check(Growth.threshold(100)==38125 and Growth.threshold(10)==1810 and Growth.threshold(3)==200,"targets")
	for rank in 21:
		t.data.xp=38125+rank*1500
		check(t.level()==100 and t.mastery()==rank and t.bonus_health()==544+5*rank and t.bonus_mana()==260+2*rank,"master "+str(rank))
	t.earn(75000)
	check(t.mastery()==20 and t.xp_ratio()==1.,"master cap")
	for lv in range(1,101):
		check(Growth.tier(lv) in range(1,41) and Growth.tier(lv)<=lv,"trade tier "+str(lv))
		check(Growth.warden_scale(lv)>=1. and Growth.warden_scale(lv)<=2.8,"warden scale "+str(lv))
	check(Growth.warden_scale(3)==1. and is_equal_approx(Growth.warden_scale(20),2.8),"training and high tier")
	check(Growth.side_reward(95)==95 and Growth.side_reward(430)==145 and Growth.side_reward(860)==210,"side rewards")
	check(Growth.dungeon_reward(30,true)==186 and Growth.siege_reward(30)==150,"unique combat rewards")
	for i in Geo.LEVELS.size():
		var before:int=65+Geo.DISCOVERY_TIERS[i]*4
		check(absf(before*.4-Growth.discovery_reward(Geo.DISCOVERY_TIERS[i]))<.51,"discovery "+str(i))
		check(Geo.LEVELS[i] in range(1,101),"area "+str(i))
	check(Growth.field_reward(25,false,false)==14 and Growth.adjusted(14,30,25)==14 and Growth.adjusted(14,42,25)==1,"weak farming")
	check(Growth.scene_level(97,14,32,true)==17 and Growth.scene_level(1,90,268,true)==87,"story scaling")
	var quiet:=pace(0)
	var route:=pace(1)
	var hunt:=pace(2)
	for i in 9:
		check(quiet[i]<route[i] and route[i]<hunt[i],"choice still matters in volume "+str(i))
	check(route[0] in range(10,15) and route[2] in range(30,38) and route[8] in range(90,97),"pacing")
	check(hunt[7]<100 and hunt[8]==100,"endgame")

func page(origin:String,label:String):
	game.panel(origin)
	await process_frame
	await process_frame
	check(game.hud.zones.has("growth"),"link from "+origin)
	game.command("growth")
	await process_frame
	await process_frame
	check(game.page=="growth" and game.hud.zones.has("growth_back"),"growth opens")
	if capture!="" and DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(capture+"/growth_"+label+".png")
	game.command("growth_back")
	check(game.page==origin,"back to "+origin)

func test():
	migration()
	curve()
	game=load("res://world.tscn").instantiate()
	game.save_path="user://growth16_%d.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	game.sound.set_enabled(false)
	game.set_process(false)
	game.set_physics_process(false)
	await process_frame
	game.command("enter")
	game.town.data.xp=Growth.threshold(46)+192
	game.refresh_gear()
	await page("pause","mid")
	game.town.data.xp=Growth.threshold(100)+1499
	game.refresh_gear()
	var before:int=game.max_hp
	game.wild.gain(1,0,[])
	check(game.max_hp==before+5 and game.town.mastery()==1,"mastery updates live health")
	check(game.wild.trade.earned()==42,"continued training")
	await page("sheet","master")
	var saved:=ConfigFile.new()
	check(saved.load(game.save_path)==OK,"saved")
	var transfer=game.profiles.transfer
	var cfg=transfer.decode(transfer.encode(saved))
	check(cfg!=null,"transfer")
	if cfg!=null:
		var t=Town.new()
		t.read_save(cfg)
		check(t.mastery()==1 and t.level()==100 and t.progress()==0,"transfer level stable")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	game.queue_free()
	await process_frame
	print("GROWTH 16 | checks ",checks," errors ",errors)
	quit(1 if errors else 0)
