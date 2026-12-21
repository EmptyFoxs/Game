extends SceneTree

# Exercise the actual UI, including the in-game keyboard, two on-disk kit
# formats and all four commands. Gameplay ticks are driven explicitly.
var g
var p
var errors:=[]
var checks:=0
var uid:="user://abilities16-%d.cfg"%Time.get_ticks_usec()
var shots:=OS.get_environment("CAPTURE")
const Growth=preload("res://progression/growth.gd")

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		errors.append(label)
		if errors.size()<=8:push_error(label)

func setup():
	g=load("res://world.tscn").instantiate()
	g.save_path=uid
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.sound.set_enabled(false)
	p=g.paths
	await process_frame

func redraw():
	g.hud.queue_redraw()
	await process_frame
	await process_frame

func shot(label:String):
	if shots.is_empty():return
	await redraw()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots+"/"+label+".png")

func tap(key:String):
	await redraw()
	var h=g.hud
	check(h.zones.has(key),"key "+key)
	if not h.zones.has(key):return
	var box:Rect2=h.zones[key]
	check(Rect2(Vector2.ZERO,h.size).encloses(box),"visible "+key)
	for other in h.zones:
		if other!=key:check(not box.intersects(h.zones[other]),key+" overlaps "+other)
	for down in [true,false]:
		var evt:=InputEventScreenTouch.new()
		evt.index=0
		evt.position=box.get_center()
		evt.pressed=down
		h._input(evt)

func menus():
	g.command("enter")
	g.command("kit_edit")
	await tap("talent_path0")
	check(p.selected==0 and p.kit_name()=="Поход","primary kit")
	for lv in range(1,13):
		g.town.data.xp=Growth.threshold(lv)
		for k in 2:
			for n in 4:
				check(p.ready_move(k,n)==(lv>=[1,3,5,8][n]),"unlock kit %d slot %d at %d"%[k,n,lv])
	# The two cards must be different even before the third slot opens.
	check(p.moves_for(0)[0]!=p.moves_for(1)[0],"different starter")
	await shot("branches")
	await tap("talent_kits")
	await shot("kits")
	await tap("talent_name1")
	await shot("naming")
	await tap("nk:clear")
	for letter in "ГРОЗА":await tap("nk:letter:"+letter)
	await tap("nk:ok")
	check(p.kit_name(1)=="Гроза" and not p.renaming(),"rename via touch")
	await tap("talent_name1")
	await tap("nk:clear")
	p.keyboard.field.text="поход"
	await tap("nk:ok")
	check(p.renaming() and p.kit_name(1)=="Гроза","reject duplicate names")
	await tap("nk:cancel")
	check(p.kit_name(1)=="Гроза" and not p.renaming(),"cancel rename")
	await tap("talent_edit1")
	await tap("talent_slot3")
	await tap("talent_leaf1")
	await tap("talent_skill6")
	check(p.kit[0]==0 and p.moves_for(1)[3]==6 and p.skill_id(3)==24,"edit reserve without equipping")
	await shot("moves")
	await tap("talent_traits")
	await tap("talent_slot1")
	await tap("talent_trait2")
	check(p.traits_for(1)==[3,2] and not p.has_trait(2),"passive in reserve")
	await shot("passives")
	await tap("talent_kits")
	await shot("ready")
	await tap("talent_kit1")
	check(p.kit_name()=="Гроза" and p.skill_id(3)==26 and p.has_trait(2),"activate both")
	await tap("talent_spells")
	await tap("talent_skill0")
	check(p.loadout[0]==[0,4,1,6],"swap occupied third and first")
	await tap("talent_stats")
	await tap("talent_path1")
	check(p.kit_name(1)=="Охота","name belongs to branch")
	await tap("talent_path0")
	await tap("talent_back")
	var profile:=ConfigFile.new()
	check(profile.load(uid)==OK,"load profile for transfer")
	var transfer=g.profiles.transfer
	var copy:ConfigFile=transfer.decode(transfer.encode(profile))
	check(copy!=null and copy.get_value("talents","n01")=="Гроза" and copy.get_value("talents","s03")==6,"transfer names and fourth slot")
	g.queue_free()
	await process_frame
	await setup()
	check(p.kit_name()=="Гроза" and p.has_trait(2) and p.loadout[0]==[0,4,1,6],"persistent four-slot kit")
	g.command("continue")
	g.command("kit_toggle")
	check(p.kit[0]==0 and p.skill_id(0)==2,"quick swap")
	g.command("kit_edit")
	check(p.tab==3 and g.page=="talents","hold opens both kits")
	await tap("talent_name1")
	g.command("talent_back")
	check(not p.renaming() and g.page=="talents","back cancels rename")
	g.command("talent_back")

