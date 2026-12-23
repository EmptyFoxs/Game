extends SceneTree

# Verify actual crossings, not just a path returned by the planner. The
# exhaustive fixture suites cover the individual published scenes and clues.
var g
var w
var l
var s
var checks:=0
var errors:=[]

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		errors.append(why)
		printerr("SAGA18 ",why," at ",g.page," ",l.kind," ",g.hero.position," ",s.goal())

func chapter(i:int):
	g.panel("")
	s.fresh()
	for n in i:s.answers.append(0 if s.scene(n)[0]=="vow" else -1)
	s.paid=i
	s._prepare()
	s.active=true
	s.open()

func find_scene(event:String)->int:
	for i in s.TOTAL:
		if s.BOOK.CHAPTERS[i][3][0]==event:return i
	return -1

func direct():
	if g.page!="saga":s.open()
	var before:=[g.hero.position,g.in_city,w.active,l.root,l.kind,l.level,g.hp,g.potions,s.count]
	g.command("saga_go")
	check(before==[g.hero.position,g.in_city,w.active,l.root,l.kind,l.level,g.hp,g.potions,s.count],"route only sets the next walk")
	check(g.page=="","back to play")

func local(key:String):
	direct()
	for f in 650:
		if l.trail.is_empty() or g.page!="":break
		g.step(1./30.)
	check(l.near(key) and l.nearest()==key and not s.ready(),"manual local action "+key)
	g.command("nearby")

func outside(key:String):
	direct()
	check(w.guarded_route and w.auto_interact.is_empty(),"manual world action "+key)
	for f in 500:
		if w.travel_target==null or not w.active:break
		g.step(1./30.)
	w.refresh()
	check(w.active and w.focus==key and not s.ready(),"walked to "+key)
	g.command("world_use")

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://saga18_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	w=g.wild
	l=g.locals
	s=g.saga
	s.open()
	g.command("saga_play")
	check(not s.ready() and "Кварталы" in s.next_step(),"first step visible")
	direct()
	check(g.in_city and not l.active,"quarter requires explicit entry")
	g.command("quarter")
	check(s.ready() and l.kind=="city","arrival")
	s.open()
	g.command("saga_pick0")
	var reward:int=g.town.data.silver
	g.command("saga_pick0")
	check(s.receipt and s.paid==1 and reward==g.town.data.silver,"single reward")
	chapter(5)
	local("dungeon")
	check(l.active and l.kind=="dungeon" and s.ready(),"city to first floor")
	# A book can be read inside a dungeon, but never used as an escape.
	chapter(10)
	local("exit")
	check(l.active and l.kind=="city" and l.region==0,"dungeon to city")
	local("exit")
	check(g.in_city and not s.ready(),"city to original hub")
	direct()
	for f in 600:
		if g.page!="":break
		g.step(1./30.)
	check(g.page=="talk" and g.town.speaker=="gate" and not w.active,"manual departure")
	g.command("buy_leave")
	check(w.active and not s.ready(),"crossed the gate")
	var jobs:int=w.packs._ambushes.size()
	direct()
	check(w.travel_target==w.center(1)+w.START and w.packs._ambushes.size()==jobs,"no remote opponents")
	var start:Vector2=w.pos()
	g.step(1./30.)
	check(w.pos().distance_to(start)<.7,"no delayed warp")
	g.move_dir=Vector2.RIGHT
	g.step(1./30.)
	g.move_dir=Vector2.ZERO
	check(w.travel_target==null,"manual movement interrupts")
	chapter(0)
	outside("door0")
	check(l.active and l.region==0 and s.ready(),"field to city")
	chapter(10)
	local("exit")
	check(w.active,"city to field")
	chapter(5)
	outside("depth0")
	check(l.active and l.kind=="dungeon" and s.ready(),"field to dungeon")
	var combat:int=find_scene("siege")
	chapter(combat)
	direct()
	check(not g.siege.active,"no distant siege")
	g.command("guide_siege")
	check(not g.siege.active,"no command outside a briefing")
	# An existing square needs the correct speaker without respawning.
	var town:int=s.goal()[1]
	s.active=false
	l.enter(town,"city")
	var district=l.root
	var hero:Vector3=g.hero.position
	chapter(combat)
	check(l.root==district and hero==g.hero.position and l.visitor==s.speaker(),"speaker on current square")
	local("companion")
	check(l.siege_briefing() and not g.siege.active,"battle offered only at commander")
	g.command("guide_back")
	g.command("guide_siege")
	check(not g.siege.active,"declined briefing")
	g.command("nearby")
	g.command("guide_siege")
	check(g.siege.active and g.siege.defending==(s.detail()=="defend"),"confirmed siege")
	g.siege.finish(true)
	await process_frame
	check(s.ready(),"battle credited")
	chapter(find_scene("gather"))
	direct()
	check(not w.active,"no distant harvest")
	var before:Vector3=g.hero.position
	var index:int=s.current()
	g.save_game()
	g.command("pause")
	g.command("title")
	g.load_profile()
	g.command("continue")
	check(l.active and g.hero.position.is_equal_approx(before) and s.current()==index and s.active,"position and chapter after load")
	check(g.tracker.pin==g.tracker.Pin.SAGA,"pin persisted")
	# Follow only the live marker, without using a book route or asking
	# auto-walk to interact. Changing the pinned objective suspends staging.
	var gathering:int=s.goal()[1]
	w.enter(w.center(gathering)+w.START,true)
	for frame in 10:g.step(1./30.)
	var raw:String=l._field_resource
	check(not raw.is_empty() and w.objs.has(raw) and w.objs[raw].pos==g.tracker.point(),"nearby deposit highlighted")
	check(w.travel_target==null and w.auto_interact.is_empty() and not w.harvest.active() and s.count==0,"manual search grants nothing")
	chapter(10)
	w.enter(w.center(1)+w.START,true)
	g.tracker.pin=g.tracker.Pin.SEA
	jobs=w.packs._ambushes.size()
	for frame in 12:g.step(1./30.)
	check(jobs==w.packs._ambushes.size(),"another pin leaves book patrol dormant")
	g.tracker.pin=g.tracker.Pin.SAGA
	var preview=g.tracker.point()
	check(preview!=null and jobs==w.packs._ambushes.size(),"map preview has no side effects")
	for frame in 30:g.step(1./30.)
	var group:String=w.packs._quest_key(g.tracker.point())
	check(w.packs._ambushes.has(group) and w.packs._ambushes.size()==jobs+1 and w.travel_target==null,"manual travel stages one patrol")
	for frame in 30:g.step(1./30.)
	direct()
	check(w.packs._ambushes.size()==jobs+1 and w.travel_target==g.tracker.point(),"walking again preserves patrol")
	print("SAGA18 ",checks," checks, errors ",errors)
	g.queue_free()
	await process_frame
	quit(int(not errors.is_empty()))
