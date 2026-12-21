extends SceneTree

var g
var m
var h
var checks:=0
var errors:=0
var path:="user://retinue-%d.cfg"%Time.get_ticks_usec()

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		errors+=1
		push_error(label)

func draw_page():
	h.queue_redraw()
	await process_frame
	await process_frame

func snap(id:String):
	if DisplayServer.get_name()=="headless" or OS.get_environment("ECHO_RETINUE_SHOTS")=="":return
	await draw_page()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_environment("ECHO_RETINUE_SHOTS")+"/"+id+".png")

func tap(id:String):
	await draw_page()
	check(h.zones.has(id),"Button "+id+" on "+g.page)
	if h.zones.has(id):
		h.press(2,h.zones[id].get_center())
		h.lift(2)

func ticks(n:int):
	for i in n:m.step(1./60.)

func check_layout():
	await draw_page()
	for key in h.zones:
		var zone:Rect2=h.zones[key]
		check(Rect2(Vector2.ZERO,h.size).encloses(zone),"bounds "+key)
		for key2 in h.zones:
			if key2!=key:check(not zone.intersects(h.zones[key2]),"overlap "+key+" "+key2)

func revive():
	g.spawn_stage(1)
	g.panel("")
	g.grace=0.
	var foe=g.spawn_enemy("archer",0.,10.)
	g.damage_foe(foe,500.,Vector2.UP)
	check(m.essence(1) and m.count()==1 and m.active==-1,"first archer essence")
	g.panel("atlas15")
	await tap("ret15_open")
	check(g.page=="ret15" and m.picked==1,"army page")
	await check_layout()
	g.mana=19.
	await tap("ret15_call")
	check(m.active==-1 and g.mana==19.,"not enough mana")
	g.mana=60.
	await tap("ret15_call")
	check(m.active==1 and is_equal_approx(g.mana,40.),"raise archer")
	await snap("undead")
	await tap("ret15_rename")
	await tap("nk:clear")
	await tap("nk:letter:Л")
	await tap("nk:letter:У")
	await tap("nk:letter:К")
	await tap("nk:ok")
	check(m.names[1]=="Лук","Cyrillic touch name")
	await tap("ret15_order1")
	await tap("ret15_back")
	check(g.page=="atlas15","resume hub")
	g.panel("")
	var target=g.spawn_enemy("knight",0.,4.)
	target.active=true
	var hp:int=target.hp
	var flying:=false
	for i in 120:
		m.step(1./60.)
		if m.missiles.size()>0:flying=true
	check(flying and target.hp<hp,"shot and flight")
	g.command("ret15_open")
	g.command("ret15_order2")
	g.command("ret15_back")
	hp=target.hp
	ticks(200)
	check(target.hp==hp,"stand down")
	g.trail.ai.configure(target,"guard",0)
	g.damage_foe(target,900.,Vector2.UP)
	g.command("ret15_open")
	g.command("ret15_next")
	g.command("ret15_call")
	g.command("ret15_back")
	ticks(30)
	check(m.active==2 and m.actor!=null,"raised guard")
	var before:float=g.hp
	g.invulnerable=0.
	g.take_hit(30,null)
	check(before-g.hp<23. and m.ward>0.,"reduced damage")
	check(m.absorb(10.,null)==10.,"ward cooldown")
	g.spawn_stage(0,true)
	g.panel("")
	ticks(5)
	g.command("ret15_recall")
	check(m.active==-1 and g.domain.heat[0]==0.,"withdraw before sentries attack")
	g.command("ret15_open")
	g.command("ret15_call")
	g.command("ret15_back")
	ticks(380)
	check(m.active==-1 and g.domain.surcharge(0)>0,"watch dispersed undead and issued warrant")

