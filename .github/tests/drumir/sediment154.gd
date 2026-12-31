extends "flash151.gd"

const Sediment=preload("res://saga/sediment154.gd")
var anchors154:=0
var models154:=[]

func placement154():
	var zone=preload("res://journey/locations.gd").new()
	zone.g={"saga":preload("res://saga/saga.gd").new()}
	zone.active=true
	zone.kind="dungeon"
	zone.region=3
	for n in 256:
		if not ok(Sediment.valid(n)==(n<=11 or n==22 or n==27),"saved valve settings"):return
	for row in 2:
		var matches:=[]
		for x in range(1,4):
			for y in range(1,3):
				var mark:=x|(y<<2)
				if not Sediment.balance(mark,row):matches.append(mark)
		if not ok(matches==[6+row*5],"only one pair shares clay"):return
	for j in FloorPlan.LAYOUTS+1:
		zone.data=FloorPlan.new(3,0,j).result
		zone.nav.setup(zone.data)
		zone.nav.walls.append(zone.data.gate)
		zone.sites.clear()
		for site in zone.data.sites:zone.sites[site.key]=site
		zone.sites.draft={"pos":preload("res://delves/chamber.gd").new()._threshold(zone)}
		var points:=Sediment.positions(zone)
		if not ok(points.size()==3,"three stations on plan "+str(j)):return
		for i in 3:
			var p:=points[i]
			if not ok(zone.valid(p,.83) and not zone.nav.plan(zone.data.start,p).is_empty(),"approach "+Sediment.SITES[i]):return
			for trap in zone.data.traps:
				if not ok(p.distance_to(trap)>1.89,"outside trap"):return
			for k in zone.sites:
				if not ok(p.distance_to(zone.sites[k].pos)>1.89,"separate from "+k):return
			for prev in i:
				if not ok(p.distance_to(points[prev])>2.82,"separate scales"):return
			anchors154+=1
	print("SEDIMENT154 plan anchors ",anchors154)

func transfer154():
	if not failed.is_empty():return
	var spot:Vector2=l._pos()
	var work:Dictionary=g.saga.witness.progress.duplicate()
	var ledger:Dictionary=g.saga.witness.history.duplicate(true)
	var silver:int=g.town.data.silver
	var answer:int=g.saga.decision
	var route:String=l.saga_site()
	await press("pause")
	await press("title")
	var profile:=ConfigFile.new()
	if not ok(profile.load(save)==OK,"profile exists"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(profile)
	var copy=codec.decode(code)
	if not ok(code.begins_with("DR34.") and copy!=null,"decode transfer"):return
	await retire()
	if not ok(copy.save(save)==OK,"profile on disk"):return
	await launch()
	await press("continue")
	reloads+=1
	if not ok(Sediment.in_room(l) and spot.distance_to(l._pos())<.51 and l.saga_site()==route,"resume in the same hall"):return
	ok(g.saga.witness.progress==work,"saved samples "+str([work,g.saga.witness.progress]))
	ok(g.saga.witness.history==ledger,"saved history "+str([ledger,g.saga.witness.history]))
	ok(g.saga.decision==answer and g.saga.paid==154 and g.town.data.silver==silver,"saved payment "+str([answer,g.saga.decision,g.saga.paid,silver,g.town.data.silver]))

func beam154()->int:
	return hash(l.sites[Sediment.SITES[2]].node.mesh.get_faces())

func wash154(side:int):
	if not failed.is_empty():return
	var keys:=Sediment.SITES
	if not ok(Sediment.live(g.saga) and l.sites.has_all(keys) and l.saga_site()==keys[0],"steps do not solve the trace"):return
	if not ok(Sediment.layout(g.saga)==side and not l.done("chest"),"previous decision and independent chest"):return
	await use130(keys[2])
	if not ok(Sediment.stage(g.saga)==0 and not g.saga.ready(),"empty pans cannot be locked"):return
	await use130(keys[side])
	if not ok(Sediment.stage(g.saga)==(4 if side else 1) and l.saga_site()==keys[1-side],"either sluice goes first"):return
	await transfer154()
	await use130(keys[1-side])
	if not ok(Sediment.stage(g.saga)==5,"both first samples"):return
	var tilt:=beam154()
	await use130(keys[2])
	if not ok(Sediment.stage(g.saga)==5 and not g.saga.ready() and tilt==beam154(),"wrong pair preserves the tilt"):return
	if side:
		await use130(keys[1])
		await use130(keys[0])
		if not ok(Sediment.stage(g.saga)==10 and Sediment.balance(10,1)>0 and l.saga_site()==keys[0],"heavier left deposit"):return
	else:
		await use130(keys[1])
		await use130(keys[1])
		if not ok(Sediment.stage(g.saga)==5,"flushing the right tray cycles back"):return
	await use130(keys[0])
	var level:=6+5*side
	if not ok(Sediment.stage(g.saga)==level and l.saga_site()==keys[2] and tilt!=beam154(),"balanced beam visible"):return
	await use130(keys[2])
	if not ok(Sediment.stage(g.saga)==level+16 and not g.saga.ready(),"sealed but still undecided"):return
	await transfer154()
	await use130(keys[side])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(617)==[3,"dungeon",side] and not g.saga.witness.progress.has(617),"chosen map in the hall"):return
	await press("saga_trace" if side else "saga_watch")
	await press("saga_close")
	if not ok(not g.saga.tracing and not g.saga.ready() and g.saga.decision==(-1 if side else 1),"opposite or deferred report, investigation still open"):return
	await crossing_inside("exit")
	await road(w.center(3)+l.DEPTH,"return to the balance","depth3")
	await transfer154()
	if not ok(l.sites.has_all(keys) and g.saga.witness.history.get(617)==[3,"dungeon",side],"consequence on return"):return
	var coins:int=g.town.data.silver
	await use130(keys[1-side])
	if not ok(g.notice==Sediment.AFTER[side] and not g.saga.ready() and g.town.data.silver==coins,"cannot change the route after delivery"):return
	var model:=[]
	for k in keys:model.append(hash(l.sites[k].node.mesh.get_faces()))
	models154.append(model)

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	placement154()
	scene=load("res://world.tscn")
	for side in 2:
		if not failed.is_empty():break
		save="user://sediment154_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 154:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.witness.history[600]=[20,"dungeon",side]
		g.saga.witness.history[612]=[2,"city",side]
		g.saga.paid=154
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(3)+Vector2(9,10))
		var origin:Vector2=w.pos()
		await menu_action("guide_saga")
		for cmd in ["saga_play","saga_trace","saga_close"]:await press(cmd)
		if not ok(w.active and w.pos()==origin and w.travel_target==null and l.saga_world_point()==w.center(3)+l.DEPTH,"stay on the trail until the player moves"):break
		await road(w.center(3)+l.DEPTH,"Lost City stair","depth3")
		await wash154(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	if failed.is_empty():
		for i in 3:ok(models154[0][i]!=models154[1][i],"different model at "+Sediment.SITES[i])
	print("SEDIMENT154 ",count," checks ",anchors154," points ",length_m," m ",local_steps," steps ",reloads," DR34 ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
