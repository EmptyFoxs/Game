extends SceneTree

# The Saga suite solves each puzzle. Here the actual districts, routes and
# world event publishers must deliver the objectives. Combat outcomes are
# injected here. The sieges and arsenal suites exercise live battles.
var g
var s
var l
var w
var errors:=[]
var counts:={}
var idx:=0
var checks:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("begin")

func check(pass_test:bool,what:String):
	checks+=1
	if not pass_test:
		errors.append(idx)
		if errors.size()<=25:printerr("ROUTE FAIL ",idx," ",what," ",s.goal()," => ",g.page,"/",l.kind," ",l.target)

func walk():
	for frame in 750:
		if l.trail.is_empty() or g.page!="":return
		g.step(.0333333)

func direct():
	s.open()
	var here:Vector3=g.hero.position
	var owner:bool=l.active
	var place:String=l.kind
	g.command("saga_go")
	check(here==g.hero.position and l.active==owner and place==l.kind,"book only marks a walk")

func visit():
	var expected:String=l.saga_site()
	direct()
	walk()
	check(not s.ready() and l.near(expected) and l.nearest()==expected,"manual arrival "+expected)
	g.command("nearby")

func dungeon(event:String):
	check(l.kind=="dungeon" and l.active,"entered")
	if not l.active:return
	for floor_id in 5:
		g.invulnerable=640.
		for f in g.foes:
			if not f.dead:g.damage_foe(f,999999.,Vector2.RIGHT)
		if s.ready():break
		visit()
		if s.ready() or event!="boss":break
		check(l.level==floor_id+1,"next level")
		if l.level!=floor_id+1:break

func outside(i:int,event:String):
	check(w.active and w.region(w.pos())==i,"region")
	if not w.active:return
	if event=="gather":
		check(w.auto_interact!="","supply route")
		for n in s.needed():
			if n>0:
				if w.danger():
					for f in g.foes:
						if not f.dead and f.active:g.damage_foe(f,999999.,Vector2.RIGHT)
				s.open()
				g.command("saga_go")
			for turn in 540:
				g.step(1./30.)
				if w.harvest.active():
					if absf(w.harvest.cursor()-w.harvest.center)<.035:g.command("harvest_hit")
				elif s.count>n or w.travel_target==null:break
			check(s.count==n+1,"supply pickup")
	else:
		check(w.travel_target!=null and w.data.land(w.travel_target),"patrol location")
		check(l.PATROLS.has(s.BOOK.CHAPTERS[idx][0]),"patrol")
		if w.travel_target==null:return
		var party:String=w.packs._quest_key(w.travel_target)
		var contacts:=0
		for t in 660:
			g.step(1./30.)
			for f in g.foes:
				if f.dead or f.pack.group!=party:continue
				if f.active and g.xz(f.node.position).distance_to(w.pos())<10.:contacts+=1
			if contacts>0 and w.pos().distance_to(w.center(i))>22.5:break
		check(contacts>0,"patrol encountered")
		for f in g.foes:
			if not f.dead and f.pack.group==party:g.damage_foe(f,999999.,Vector2.RIGHT)

func begin():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://route_books_%d.cfg"%Time.get_ticks_usec()
	g.muted=true
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	s=g.saga
	l=g.locals
	w=g.wild
	var prefix:=[]
	for chapter in s.BOOK.CHAPTERS:
		idx=prefix.size()
		s.fresh()
		s.answers=prefix.duplicate()
		s.paid=idx
		prefix.append(0 if chapter[4][0]=="vow" else -1)
		s.active=true
		var event:String=chapter[3][0]
		var i:int=chapter[3][1]
		counts[event]=counts.get(event,0)+1
		g.panel("")
		g.hp=g.max_hp
		g.potions=4
		g.invulnerable=640.
		for f in g.foes:f.active=false
		if event in ["secret","chest","boss"]:
			# Also exercise a saved character who has already looted this place.
			for floor_id in 4:l.marks["%d/%d/%s"%[i,floor_id,event]]=true
		# Independent fixtures start inside the target district or outside at
		# the regional trailhead. saga18 covers uninterrupted cross-area travel.
		if event in ["kill","gather"]:
			w.enter(w.center(i)+w.START,true)
			direct()
		elif event in l.CAVE_GOALS:l.enter(i,"dungeon")
		else:l.enter(i,"city")
		g.invulnerable=640.
		match event:
			"meet","landmark","room","city","dungeon":
				if not s.ready():visit()
				if event=="meet":
					check(l.visitor==chapter[1] and l.sites.has("companion"),"speaker")
					check(g.page=="district" and l.guide=="companion","conversation")
				elif event=="landmark":check(g.page=="district" and l.guide=="landmark","history")
			"secret","chest","boss":dungeon(event)
			"kill","gather":outside(i,event)
			"siege":
				visit()
				check(not g.siege.active and l.siege_briefing(),"confirm at commander")
				g.command("guide_siege")
				check(g.siege.active and g.siege.defending==(s.detail()=="defend"),"battle")
				var assist=g.siege.support
				check(assist.speaker==s.speaker() and not assist.plan.is_empty(),"book companion")
				if not assist.plan.is_empty():
					if assist.plan[1]=="repair":g.siege._gate_hit(20.)
					g.command("siege_support")
					check(assist.used,"intervention")
					var amount:int=g.siege.squad.size()
					var gate:float=g.siege.gate_hp
					g.command("siege_support")
					check(amount==g.siege.squad.size() and gate==g.siege.gate_hp,"single intervention")
				g.siege.finish(true)
				await process_frame
				check(l.active and l.kind=="city" and l.region==i,"leave siege")
			_:check(false,"missing handler")
		check(s.ready(),"incomplete")
		await process_frame
	print("BOOK ROUTES ",counts," ",checks," checks, ",errors.size()," failures")
	g.queue_free()
	await process_frame
	quit(0 if errors.is_empty() else 1)
