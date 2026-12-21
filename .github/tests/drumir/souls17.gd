extends SceneTree

var g
var s
var m
var h
var checks:=0
var errors:=0
var path:="user://souls17-%d.cfg"%Time.get_ticks_usec()

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		errors+=1
		push_error(label)

func frames():
	h.queue_redraw()
	await process_frame
	await process_frame

func snap(label:String):
	var dest:=OS.get_environment("CAPTURE")
	if dest.is_empty() or DisplayServer.get_name()=="headless":return
	await frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(dest+"/"+label+".png")

func tap(id:String):
	await frames()
	check(h.zones.has(id),"No touch target "+id+" on "+g.page)
	if not h.zones.has(id):return
	var b:Rect2=h.zones[id]
	check(Rect2(Vector2.ZERO,h.size).encloses(b) and b.size.y>=54,"Size "+id)
	for other in h.zones:
		if other!=id:check(not b.intersects(h.zones[other]),id+" overlaps "+other)
	h.press(1,b.get_center())
	h.lift(1)
	await frames()

func prey(kind:String,lv:int,elite:=false)->Dictionary:
	var victim:Dictionary=g.spawn_enemy("boss" if elite else ("archer" if kind=="archer" else "knight"),0.,6.)
	victim.level=lv
	g.trail.ai.configure(victim,kind,0)
	g.damage_foe(victim,99999.,Vector2.UP)
	return victim

func hunts():
	var w=g.wild
	for i in 9:
		var area:int=s.ZONES[i] if i<3 else [1,2,2,1,5,3][i-3]
		var role:String=s.QUARRY[i] if i<3 else m.ROLES[i-3]
		var point:Vector2=s.hunting_ground(area,role)
		var a:Dictionary=w.packs._field(Vector2i((point/w.packs.GROUP_STEP).floor()))
		check(w.data.land(point) and a.has("roles") and a.roles.has(role) and a.area==area,"Real pack for "+role)
		w.enter(point)
		w.packs.tick(.35)
		var found:=false
		for f in g.foes:
			if f.pack.role==role and f.pack.group==a.key:
				found=true
				g.damage_foe(f,9999.,Vector2.RIGHT)
				check(s.levels[s.family(role)]>0,"Stone from world prey "+role)
				if i>=3:check(m.essence(i-3),"Trace for "+role)
				break
		check(found,"Prey at map point "+role)
		check(s.hunting_ground(area,role)!=point,"Next pack after a kill "+role)
		s.fresh()
	m.fresh()

func collecting():
	g.spawn_stage(1)
	g.panel("")
	g.grace=0.
	var worker:=prey("worker",2)
	check(s.levels==[0,2,0] and s.sources[1]=="worker" and s.dust==0,"First gnoll stone")
	s.fallen(worker)
	check(s.dry==0,"Single kill cannot generate another stone")
	for i in 3:prey("worker",1)
	check(s.dust==0 and s.dry==3,"Three duplicates")
	var old_cfg:=ConfigFile.new()
	s.write(old_cfg)
	s.fresh()
	s.read_save(old_cfg)
	prey("worker",1)
	check(s.dust==1 and s.dry==0,"Fourth duplicate after reload becomes dust")
	prey("guard",16)
	check(s.levels[1]==16 and s.dust==2 and s.sources[1]=="guard","Replaced lower stone")
	prey("archer",8)
	prey("shaman",12)
	check(s.levels==[8,16,12] and m.essence(5),"Three families and summon coexist")
	prey("warden",21,true)
	check(s.levels[1]==21 and s.dust==4,"Boss stone and bonus dust")
	g.paths.swap_lock=0.

func granary():
	g.panel("heirs")
	await tap("souls17")
	check(g.page=="souls17" and paused and not s.available(),"Unowned creature can't receive a cut")
	await snap("souls17-start")
	await tap("souls17:companions")
	check(g.page=="ret15" and m.picked==6,"Choose bear")
	await tap("ret15_call")
	await tap("ret15_back")
	check(g.page=="souls17" and m.active==6,"New pet returns to its stone")
	await tap("souls17:next")
	check(s.picked==0 and s.objective().point==null,"Existing gnoll trace can be raised")
	await tap("souls17:prev")
	await tap("souls17:1")
	var first:String=s.apply_key()
	g.paths.swap_lock=1.
	s.act(first)
	check(s.cuts[6]==0 and s.dust==4,"No recuts during combat")
	g.paths.swap_lock=0.
	await tap(first)
	check(s.cuts[6]==1 and s.links[6]==1 and s.dust==4 and not s.available(),"Free first cut, rank gate")
	check(s.objective().point is Vector2,"Next objective has a world point")
	await tap("souls17:pin")
	check(g.page=="tracker" and g.tracker.active()==g.tracker.Pin.SOULS17 and g.tracker.point() is Vector2,"Journal pin and map")
	g.tracker._action(g.tracker.active())
	check(g.page=="souls17","Open from journal")
	m.earn(11)
	s.act(first)
	check(s.cuts[6]==1 and s.available(),"Stale tap can't spend next grade")
	await tap(s.apply_key())
	check(s.cuts[6]==2 and s.dust==1 and s.links[6]==1,"Second cut costs dust")
	m.earn(45)
	check(not s.available(),"Insufficient dust")
	s.dust=10
	g.paths.selected=2
	var cash:int=g.town.data.silver
	var third:String=s.apply_key()
	await tap(third)
	s.act(third)
	check(s.cuts[6]==3 and s.dust==4 and g.town.data.silver==cash+8 and not s.available(),"Highest cut paid once")
	await snap("souls17-ward")
	var before:float=m._share()
	check(is_equal_approx(m._delay(),2.6),"Guard interval")
	await tap("souls17:2")
	check(s.price()==1 and s.swapping(),"Rebinding price")
	await snap("souls17")
	await tap(s.apply_key())
	check(s.cuts[6]==3 and s.links[6]==2 and s.dust==3 and g.town.data.silver==cash+8,"Recut without duplicate gift")
	check(is_equal_approx(before-m._share(),.12) and is_equal_approx(m._delay(),3.2),"Guard branch removed")
	await tap("souls17:0")
	await tap(s.apply_key())
	await tap("heirs")
	check(g.page=="heirs","Return to hub")