func migration():
	var cfg:=ConfigFile.new()
	cfg.set_value("talents","job",1)
	cfg.set_value("talents","branch",1)
	cfg.set_value("talents","k1",1)
	for slot in 2:
		for pair in ["s","r"]:cfg.set_value("talents",pair+"0"+str(slot),slot)
		for pair in 2:cfg.set_value("talents","t0%d%d"%[pair,slot],-1)
	for pair in ["s","r"]:
		for slot in 2:
			cfg.set_value("talents",pair+"1"+str(slot),[4,2][slot] if pair=="s" else [2,0][slot])
			cfg.set_value("talents","t1"+str(int(pair=="r"))+str(slot),[4,1][slot] if pair=="s" else [2,5][slot])
	p.read_save(cfg)
	check(p.loadout[0].slice(0,2)==[0,1] and p.spare_moves[0]==p.START_MOVES[1],"legacy stock reserve")
	check(p.moves_for(1).slice(0,2)==[4,2] and p.moves_for(0).slice(0,2)==[2,0],"preserve 0.15 moves")
	check(p.kit[1]==1 and p.traits_for(1)==[4,1] and p.traits_for(0)==[2,5],"preserve 0.15 passives")
	for k in 2:
		var arr:=p.moves_for(k) as Array
		check(arr.size()==4,"new slots")
		for move in arr:check(arr.count(move)==1 and p.unlocked(move),"migrated move")
	cfg.set_value("talents","s12",4)
	cfg.set_value("talents","s13",9999)
	cfg.set_value("talents","n11",[])
	p.read_save(cfg)
	check(p.kit_name()=="Охота","reject corrupt name")
	for move in p.loadout[1]:check(p.unlocked(move) and p.loadout[1].count(move)==1,"reject corrupt extras")

func combat():
	for job in 3:
		p.fresh()
		g.build.job=job
		g.build.preset()
		g.town.data.xp=Growth.threshold(40)
		g.quest_taken=true
		g.spawn_stage(1)
		g.panel("")
		g.hero.position=Vector3.ZERO
		g.mana=g.max_mana
		g.hp=g.max_hp*.5
		p.selected=0
		for i in g.foes.size():
			var f=g.foes[i]
			f.node.position=Vector3(0,0,-1.35-.55*i)
			f.hp=9999.
			f.maximum=f.hp
		for j in 4:
			g.command("mastery"+str(j))
			check(p.cd[j]>0 and p.ready_at.has(p.skill_id(j)),"cast %d:%d"%[job,j])
		check(p.swap_lock==4.,"combat lock")
		g.command("kit_toggle")
		check(p.kit[0]==0,"quick swap blocked")
		for i in 239:p.tick(1./60.)
		g.command("kit_toggle")
		check(p.kit[0]==0,"still locked")
		p.tick(1./60.)
		var carried:float=p.cd[3]
		g.command("kit_toggle")
		check(p.kit[0]==1 and p.skill_id(1)==21+job*3,"new kit after 4s")
		check(carried>0 and is_equal_approx(p.cd[1],carried) and not p.cast(1),"same skill in different slot keeps cooldown")
		g.command("kit_toggle")
		check(is_equal_approx(p.cd[3],carried),"cooldown restored")

func run():
	await setup()
	await menus()
	migration()
	combat()
	g.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(uid))
	print("ABILITIES16 ",checks," checks, errors ",errors.slice(0,10))
	quit(0 if errors.is_empty() else 1)
