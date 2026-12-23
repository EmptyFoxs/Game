extends SceneTree

var g
var h
var m
var b
var checks:=0
var failed:=0
var save:="user://bonds20-%d.cfg"%Time.get_ticks_usec()

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(msg)

func paint():
	h.queue_redraw()
	await process_frame
	await process_frame

func snap(label:String):
	var dir:=OS.get_environment("ECHO_BONDS_SHOTS")
	if DisplayServer.get_name()=="headless" or dir.is_empty():return
	await paint()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(dir+"/"+label+".png")

func tap(id:String):
	await paint()
	check(h.zones.has(id),"Missing "+id+" in "+g.page)
	if not h.zones.has(id):return
	var r:Rect2=h.zones[id]
	check(Rect2(Vector2.ZERO,h.size).encloses(r) and r.size.y>=54.,id+" bounds")
	for j in h.zones:
		if id!=j:check(not r.intersects(h.zones[j]),id+" overlaps "+j)
	h.press(2,r.get_center())
	h.lift(2)

func frames(n:int):
	for j in n:m.step(1./60.)

func interface():
	g.panel("pause")
	await tap("legacy20")
	await tap("bonds20")
	check(g.page=="bonds20" and paused and b.picked==6,"New hero starts at bear")
	await snap("bear-new")
	b.act("bonds20:choose0:6")
	check(b.route[6]==-1,"Locked pact until recruited")
	g.town.data.silver=40
	await tap("bonds20:retinue")
	await tap("ret15_call")
	await tap("ret15_back")
	check(g.page=="bonds20" and m.active==6,"Recruit from personal quest")
	await tap("bonds20:choose0:6")
	b.act("bonds20:choose1:6")
	check(b.route[6]==0 and b.steps[6]==0,"Reject stale path switch")
	await tap("bonds20:orders")
	await tap("bonds20:focus2:6")
	await tap("bonds20:order1:6")
	check(m.order==1 and b.focus[6]==2,"Issued orders")
	await snap("orders")
	await tap("bonds20:story")
	await tap("bonds20:break:6")
	await tap("bonds20:stay")
	check(m.active==6 and b.route[6]==0,"Cancel oath break")
	await tap("legacy20")
	check(g.page=="legacy20","Return to legacy book")
	await tap("legacy20:back")
	check(g.page=="pause","Return to parent")

func expedition():
	g.spawn_stage(1)
	g.panel("")
	g.grace=0.
	m.issue(6,0)
	frames(1)
	m.earn(4)
	g.emit_event("den",0,"bear")
	check(b.evolved(6) and b.steps[6]==1,"Den unlocks evolved bear")
	g.command("ret15_open")
	await tap("ret15_bond")
	await snap("bear-evolved")
	await tap("legacy20")
	g.panel("")
	m.ward=0.
	m.actor.position=g.hero.position
	var amount:float=m.absorb(25.,null)
	check(amount<25. and b.charge[6]==1,"First guarded strike")
	g.hp=45.
	g.mana=15.
	m.ward=0.
	m.absorb(25.,null)
	check(g.hp>45. and g.mana>15. and b.charge[6]==0,"Bear vow heals and restores mana")
	m.ward=0.
	m.absorb(25.,null)
	g.emit_event("caravan",0,"raid")
	check(m.active==-1 and b.away[6]==1 and b.route[6]==0 and b.charge[6]==0,"Protector leaves after raid")
	g.command("ret15_open")
	m.picked=6
	for id in ["ret15_call","ret15_order1","ret15_sniff","ret15_food","ret15_gear"]:g.command(id)
	check(m.active==-1 and m.armor==0 and m.trust==2,"Dismissed ally cannot be summoned by shortcuts")
	g.command("ret15_bond")
	b.act("bonds20:mend:6")
	check(b.away[6]==1,"Must make amends first")
	await snap("bear-left")
	g.panel("")
	g.emit_event("gather",0,"0")
	g.command("bonds20")
	await tap("bonds20:mend:6")
	check(m.active==-1 and b.can_join(6) and b.evolved(6),"Return with intact earned evolution")
	await tap("bonds20:orders")
	await tap("bonds20:order0:6")
	await tap("bonds20:story")
	await tap("bonds20:break:6")
	await tap("bonds20:leave:6")
	check(m.active==-1 and b.away[6]==1 and b.route[6]==-1 and m.rank(6)==2,"Voluntary breach resets path alone")
	g.panel("")
	g.emit_event("boss",0,"world")
	g.command("bonds20")
	await tap("bonds20:mend:6")
	await tap("bonds20:choose1:6")
	check(b.route[6]==1 and not b.evolved(6),"Return and take a new path")
	g.panel("")
	for j in 2:
		check(g.elements.props.spawn("crate",Vector2(2.6,8.)),"Crate for pact")
		g.command("ret15_open")
		m.picked=6
		g.command("ret15_sniff")
		frames(130)
		check(b.steps[6]==j+1,"Actual smash advances oath")
	check(b.evolved(6),"Bear assault evolution")

