extends SceneTree

var g
var book
var checks:=0
var errors:=[]
var file:="user://echo20_%d.cfg"%Time.get_ticks_usec()
func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")
func check(ok:bool,what:String):
	checks+=1
	if not ok:
		errors.append(what)
		push_error(what)

func setup():
	g=load("res://world.tscn").instantiate()
	g.save_path=file
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	book=g.legacy20

func scene():
	g.quest_taken=true
	g.spawn_stage(1)
	g.panel("")
	g.hero.position=Vector3(0,0,10)
	g.face=Vector2.UP
	g.aim(g.hero,g.face)
	g.invulnerable=0.
	g.grace=0.
	for i in g.foes.size():
		var f=g.foes[i]
		f.node.position=Vector3(5.,0.,9.+i)
		f.hp=5000.
		f.maximum=5000.
		f.active=true
	g.foes[0].node.position=Vector3(0,0,8.35)
	g.foes[1].node.position=Vector3(1.7,0,9.5)
	return g.foes[0]

func taps(key:String):
	g.hud.queue_redraw()
	await process_frame
	await process_frame
	var zones:Dictionary=g.hud.zones
	check(zones.has(key),"Missing "+key+" from "+g.page)
	if not zones.has(key):return
	var b:Rect2=zones[key]
	check(Rect2(Vector2.ZERO,g.hud.size).encloses(b),"Bounds "+key)
	for other in zones:
		if other!=key:check(not b.intersects(zones[other]),key+" intersects "+other)
	for pressed in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.index=2
		e.position=b.get_center()
		e.pressed=pressed
		g.hud._input(e)

func menus():
	g.spawn_stage(0,true)
	g.panel("")
	g.paths.swap_lock=0.
	for size in [Vector2i(1280,720),Vector2i(1600,720)]:
		root.size=size
		g.command("pause")
		await taps("legacy20")
		check(g.page=="legacy20" and paused and not g.visible,"Paused cover")
		for entry in ["classes20","shadow20"]:
			await taps(entry)
			for i in (4 if entry=="shadow20" else 3):
				await taps("legacy20:"+str(i))
				check(book.pick==i,"tab "+str(i))
				g.command("legacy20:wear")
				check(book.style==0 and book.role==-1,"Locked progress")
			await taps("legacy20")
		g.menu_back()
		check(g.page=="pause","back to pause")
		g.command("resume")
		check(not paused and g.visible,"resume")

func melee():
	var f=scene()
	var second=g.foes[1]
	var end:float=f.hp
	for i in 4:
		g.state="block"
		g.phase=.12
		g.take_hit(30.,f)
		g.state="dodge"
		g.phase=.12
		g.counter_time=0.
		g.invulnerable=.18
		g.take_hit(30.,f)
		g.take_hit(30.,f)
		g.invulnerable=0.
	check(book.counts==[4,4,0] and f.hp<end,"earned on actual hits")
	check(not book.known(0) and not book.known(1),"need execution")
	g.state="idle"
	g.counter_time=0.
	f.hp=8.
	check(g.action19.begin(f),"start finisher")
	for i in 68:g.update_hero(1./60.)
	check(f.dead and book.finish and book.known(0) and book.known(1),"finisher unlocks two paths")
	f=scene()
	second=g.foes[1]
	book.role=0
	g.parry(f)
	check(second.stun>.5 and second.shove.length()>3.,"stagger wave")
	second.stun=0.
	g.hero.position.z=12.
	f.node.position=Vector3(-3.,0.,9.)
	second.node.position=Vector3(0.,0.,6.)
	check(g.elements.props.spawn("door",Vector2(0.,8.)),"wave barrier spawned")
	g.hero.position.z=10.
	second.node.position.z=6.7
	g.parry(f)
	check(second.stun==0.,"cover blocks wave")
	g.elements.props.clear()
	book.role=1
	g.state="dodge"
	g.phase=.08
	g.evade()
	end=second.hp
	book.strike(f,62.,false,{})
	check(second.hp<end and book.shot==0. and g.counter_time>0.,"shard once, counter intact")
	end=second.hp
	book.strike(f,62.,false,{})
	check(second.hp==end,"shard once")
	g.panel("classes20")
	g.command("legacy20:0")
	g.command("legacy20:wear")
	check(book.role==1 and not book.msg.is_empty(),"no battle hot swap")