func roles():
	g.spawn_stage(1)
	g.panel("")
	g.grace=0.
	for i in 6:
		var kind:="archer" if i in [1,5] else "knight"
		var f=g.spawn_enemy(kind,0.,7.)
		g.trail.ai.configure(f,m.ROLES[i],0)
		g.damage_foe(f,9999.,Vector2.RIGHT)
		check(m.essence(i),"retained role "+str(i))
		g.command("ret15_open")
		m.picked=i
		g.mana=100.
		g.command("ret15_call")
		g.command("ret15_order1")
		g.command("ret15_back")
		check(m.active==i,"summoned "+str(i))
		var target=g.spawn_enemy("knight",0.,5.)
		target.hp=9999
		target.maximum=9999
		target.active=true
		g.hp=50.
		m.shots=2
		var fan:=false
		for j in 146:
			m.step(1./60.)
			if m.missiles.size()==3:fan=true
		check(target.hp<9999,"strike "+str(i))
		if i==1:check(fan,"third shot volley")
		if i==5:check(g.hp>50.,"shaman healing")
		m.earn(5)
		check(m.rank(i)>=2,"progression "+str(i))
		target.dead=true
	check(m.count()==6,"six roles")
	g.spawn_stage(0,true)
	g.panel("")

func bear():
	g.town.data.silver=140
	g.gear.materials[0]=7
	g.frontier.food=1
	g.command("ret15_open")
	await tap("ret15_bear")
	await tap("ret15_call")
	await check_layout()
	await tap("ret15_food")
	check(m.active==6 and m.trust==2 and g.frontier.food==0,"fed fish")
	await tap("ret15_food")
	check(g.town.data.silver==128 and m.trust==3,"honey cost")
	for i in 3:await tap("ret15_gear")
	await snap("bear-gear")
	check(m.armor==3 and g.gear.materials[0]==1 and g.town.data.silver==74,"equipment")
	await tap("ret15_back")
	ticks(65)
	await snap("bear")
	check(m.actor!=null and m.actor.legs.size()==4 and g.domain.surcharge(0)>0,"bear rig")
	g.wild.enter(g.wild.START)
	ticks(5)
	g.command("ret15_open")
	await tap("ret15_sniff")
	check(m.trail.target!=null and g.page=="","scent trail")
	if m.trail.target!=null:
		await snap("bear-path")
		var goal:Vector2=m.trail.target
		var area:int=m.trail.region
		for i in 420:
			g.hero.position=g.floor_pos(g.wild.pos().move_toward(goal,.069))
			ticks(1)
			if m.trail.target==null:break
		check(m.trail.dens.has(area) and m.xp[6]==3,"trail discovered")
		g.hp=45.
		g.command("ret15_open")
		g.command("ret15_sniff")
		check(g.wild.pos().distance_to(g.wild.START)<1. and g.hp<=46.,"secret shortcut to gate preserves HP")
		g.command("ret15_open")
		g.command("ret15_sniff")
		check(g.wild.pos().distance_to(goal)<1. and m.xp[6]==3,"reusable shortcut has no duplicate rewards")
	g.spawn_stage(1)
	g.panel("")
	g.grace=0.
	check(g.elements.props.spawn("crate",Vector2(2.6,8.)),"prop in reach")
	g.command("ret15_open")
	check(m.sniff_label()=="Разбить","contextual order")
	await tap("ret15_sniff")
	ticks(130)
	check(g.elements.props.items.is_empty(),"bear smash")
	g.save_game()
	var cfg:=ConfigFile.new()
	cfg.load(path)
	var dec=g.profiles.transfer.decode(g.profiles.transfer.encode(cfg))
	check(dec!=null,"profile transfer")
	m.fresh()
	check(m.trail.dens.is_empty() and m.active==-1,"no cross-profile leak")
	if dec!=null:
		m.read_save(dec)
		check(m.active==6 and m.armor==3 and m.trail.dens.size()==1 and m.names[1]=="Лук","save and load")
	m.read_save(ConfigFile.new())
	check(m.roster==0 and m.active==-1 and m.trust==0,"legacy defaults")

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path=path
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	h=g.hud
	m=g.retinue
	g.draft.preset()
	g.command("enter")
	await revive()
	roles()
	await bear()
	g.queue_free()
	await process_frame
	for f in [path,path+".profiles"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	print("RETINUE15 ",checks," checks, ",errors," failures")
	quit(1 if errors>0 else 0)