func tactics():
	g.spawn_stage(1)
	g.panel("")
	g.grace=0.
	for f in g.foes:f.active=false
	var near=g.spawn_enemy("knight",0.,6.5)
	var wind=g.spawn_enemy("knight",0.,4.7)
	var far=g.spawn_enemy("archer",2.,3.)
	wind.wind=1.
	for f in [near,wind,far]:
		f.hp=5000
		f.maximum=5000
		f.active=true
	m.roster=127
	m.traces=63
	m.issue(1,1)
	var p:Vector2=g.xz(g.hero.position)
	for i in 3:
		b.focus[1]=i
		check(m._target(p,p).node==[near,wind,far][i].node,"Target priority "+str(i))
	g.watch.sneaking=true
	check(m._target(p,p).is_empty(),"Stealth")
	g.watch.sneaking=false
	near.active=false
	wind.active=false
	b.route[1]=1
	m.earn(4)
	m.ready=.0
	frames(530)
	check(b.evolved(1) and far.hp<5000,"Archer quest via physical projectiles")
	m.issue(1,2)
	check(m.missiles.is_empty() and m._target(p,p).is_empty(),"Cease fire cancels queued shots")
	g.command("bonds20")
	await snap("archer")
	root.size=Vector2i(1600,720)
	await tap("bonds20:next")
	await snap("guard")
	await tap("bonds20:choose1:2")
	await tap("bonds20:orders")
	await tap("bonds20:order1:2")
	root.size=Vector2i(1280,720)
	g.panel("")
	frames(1)
	near.active=true
	for i in 2:
		near.breach=0.
		m._hit(near,p,8.)
	check(b.steps[2]==1,"A repeated hit on the same enemy does not count twice")
	far.breach=0.
	m._hit(far,p,8.)
	wind.active=true
	m._hit(wind,p,8.)
	check(b.steps[2]==3 and not b.evolved(2),"Personal task and rank are both required")
	m.earn(4)
	check(b.evolved(2),"Rank triggers earned evolution")
	g.command("bonds20")
	await snap("guard-evolved")
	g.panel("")
	for f in [near,wind,far]:f.active=false

func powers():
	var f=g.spawn_enemy("knight",0.,6.)
	f.active=true
	f.hp=9000
	f.maximum=9000
	var p:Vector2=g.xz(g.hero.position)
	for i in 7:
		m.issue(i,0)
		m.earn(4)
		frames(1)
		for j in 2:
			b.route[i]=j
			b.steps[i]=b.goal(i)
			b.charge[i]=0
			g.frontier.party.slots=[1,6]
			g.frontier.party.locks=[2.,4.]
			m.actor.position=g.hero.position
			f.pressure=0.
			f.wind=0.
			for k in b.interval(i):
				if j==0:
					m.ward=0.
					m.absorb(25.,f)
				else:
					f.breach=0.
					f.brace=0.
					m._hit(f,p,10.,4.5)
				check(b.charge[i]==(k+1)%b.interval(i),"Pulse at exact interval %d/%d"%[i,j])
			check(is_equal_approx(g.frontier.party.locks[0],1.2) and is_equal_approx(g.frontier.party.locks[1],3.2),"Both helpers respond %d/%d"%[i,j])
		g.frontier.party.slots=[-1,-1]
	check(b.summary().contains("7 / 7"),"Seven personal evolutions")

func transfer():
	b.charge[6]=2
	b.focus[6]=2
	b.away[3]=1
	g.save_game()
	var cfg:=ConfigFile.new()
	cfg.load(save)
	var copy=g.profiles.transfer.decode(g.profiles.transfer.encode(cfg))
	check(copy!=null,"Transport code")
	m.fresh()
	check(b.away.count(0)==7 and b.route.count(-1)==7 and b.focus.count(1)==7,"No cross-hero state")
	m.read_save(copy if copy!=null else cfg)
	check(b.focus[6]==2 and b.away[3]==1 and b.evolved(6) and b.charge[6]==2,"Recover choices, absence and charge")
	cfg.set_value("retinue","oath20",[7,"",{},-1,null,1,1])
	cfg.set_value("retinue","trial20",[-22,999])
	cfg.set_value("retinue","away20",[7,0,"",0,{},1,1])
	m.read_save(cfg)
	check(m.active==-1 and b.route[0]==-1 and b.steps[6]==0 and b.away[0]==0,"Reject invalid fields and forced recruitment")
	for key in ["focus20","oath20","trial20","away20","pulse20"]:cfg.erase_section_key("retinue",key)
	m.read_save(cfg)
	check(m.active==6 and m.rank(6)>=2 and b.route.count(-1)==7,"Old roster imports with no imposed pacts")

func run():
	root.size=Vector2i(1280,720)
	g=load("res://world.tscn").instantiate()
	g.save_path=save
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	h=g.hud
	m=g.retinue
	b=g.bonds20
	await interface()
	await expedition()
	await tactics()
	powers()
	transfer()
	g.queue_free()
	await process_frame
	for suffix in ["",".profiles"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(save+suffix))
	print("BONDS20 ",checks," checks, ",failed," failures")
	quit(1 if failed>0 else 0)
