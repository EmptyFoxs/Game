extends SceneTree
# Use a dedicated profile, the normal command dispatcher and real campaign
# meshes. Only the individual encounter outcomes below are injected.
var g
var t
var c
var checks:=0
var failures:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(value,msg:String):
	checks+=1
	if value:return
	failures+=1
	printerr("COMPANY23 ",msg)

func ui():
	g.hud.queue_redraw()
	await process_frame
	await process_frame
	for id in ["company23_back","company23_view0","company23_view4","company23_add0","company23_talk0_0"]:
		check(g.hud.zones.has(id),"missing "+id)
		if not g.hud.zones.has(id):continue
		var r:Rect2=g.hud.zones[id]
		check(Rect2(Vector2.ZERO,g.hud.size).encloses(r) and r.size.y>=51.,"small or clipped "+id)
		for other in g.hud.zones:
			if other!=id:check(not r.intersects(g.hud.zones[other]),"overlap "+id+" and "+str(other))
	if not OS.get_environment("CAPTURE").is_empty():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("CAPTURE")+"/company23.png")

func select(i:int):
	g.command("company23_view"+str(i))

func enter(i:int):
	select(i)
	g.command("company23_add"+str(i))

func leave(i:int):
	select(i)
	g.command("company23_drop"+str(i))

func reply(i:int):
	select(i)
	var cmd:="company23_talk%d_%d"%[i,c.requests[i]]
	g.command(cmd)
	g.command(cmd)

func report(i:int,kind:String):
	t.kind=kind
	t.done=true
	c.tick(t,.016)
	c.tick(t,.016)
	t.done=false
	check(c.requests[i] in [2,5],"request condition "+str(i)+" "+kind)

func inspect_saves():
	g.save_game()
	var data:=ConfigFile.new()
	check(data.load(g.save_path)==OK,"save exists")
	var transfer=g.profiles.transfer
	var imported=transfer.decode(transfer.encode(data))
	check(imported!=null,"transfer accepted")
	var copy=t.get_script().new()
	copy.read_save(data if imported==null else imported)
	check(copy.company.party==c.party and copy.company.requests==c.requests,"transfer restored party and promises")
	for i in 5:check(copy.company.trust(copy,i)==c.trust(t,i),"trust restored")
	data.set_value("chronicle","companion_0",2)
	data.set_value("chronicle","companion_1",2)
	data.set_value("chronicle","favour_0",99)
	copy.read_save(data)
	check(copy.company.party==[2] and copy.company.requests[0]==0,"invalid/duplicate entries ignored")
	data=ConfigFile.new()
	data.set_value("path","quest",36)
	copy.read_save(data)
	check(copy.company.party.is_empty() and copy.company.unlocked(copy,4) and copy.company.trust(copy,0)==1,"legacy profile neutral")

func camp_tasks():
	t.index=36
	g.panel("trail_final")
	g.command("company23")
	for i in 5:
		enter(i)
		for part in 2:
			reply(i)
			g.command("company23_camp")
			check(c.camp.task==i*2+part,"postgame alternative "+str(i))
			if i==0 and part==0:
				g.hud.queue_redraw()
				await process_frame
				await process_frame
				check(g.hud.zones.has("company23_stop"),"camp controls drawn")
			var id:int=c.camp.task
			for n in 4:g.command("company23_play%d_%d_%d"%[id,n,3-n])
			check(c.camp.retry and c.requests[i]==1+part*3,"wrong order has no reward")
			for n in 4:g.command("company23_play%d_%d_%d"%[id,n,n])
			check(c.camp.task==-1 and c.requests[i]==2+part*3,"correct order")
			reply(i)
		leave(i)
	check(c.requests==[6,6,6,6,6],"ten postgame alternatives")

