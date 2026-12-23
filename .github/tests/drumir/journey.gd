extends SceneTree
var g
var l
var checks:=0
var failures:=0
var capture:=OS.get_environment("CAPTURE")

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("start")
func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		push_error("%s  in %s, %s, %s, %s"%[label,g.page,l.kind,l.region,g.hero.position])
func walk(key:String):
	g.command("walk:"+key)
	for frame in 670:
		g.step(1./60.)
		if l.trail.is_empty() or g.page!="":break
func snap(label:String):
	if capture=="":return
	g.update_camera(1.)
	for f in 3:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(capture+"/"+label+".png")
func start():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://journey.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	var w=g.wild
	l=g.locals
	await snap("quarter0")
	g.command("quarter")
	check(l.kind=="city" and l.active and not g.in_city and not w.active,"Quarter loads alone")
	await snap("quarter")
	g.command("guide_open")
	await snap("guide")
	check(g.page=="district" and l.guide=="sites","plan")
	g.command("guide_back")
	walk("portal")
	g.command("portal:13")
	check(g.page=="district" and l.region==0,"cannot skip discovery at the portal")
	g.command("guide_back")
	for room in l.ROOMS:
		walk(room)
		check(l.kind==room and l.active,"enter "+room)
		if room=="inn":await snap("inn")
		walk(room)
		check(g.page=="life","host "+room)
		g.panel("")
		walk("exit")
		check(l.kind=="city" and l.near(room),"return to "+room)
		await process_frame
	walk("exit")
	check(g.in_city and not l.active and not l.saved,"East gate")
	g.command("world_open")
	await snap("world")
	for i in w.count():
		w.enter(w.center(i)+w.START)
		check(w.objs.has("door"+str(i)) and w.objs.has("depth"+str(i)),"world points")
		for cave in [false,true]:
			var key:=("depth" if cave else "door")+str(i)
			g.command("site:"+key)
			for frame in 340:
				g.step(1./60.)
				if not w.active:break
			check(l.active and l.region==i and l.kind==("dungeon" if cave else "city"),"arrive "+key)
			if not l.active:continue
			if not cave:
				for k in l.sites:
					if l.sites[k].has("node"):continue
					check(not l.nav.plan(l._pos(),l.sites[k].pos).is_empty(),"route "+k)
			if i==13:await snap("depth" if cave else "arch")
			l._leave()
			check(w.active and not l.active and w.region(w.pos())==i,"return "+key)
			await process_frame
	l.enter(0,"city")
	walk("portal")
	check(g.page=="district" and l.guide=="portals","portal")
	g.command("portal:13")
	check(l.kind=="city" and l.region==13 and l.near("portal"),"portal arrival")
	walk("dungeon")
	check(l.hostile() and l.under_city,"dungeon")
	var guard:Dictionary=g.foes[0]
	var before:float=g.hp
	g.action(2,Vector2.UP)
	g.take_hit(30,guard)
	check(g.counter_time>0 and g.hp==before,"dodge before impact")
	var full:float=guard.hp
	g.damage_foe(guard,10.,Vector2.UP)
	check(g.counter_time==0. and guard.hp<full,"one counterattack")
	g.state="idle"
	g.invulnerable=0.
	var spike:Vector2=l.data.traps[0]
	g.hero.position=g.floor_pos(spike)
	l.tick(.01)
	check(l.done("trap0") and g.hp<before,"trap fired")
	var after:float=g.hp
	g.invulnerable=0.
	l.tick(.01)
	check(g.hp==after,"spent trap")
	for i in 4:
		check(l.hostile() and l.level==i,"depth "+str(i))
		await snap("arkha"+str(i))
		for f in g.foes:g.damage_foe(f,999999.,Vector2.UP,true)
		var gold:int=g.town.data.silver
		for k in ["secret","relic","chest","chest2"]:
			g.hero.position=g.floor_pos(l.sites[k].pos)
			l.use(k)
			check(l.done(k),"marked "+k)
		check(g.town.data.silver>gold,"loot")
		g.command("pause")
		g.command("title")
		g.load_profile()
		g.command("continue")
		check(l.active and l.level==i and l.region==13 and l.done("secret") and l.done("relic"),"resume")
		check(g.foes.is_empty(),"foes stay dead")
		check(l.near("chest2") and not l.usable("chest2"),"no duplicate loot")
		if i<3:
			g.hero.position=g.floor_pos(l.sites.down.pos)
			l.use("down")
		await process_frame
	g.command("guide_open")
	g.command("guide_replay")
	g.command("guide_reset")
	check(l.level==0 and not l.done("secret") and not g.foes.is_empty(),"replay")
	l._leave()
	check(l.kind=="city" and l.near("dungeon"),"return to city")
	for i in [4,7,8,12,29]:
		w.enter(w.center(i)+w.START,true)
		g.saga.fresh()
		for chapter in g.saga.BOOK.CHAPTERS:
			if chapter[3][0]=="gather" and chapter[3][1]==i:break
			g.saga.answers.append(0 if chapter[4][0]=="vow" else -1)
		g.saga.active=true
		g.saga.open()
		g.command("saga_go")
		check(w.active and w.auto_interact!="" and w.objs[w.auto_interact].has("slot"),"gather route "+str(i))
		await process_frame
	print("JOURNEY ",checks," checks, ",failures," failures")
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