func shades():
	var f=scene()
	g.build.job=1
	g.build.preset()
	f=scene()
	g.foes[1].node.position.x=5.
	book.role=-1
	g.history.clear()
	g.summon(Vector2.UP)
	check(g.ghost==null and g.cooldown[3]==0.,"cannot summon without history")
	# Place the foe on the actual ray from the chosen side of the hero.
	var spot:Vector2=g.echo_pos(Vector2.UP)
	f.node.position=g.floor_pos(spot+Vector2.UP*2.7)
	for i in 3:
		g.history.append({"time":float(i)*.56,"face":Vector2.UP,"duration":.54,"combo":i,"cast":true,"weak":false})
	g.summon(Vector2.UP)
	var health:float=f.hp
	for i in 150:
		g.update_ghost(1./60.)
		g.update_spells(1./60.)
	check(f.hp<health and book.counts[2]==3 and book.trio,"three confirmed echo bolts")
	check(g.ghost==null and g.bolts.is_empty(),"ghost and bolts released")
	var ticket:={}
	book.strike(f,30.,true,ticket)
	book.strike(g.foes[1],30.,true,ticket)
	check(book.counts[2]==4,"one credit per sweep")
	for i in 20:book.strike(f,30.,true,{})
	check(book.rank()==5 and book.memory()==4. and book.known(2),"full shadow progression")
	book.style=3
	check(book.strike(f,40.,false,{})==40.,"start duet")
	check(book.strike(f,40.,true,{})==52.,"complete duet")
	check(book.strike(f,40.,true,{})==40.,"duet never repeats on same actor")
	g.elapsed+=1.51
	check(book.strike(f,40.,false,{})==40.,"duet expired")
	g.arena14.active=true
	var n:int=book.counts[2]
	check(book.strike(f,40.,true,{})==40. and n==book.counts[2] and book.memory()==3.,"training is isolated")
	g.arena14.active=false
	f=scene()
	g.foes[1].node.position.x=6.
	f.node.position=Vector3(-1,0,7)
	g.history=[{"time":0.,"face":Vector2.UP,"duration":.6,"combo":0,"cast":false,"weak":false}]
	book.style=1
	g.summon(Vector2.UP)
	var before:Vector3=g.ghost.position
	for i in 13:g.update_ghost(1./60.)
	var dist:=before.distance_to(g.ghost.position)
	check(dist>.3 and dist<=.861 and g.ghost.position.distance_to(f.node.position)<before.distance_to(f.node.position),"committed physical lunge")
	g.dismiss()
	book.style=2
	g.summon(Vector2.UP)
	check(book.absorb(54.)==27. and book.absorb(54.)==54.,"one shield per summon")
	book.role=2
	g.ghost.position=Vector3(0.,0.,6.)
	g.foes[0].node.position=Vector3(-4.,0.,8.)
	check(g.elements.props.spawn("door",Vector2(0.,7.83)),"swap barrier spawned")
	g.action(3)
	check(book.can_swap() and g.hero.position.z==10.,"no exchange through barrier")
	g.elements.props.clear()
	g.action(3)
	check(not book.can_swap() and g.hero.position.z==6. and g.ghost.position.z==10. and g.cooldown[3]>0.,"one exchange during cooldown")
	g.action(3)
	check(g.hero.position.z==6.,"second exchange forbidden")
	g.dismiss()

func storage():
	g.spawn_stage(0,true)
	g.panel("pause")
	g.paths.swap_lock=0.
	await taps("legacy20")
	await taps("shadow20")
	await taps("legacy20:3")
	await taps("legacy20:wear")
	check(book.style==3,"select duet")
	await taps("legacy20")
	await taps("classes20")
	await taps("legacy20:0")
	await taps("legacy20:wear")
	check(book.role==0 and book.title()=="Несокрушимый","title equipped")
	var cfg:=ConfigFile.new()
	check(cfg.load(file)==OK,"load saved progress")
	var tx=preload("res://profiles/transfer.gd").new()
	var decoded=tx.decode(tx.encode(cfg))
	check(decoded!=null and decoded.get_value("legacy20","role",-1)==0,"transfer code")
	g.queue_free()
	await process_frame
	setup()
	# Let deferred city resources finish initializing before teardown.
	await process_frame
	await process_frame
	check(g.has_save and book.role==0 and book.style==3 and book.rank()==5 and book.trio and book.finish,"cold start")
	check(not book.ward and not book.swapped and book.shot==0.,"no live combat state persisted")
	var bad=ConfigFile.new()
	bad.set_value("legacy20","role",1)
	bad.set_value("legacy20","style",3)
	bad.set_value("legacy20","deed0",-400)
	bad.set_value("legacy20","deed1","fifteen")
	book.read_save(bad)
	check(book.style==0 and book.role==-1 and book.counts==[0,0,0],"no invalid or unearned upgrades")
	book.read_save(ConfigFile.new())
	check(book.rank()==1 and book.style==0 and book.role==-1,"pre 0.20 save defaults")

func run():
	setup()
	g.draft.preset()
	g.command("enter")
	await menus()
	melee()
	shades()
	await storage()
	book=null
	g.queue_free()
	await process_frame
	await process_frame
	print("LEGACY20 ",checks," checks, ",errors.size()," failures ",errors)
	quit(int(not errors.is_empty()))