func run():
	root.size=Vector2i(1280,720)
	g=load("res://world.tscn").instantiate()
	g.save_path="user://company23-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.sound.set_enabled(false)
	g.set_process(false)
	g.set_physics_process(false)
	g.draft.preset()
	g.command("enter")
	t=g.trail
	c=t.company
	await process_frame
	g.panel("trail_map")
	g.command("company23")
	check(g.page=="trail_company","opens")
	enter(0)
	check(c.party.is_empty(),"locked member")
	t.decisions[0]=1
	check(c.unlocked(t,1) and not c.unlocked(t,0),"rescued first")
	var memory:String=c.reaction(t,1)
	t.decisions[0]=0
	check(c.unlocked(t,0) and not c.unlocked(t,1) and c.reaction(t,1)!=memory,"rescue choice changes both")
	t.index=12
	await ui()
	for i in 5:check(c.unlocked(t,i),"available "+str(i))
	enter(0)
	reply(0)
	enter(1)
	reply(1)
	enter(2)
	check(c.party==[0,1] and c.requests==[1,1,0,0,0],"two slots, one acceptance")
	t.back()
	check(g.page=="trail_map","back")
	g.command("company23_drop0")
	check(c.party==[0,1],"stale command")
	t.begin()
	var hero:Vector2=g.xz(g.hero.position)
	c.tick(t,.016)
	check(c.march.members.size()==2,"two bodies")
	for n in 92:
		g.hero.position=g.floor_pos(hero+Vector2.UP*(n*.071))
		c.tick(t,1./60.)
	for i in [0,1]:
		var pos:Vector2=g.xz(c.march.members[i].node.position)
		check(pos.distance_to(hero)>3. and pos.distance_to(g.xz(g.hero.position))<4. and g.in_bounds(pos,.34),"walking companion "+str(i))
	var at:Vector2=g.xz(g.hero.position)
	var trap=t.marker("hazard",at)
	t.traps=[{"model":trap,"at":at}]
	t.kind="listen"
	t.signal_id=0
	t.points=[{"at":at+Vector2.UP*2.,"used":false}]
	c.delay.fill(0.)
	c.signal_step=-1
	c.tick(t,.016)
	check(not trap.visible and c.delay[0]>0. and c.delay[1]>0.,"disarm and signal")
	t.misses=1
	t.done=true
	c.tick(t,.016)
	check(c.requests[1]==1,"missed note")
	t.misses=0
	report(1,"listen")
	report(0,"craft")
	g.panel("pause")
	g.command("company23")
	for i in [0,1]:
		reply(i)
		reply(i)
	g.command("company23_back")
	check(g.page=="pause","pause return")
	g.panel("")
	t.completed=3
	report(0,"ward")
	report(1,"trace")
	g.panel("pause")
	g.command("company23")
	for i in [0,1]:
		reply(i)
		leave(i)
	for i in [2,3]:
		enter(i)
		reply(i)
	g.panel("")
	var f=g.spawn_enemy("knight",at.x+1.,at.y)
	f.active=true
	f.wind=.85
	f.duration=1.
	g.hp=g.max_hp*.4
	t.kind="hunt"
	c.tick(t,.016)
	check(f.wind==0. and f.stun>0. and c.requests[2]==2,"smith interrupts")
	check(g.hp>g.max_hp*.4 and c.delay[3]>0.,"priest heals")
	var healed:float=g.hp
	c.tick(t,.016)
	check(g.hp==healed,"cooldown")
	report(3,"rescue")
	g.panel("pause")
	g.command("company23")
	for i in [2,3]:
		reply(i)
		reply(i)
	g.panel("")
	report(2,"boss")
	g.hp=g.max_hp
	report(3,"hunt")
	g.panel("pause")
	g.command("company23")
	for i in [2,3]:
		reply(i)
		leave(i)
	enter(4)
	reply(4)
	g.panel("")
	var other=g.spawn_enemy("knight",at.x-1.,at.y)
	other.active=true
	g.mana=0.
	c.tick(t,.016)
	check(g.mana==21. and f.shove.x>0. and other.shove.x<0.,"drum")
	t.light_clock=14.
	report(4,"beacon")
	g.panel("pause")
	g.command("company23")
	reply(4)
	reply(4)
	g.panel("")
	t.second_party=true
	report(4,"ambush")
	g.panel("pause")
	g.command("company23")
	reply(4)
	check(c.requests==[6,6,6,6,6],"all ten personal stories")
	inspect_saves()
	t.set_area(false)
	check(c.march.members.is_empty() and c.has(4),"clear actors, keep team")
	t.fresh()
	check(c.party.is_empty() and c.requests==[0,0,0,0,0],"no profile leak")
	await camp_tasks()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.queue_free()
	await process_frame
	print("COMPANY23 ",checks," checks, ",failures," failures")
	quit(0 if failures==0 else 1)
