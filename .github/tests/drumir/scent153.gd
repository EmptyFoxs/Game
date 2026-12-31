extends "flash151.gd"

const Scent=preload("res://saga/scent153.gd")
const Watch152=preload("res://saga/lower152.gd")
var anchors153:=0
var shapes153:=[]
var longest153:=0.

# Check each original floor, with and without the two earlier traces.
func placement153():
	var zone=preload("res://journey/locations.gd").new()
	zone.g={"saga":preload("res://saga/saga.gd").new()}
	zone.active=true
	zone.kind="dungeon"
	zone.region=2
	for j in FloorPlan.LAYOUTS+1:
		zone.data=FloorPlan.new(2,0,j).result
		zone.nav.setup(zone.data)
		zone.nav.walls.append(zone.data.gate)
		for previous in 4:
			zone.sites.clear()
			for site in zone.data.sites:zone.sites[site.key]=site
			zone.sites.draft={"pos":preload("res://delves/chamber.gd").new()._threshold(zone)}
			if previous&1:
				var a:Array[Vector2]=zone.g.saga.witness.Lock148.around(zone,[zone.data.start,zone.sites.chest.pos,zone.sites.secret.pos])
				for i in 3:zone.sites[Flash.SITES[i]]={"pos":a[i]}
			if previous&2:
				var q:=Watch152.positions(zone)
				for i in 3:zone.sites[Watch152.SITES[i]]={"pos":q[i]}
			var points:=Scent.positions(zone)
			if not ok(points.size()==3,"three scent stations on %s"%str([j,previous])):return
			for i in 3:
				var p:=points[i]
				if not ok(zone.valid(p,.83) and not zone.nav.plan(zone.data.start,p).is_empty(),"safe path to "+Scent.SITES[i]):return
				for trap in zone.data.traps:
					if not ok(p.distance_to(trap)>1.89,"away from traps"):return
				for k in zone.sites:
					if not ok(p.distance_to(zone.sites[k].pos)>1.89,"clear of "+k):return
				for prev in i:
					if not ok(p.distance_to(points[prev])>2.82,"separate stations"):return
				if i:
					var leg:=points[0]
					var metres:=0.
					for step:Vector2 in zone.nav.plan(leg,p):
						metres+=leg.distance_to(step)
						leg=step
					if not ok(metres>2.82 and metres<=57.,"reachable on a fresh scent trail"):return
					longest153=maxf(longest153,metres)
				anchors153+=1

func transfer153():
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
	if not ok(Scent.in_room(l) and spot.distance_to(l._pos())<.51,"resume in the moat"):return
	ok(g.saga.witness.progress==work and g.saga.witness.history==history and g.saga.decision==answer and g.saga.paid==153 and g.town.data.silver==coins,"scent and report survive")

func trail153(side:int):
	if not failed.is_empty():return
	var key:=Scent.SITES
	if not ok(Scent.live(g.saga) and l.sites.has_all(key) and l.sites.has_all(Flash.SITES) and l.sites.has_all(Watch152.SITES) and l.saga_site()==key[0],"new route coexists with both earlier memories"):return
	if not ok(l.sites[key[0]].beast.is_visible_in_tree() and l.sites[key[0]].beast.who=="Саблезуб","wounded beast beside the thorns"):return
	await use130(key[2])
	if not ok(Scent.stage(g.saga)==0 and not g.saga.ready(),"no passage without the scent"):return
	if side==0:
		await use130(key[1])
		if not ok(Scent.stage(g.saga)==1,"wet dressing from the medic"):return
		await transfer153()
		await use130(key[0])
		if not ok(Scent.stage(g.saga)>129 and l.saga_site()==key[1],"damp dressing absorbs the scent"):return
	else:
		await use130(key[0])
		if not ok(Scent.stage(g.saga)>1 and Scent.stage(g.saga)<128 and l.saga_site()==key[2],"dry fur for patrol"):return
		var starting:=Scent.stage(g.saga)
		for j in 8:
			await use130(Flash.SITES[j%3])
			if Scent.stage(g.saga)==0 or not failed.is_empty():break
		if not ok(Scent.stage(g.saga)==0 and not g.saga.ready() and l.saga_site()==key[0],"detour spent scent and route leads back to thorns"):return
		print("SCENT153 lost trail, original reach ",(starting-1)*.5)
		await use130(key[1])
		await use130(key[0])
		if not ok(Scent.stage(g.saga)>129,"switched to healing"):return
		await use130(key[0])
		if not ok(Scent.stage(g.saga)>1 and Scent.stage(g.saga)<128 and l.saga_site()==key[2],"dressing exchanged for fresh dry fur"):return
	var fresh:=Scent.stage(g.saga)
	for j in 120:frame_inside()
	if not ok(Scent.stage(g.saga)==fresh,"standing still costs no scent"):return
	await transfer153()
	await use130(key[side+1])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(613)==[2,"dungeon",side] and not g.saga.witness.progress.has(613),"trail outcome in the moat"):return
	await press("saga_trace" if side else "saga_watch")
	await press("saga_close")
	if not ok(not g.saga.tracing and not g.saga.ready() and g.saga.decision==(-1 if side else 1),"main remains open despite silence or conflicting testimony"):return
	await crossing_inside("exit")
	await road(w.center(2)+l.DEPTH,"return to the briar","depth2")
	await transfer153()
	if not ok(l.sites.has_all(key) and g.saga.witness.history.get(613)==[2,"dungeon",side],"physical outcome survived departure"):return
	var coins:int=g.town.data.silver
	await use130(key[side+1])
	if not ok(g.notice==Scent.AFTER[side] and not g.saga.ready() and g.town.data.silver==coins,"revisit without new credit"):return
	var model:=[]
	for k in key:model.append(hash(l.sites[k].node.mesh.get_faces()))
	shapes153.append(model)

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	placement153()
	scene=load("res://world.tscn")
	for side in 2:
		if not failed.is_empty():break
		save="user://scent153_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 153:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.witness.history[600]=[20,"dungeon",side]
		g.saga.witness.history[604]=[2,"city",side]
		g.saga.witness.history[605]=[2,"dungeon",1-side]
		g.saga.witness.history[608]=[2,"city",1-side]
		g.saga.witness.history[609]=[2,"dungeon",side]
		g.saga.paid=153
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
		await trail153(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	if failed.is_empty():
		for i in 3:ok(shapes153[0][i]!=shapes153[1][i],"distinct consequence at "+Scent.SITES[i])
	print("SCENT153 ",count," checks ",anchors153," points, longest leg ",longest153," m ",local_steps," steps ",reloads," DR34 ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