func team():
	g.panel("")
	m.step(.05)
	var f:Dictionary=g.spawn_enemy("knight",0.,5.)
	f.active=true
	f.hp=9000
	f.maximum=f.hp
	m._hit(f,Vector2(0,4),12.)
	check(f.hp<9000 and s.pulses[6]==1,"Real pet strike charges")
	check(is_equal_approx(s.resonate(0,f,20.),20.),"Inactive bond does not change base hit")
	for job in 3:
		g.build.job=job
		g.build.preset()
		for path_index in 4:
			g.paths.selected=path_index
			var echo:int=s.ECHO[g.paths.active()]
			for k in 3:
				s.links[6]=k
				s.pulses[6]=0
				f.kind="knight"
				f.stun=0.
				f.wind=.4
				g.hp=25.
				g.mana=0.
				var n:float=s.resonate(6,f,100.)
				check(n>=112. and n<=117. and s.pulses[6]==1,"Passive damage bound")
				check(is_equal_approx(s.resonate(6,f,100.),n) and g.hp==25. and g.mana==0.,"No early pulse")
				var burst:float=s.resonate(6,f,100.)
				check(is_equal_approx(burst,n+(75. if k==0 else 0.)+(30. if echo==s.SLASH else 0.)),"Pulse damage for "+g.paths.title())
				check((g.hp>25.)==(k==2 or echo==s.VIGOR),"Healing for "+g.paths.title())
				check(g.mana==float(6*int(k==2)+4*int(echo==s.MANA)),"Mana for "+g.paths.title())
				check((f.stun>0.)==(echo==s.CHILL),"Control for "+g.paths.title())
				if echo==s.CHILL:
					f.kind="boss"
					f.stun=0.
					s.pulses[6]=2
					check(is_equal_approx(s.resonate(6,f,100.),burst+30.) and f.stun==0.,"Boss immune to control")
	s.pulses[6]=2
	s.view=2
	f.dead=true
	g.build.job=1
	g.build.preset()
	g.paths.selected=0

func storage():
	g.save_game()
	var cfg:=ConfigFile.new()
	check(cfg.load(path)==OK,"Persist saved game")
	var dec=g.profiles.transfer.decode(g.profiles.transfer.encode(cfg))
	check(dec!=null,"Character code round trip")
	s.fresh()
	check(s.levels==[0,0,0] and s.cuts.count(0)==7 and s.dust==0,"Another hero starts clean")
	if dec!=null:
		m.read_save(dec)
		s.read_save(dec)
		check(s.cuts[6]==3 and s.links[6]==2 and s.view==2 and s.pulses[6]==2 and s.dust==2,"Saved companion and pulse")
		var before:int=g.town.data.silver
		g.panel("souls17")
		g.paths.swap_lock=0.
		s.act("souls17:0")
		s.act(s.apply_key())
		check(g.town.data.silver==before,"Rebinding after reload pays nothing")
	cfg.set_value("souls17","levels",[-42,5.1,199])
	cfg.set_value("souls17","links",[-1,false,3,4,-2,{},1])
	cfg.set_value("souls17","cuts",["bad",3])
	s.read_save(cfg)
	check(s.levels==[0,0,100] and s.links.count(-1)==7 and s.cuts.count(0)==7,"Bounded malformed arrays")
	cfg.erase_section("souls17")
	m.read_save(cfg)
	s.read_save(cfg)
	check(s.levels==[0,0,0] and s.dust==0 and m.owned(6) and m.rank(6)>=6,"Legacy companion unchanged")

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path=path
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	h=g.hud
	m=g.retinue
	s=g.souls17
	g.draft.preset()
	g.command("enter")
	hunts()
	collecting()
	await granary()
	team()
	storage()
	g.queue_free()
	await process_frame
	for f in [path,path+".profiles"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	print("SOULS17 ",checks," checks, ",errors," failures")
	quit(1 if errors>0 else 0)
