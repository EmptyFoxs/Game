extends "jade143.gd"

const Flash=preload("res://saga/flash151.gd")
const FloorPlan=preload("res://delves/strata.gd")
var souvenirs151:=[]
var anchors151:=0

# Independent navigation preflight, not a substitute for the HUD routes.
func placement151():
	var zone=preload("res://journey/locations.gd").new()
	zone.g={"saga":preload("res://saga/saga.gd").new()}
	zone.active=true
	zone.kind="dungeon"
	zone.region=Flash.REGION
	for j in FloorPlan.LAYOUTS+1:
		zone.data=FloorPlan.new(Flash.REGION,0,j).result
		zone.nav.setup(zone.data)
		zone.nav.walls.append(zone.data.gate)
		zone.sites.clear()
		for site in zone.data.sites:zone.sites[site.key]=site
		zone.sites.draft={"pos":preload("res://delves/chamber.gd").new()._threshold(zone)}
		var anchors:=[zone.data.start,zone.sites.chest.pos,zone.sites.secret.pos]
		var points:Array[Vector2]=zone.g.saga.witness.Lock148.around(zone,anchors)
		if not ok(points.size()==3,"three controls on layout "+str(j)):return
		for i in 3:
			var p:=points[i]
			if not ok(zone.valid(p,.83) and zone.clear_path(anchors[i],p,.37) and not zone.nav.plan(zone.data.start,p).is_empty(),"unobstructed layout "+str(j)):return
			for t in zone.data.traps:
				if not ok(p.distance_to(t)>1.89,"avoid traps"):return
			for k in zone.sites:
				if not ok(p.distance_to(zone.sites[k].pos)>1.89,"avoid existing fixture "+k):return
			for prev in i:
				if not ok(p.distance_to(points[prev])>2.82,"separate objects"):return
			anchors151+=1
	ok(anchors151==39,"checked all dry moat layouts")

func save151():
	if not failed.is_empty():return
	var before:Vector2=l._pos()
	var work:Dictionary=g.saga.witness.progress.duplicate()
	var ledger:Dictionary=g.saga.witness.history.duplicate(true)
	var money:int=g.town.data.silver
	var decision:int=g.saga.decision
	await press("pause")
	await press("title")
	var src:=ConfigFile.new()
	if not ok(src.load(save)==OK,"transfer source exists"):return
	var codec=g.profiles.transfer
	var text:String=codec.encode(src)
	var copy=codec.decode(text)
	if not ok(text.begins_with("DR34.") and copy!=null,"decode profile"):return
	await retire()
	if not ok(copy.save(save)==OK,"write profile on disk"):return
	await launch()
	await press("continue")
	reloads+=1
	if not ok(Flash.in_room(l) and l._pos().distance_to(before)<.51,"return to same control"):return
	ok(work==g.saga.witness.progress and ledger==g.saga.witness.history and g.saga.paid==151 and g.town.data.silver==money and g.saga.decision==decision,"shutter, aim, history, testimony and money")

func signal151(side:int):
	if not failed.is_empty():return
	var keys:=Flash.SITES
	if not ok(Flash.in_room(l) and l.sites.has_all(keys) and l.saga_site()==keys[side] and Flash.live(g.saga),"three controls, no credit for entry"):return
	var start:=[]
	for k in keys:
		var p:Vector2=l.sites[k].pos
		if not ok(l.valid(p,.43) and not l.nav.plan(l.data.start,p).is_empty() and l.sites[k].node.is_visible_in_tree(),"reachable "+k):return
		start.append(hash(l.sites[k].node.mesh.get_faces()))
	await use130(keys[2])
	if not ok(not g.saga.ready() and Flash.stage(g.saga)==0,"cannot release a closed shutter"):return
	# Start with the opposite control from the one indicated by the courier.
	await use130(keys[1-side])
	if not ok(Flash.stage(g.saga)==(1 if side else 3) and l.saga_site()==keys[side],"free choice of first station"):return
	var spot:Vector2=l._pos()
	var stage:=Flash.stage(g.saga)
	await menu_action("guide_saga")
	for cmd in ["saga_shelf","saga_pause"]:await press(cmd)
	if not ok(not g.saga.active and not l.sites.has(keys[0]) and not l.sites.has(keys[1]) and not l.sites.has(keys[2]),"shelving puts the instruments away"):return
	for cmd in ["saga_play","saga_close"]:await press(cmd)
	if not ok(Flash.live(g.saga) and l.sites.has_all(keys) and Flash.stage(g.saga)==stage and l._pos().distance_to(spot)<.2,"resume at the same half-set instrument"):return
	await save151()
	await use130(keys[side])
	await use130(keys[2])
	if not ok(Flash.stage(g.saga)==4 and not g.saga.ready() and not g.saga.witness.history.has(605),"short flash aimed at the moat refused"):return
	await use130(keys[1-side])
	if not ok(Flash.result(Flash.stage(g.saga))==side and l.saga_site()==keys[2] and not g.saga.ready(),"alignment is reversible before release"):return
	await use130(keys[1-side])
	if not ok(Flash.result(Flash.stage(g.saga))==-1,"can turn the aligned instrument back to safety"):return
	for j in 2:await use130(keys[1-side])
	await save151()
	if not ok(Flash.result(Flash.stage(g.saga))==side and l.saga_site()==keys[2],"chosen signal retained"):return
	for i in 2:
		if not ok(hash(l.sites[keys[i]].node.mesh.get_faces())!=start[i],"mechanical position restored"):return
	await use130(keys[2])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(605)==[2,"dungeon",side] and not g.saga.witness.progress.has(605),"release signs the physical record"):return
	await press("saga_trace" if side else "saga_watch")
	await press("saga_close")
	if not ok(not g.saga.tracing and not g.saga.ready() and g.saga.decision==(-1 if side else 1),"main task still open with or without report"):return
	await crossing_inside("exit")
	if not ok(w.active and w.pos().distance_to(w.center(2)+l.DEPTH)<4.,"return to the surface at the entrance"):return
	await road(w.center(2)+l.DEPTH,"back under Bone Keep","depth2")
	await save151()
	if not ok(l.sites.has_all(keys) and g.saga.witness.history.get(605)==[2,"dungeon",side],"physical evidence independent of the book answer"):return
	var money:int=g.town.data.silver
	await use130(keys[2])
	if not ok(g.notice==Flash.AFTER[side] and g.town.data.silver==money and not g.saga.ready(),"revisit without repeat credit"):return
	souvenirs151.append(hash(l.sites[keys[2]].node.mesh.get_faces()))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	placement151()
	scene=load("res://world.tscn")
	for side in 2:
		if not failed.is_empty():break
		save="user://flash151_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 151:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.witness.history[600]=[20,"dungeon",side]
		g.saga.paid=151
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
		if not ok(w.active and w.pos()==origin and w.travel_target==null and l.saga_world_point()==w.center(2)+l.DEPTH,"book marks the stairs, no teleport"):break
		await road(w.center(2)+l.DEPTH,"dry moat","depth2")
		await signal151(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	if failed.is_empty():ok(souvenirs151.size()==2 and souvenirs151[0]!=souvenirs151[1],"different models on returning to the release")
	print("FLASH151 ",count," checks ",anchors151," anchors ",length_m," m ",local_steps," steps ",reloads," DR34 ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
