extends "flash151.gd"

const Lower=preload("res://saga/lower152.gd")
var anchors152:=0
var travel152:=0.
var final152:=[]

func preflight152():
	var zone=preload("res://journey/locations.gd").new()
	zone.g={"saga":preload("res://saga/saga.gd").new()}
	zone.active=true
	zone.kind="dungeon"
	zone.region=Lower.REGION
	for j in FloorPlan.LAYOUTS+1:
		zone.data=FloorPlan.new(Lower.REGION,0,j).result
		zone.nav.setup(zone.data)
		zone.nav.walls.append(zone.data.gate)
		for flash in 2:
			zone.sites.clear()
			for site in zone.data.sites:zone.sites[site.key]=site
			zone.sites.draft={"pos":preload("res://delves/chamber.gd").new()._threshold(zone)}
			if flash:
				var earlier:Array[Vector2]=zone.g.saga.witness.Lock148.around(zone,[zone.data.start,zone.sites.chest.pos,zone.sites.secret.pos])
				if not ok(earlier.size()==3,"signal layout"):return
				for i in 3:zone.sites[Flash.SITES[i]]={"pos":earlier[i]}
			var points:=Lower.positions(zone)
			if not ok(points.size()==3,"three posts on layout "+str(j)+" after signal "+str(flash)):return
			for i in 3:
				var p:=points[i]
				if not ok(zone.valid(p,.83) and not zone.nav.plan(zone.data.start,p).is_empty(),"navigation to post"):return
				for t in zone.data.traps:
					if not ok(p.distance_to(t)>1.89,"avoid traps"):return
				for k in zone.sites:
					if not ok(p.distance_to(zone.sites[k].pos)>1.89,"clear of "+k):return
				for prev in i:
					if not ok(p.distance_to(points[prev])>2.82,"separate posts"):return
				anchors152+=1

func frame_inside():
	var squad:Array=l.sites.get(Lower.SITES[0],{}).get("squad",[])
	var before:=[]
	for unit in squad:before.append(g.xz(unit.body.global_position))
	var room=l.root
	super()
	if l.root!=room:return
	for j in squad.size():
		var unit=squad[j]
		if not is_instance_valid(unit.body):continue
		var here:Vector2=g.xz(unit.body.global_position)
		var distance:float=before[j].distance_to(here)
		if distance<.0001:continue
		if not ok(distance<.11 and l.clear_path(before[j],here,.25),"walking guard stays in corridor"):return
		travel152+=distance

func transfer152():
	if not failed.is_empty():return
	var spot:Vector2=l._pos()
	var work:Dictionary=g.saga.witness.progress.duplicate()
	var history:Dictionary=g.saga.witness.history.duplicate(true)
	var coins:int=g.town.data.silver
	var answer:int=g.saga.decision
	await press("pause")
	await press("title")
	var profile:=ConfigFile.new()
	if not ok(profile.load(save)==OK,"profile exists"):return
	var codec=g.profiles.transfer
	var text:String=codec.encode(profile)
	var copy=codec.decode(text)
	if not ok(text.begins_with("DR34.") and copy!=null,"decode transfer"):return
	await retire()
	if not ok(copy.save(save)==OK,"profile on disk"):return
	await launch()
	await press("continue")
	reloads+=1
	if not ok(Lower.in_room(l) and spot.distance_to(l._pos())<.51,"resume in the moat"):return
	ok(g.saga.witness.progress==work and g.saga.witness.history==history and g.saga.decision==answer and g.saga.paid==152 and g.town.data.silver==coins,"orders and report survive")

func assignment152(side:int):
	if not failed.is_empty():return
	var key:=Lower.SITES
	if not ok(Lower.live(g.saga) and l.sites.has_all(key) and l.sites.has_all(Flash.SITES) and l.saga_site()==key[0],"live watch alongside the old signal"):return
	var first:=travel152
	await use130(key[1])
	if not ok(Lower.stage(g.saga)==8 and not g.saga.ready(),"stairs named as muster point"):return
	if side==0:
		await transfer152()
		await use130(key[0])
		if not ok(Lower.stage(g.saga)==1 and not g.saga.ready(),"sent one from the watch"):return
		await use130(key[0])
		if not ok(Lower.stage(g.saga)==5 and not g.saga.ready(),"escort other guard"):return
		await transfer152()
		await use130(key[1])
	else:
		await use130(key[1])
		if not ok(Lower.stage(g.saga)==0,"muster can be cancelled"):return
		await use130(key[0])
		await use130(key[2])
		if not ok(Lower.stage(g.saga)==2,"one guard at breach"):return
		await use130(key[0])
		await use130(key[1])
		if not ok(Lower.stage(g.saga)==3 and not g.saga.ready(),"split patrol is not a victory"):return
		await transfer152()
		await use130(key[1])
		if not ok(Lower.stage(g.saga)==6,"reunite the split patrol"):return
		await use130(key[2])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(609)==[2,"dungeon",side] and not g.saga.witness.progress.has(609),"physical result"):return
	if not ok(travel152-first>2.,"men walked"):return
	await press("saga_trace" if side else "saga_watch")
	await press("saga_close")
	if not ok(not g.saga.tracing and not g.saga.ready() and g.saga.decision==(-1 if side else 1),"main remains open, silent or opposite account"):return
	await crossing_inside("exit")
	await road(w.center(2)+l.DEPTH,"return to the watch","depth2")
	await transfer152()
	if not ok(l.sites.has_all(key) and g.saga.witness.history.get(609)==[2,"dungeon",side],"revisit without rewrites"):return
	for unit in l.sites[key[0]].squad:
		ok(unit.post==side+1 and unit.body.is_visible_in_tree(),"two sentries at the chosen post")
	var coins:int=g.town.data.silver
	await use130(key[side+1])
	if not ok(g.notice==Lower.AFTER[side] and not g.saga.ready() and g.town.data.silver==coins,"return message without another payout"):return
	final152.append(hash(l.sites[key[2]].node.mesh.get_faces()))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	preflight152()
	scene=load("res://world.tscn")
	for side in 2:
		if not failed.is_empty():break
		save="user://lower152_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 152:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.witness.history[600]=[20,"dungeon",side]
		g.saga.witness.history[604]=[2,"city",side]
		g.saga.witness.history[605]=[2,"dungeon",1-side]
		g.saga.paid=152
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(2)+Vector2(-18,17))
		var origin:Vector2=w.pos()
		await menu_action("guide_saga")
		for cmd in ["saga_play","saga_trace","saga_close"]:await press(cmd)
		if not ok(w.active and w.pos()==origin and w.travel_target==null and l.saga_world_point()==w.center(2)+l.DEPTH,"stay on the road with the stairs marked"):break
		await road(w.center(2)+l.DEPTH,"dry moat","depth2")
		await assignment152(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	if failed.is_empty():ok(final152.size()==2 and final152[0]!=final152[1],"different breach models")
	print("LOWER152 ",count," checks ",anchors152," anchors ",travel152," sentry metres ",local_steps," steps ",reloads," DR34 ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
