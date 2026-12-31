extends "wide153.gd"

# Only the chapter boundary and the road approach are prepared. Both trips
# through the arch, all comparisons and the delivery use the normal controls.
const FloorPlan=preload("res://delves/strata.gd")
var anchors156:=0
var carried156:=0.
var jump156:=0.
var outcomes156:=[]
var retro156:=false

func press(key:String):
	if retro156 and key=="settings16_back" and failed.is_empty():
		await super.press("quality")
		for mode in [2,0,1,2]:
			if not ok(g.quality==0 and g.detail_quality()==0 and not g.display16.adaptive and g.display16.shadow_mode==mode and g.display16.effective_shadows()==mode and g.sun.shadow_enabled==(mode!=0),"Retro independent shadows "+str(mode)):return
			await super.press("shadows")
	await super.press(key)
	if retro156 and key in ["resume","continue"] and failed.is_empty():
		ok(g.quality==0 and g.detail_quality()==0 and g.display16.shadow_mode==0 and not g.sun.shadow_enabled,"Retro and shadows restored")

func inspect_gate(id:int):
	if not retro156:
		super(id)
		return
	var tile:Vector2i=w.cell(w.pos())
	if not ok(tile==w.data.CELLS[id] and w.chunks.has(tile),"Retro gate streamed"):return
	for child in w.chunks[tile].root.get_children():
		if child is MultiMeshInstance3D and child.name.begins_with("Road34_") and child.is_visible_in_tree():
			if not ok(child.multimesh.visible_instance_count==0,"no extra roadside foliage in Retro"):return
	gate_tiles.append(id)

func frame_inside():
	var cargo=g.saga.witness.Manifest
	var loaded:bool=cargo.in_room(l) and cargo.stage(g.saga)==15
	var p:Vector2=l._pos()
	var before:Vector2
	if loaded:before=g.xz(l.sites[cargo.SITES[3]].node.get_node("Load").global_position)
	super()
	if not loaded or cargo.stage(g.saga)!=15:return
	var load_node=l.sites[cargo.SITES[3]].node.get_node("Load")
	var at:Vector2=g.xz(load_node.global_position)
	if not ok(load_node.is_visible_in_tree() and at.distance_to(l._pos())<1.05 and l.valid(at,.24),"load stays beside the hero"):return
	if not ok(before.distance_to(at)<.49 and l.clear_path(before,at,.24),"cart cannot skip a corner "+str([local_steps,before,at])):return
	jump156=maxf(jump156,before.distance_to(at))
	carried156+=p.distance_to(l._pos())

func take(_label:String):pass

func plans156():
	var zone=preload("res://journey/locations.gd").new()
	zone.g={"saga":preload("res://saga/saga.gd").new()}
	zone.active=true
	zone.kind="dungeon"
	zone.region=3
	var old=zone.g.saga.witness.Sediment
	var cargo=zone.g.saga.witness.Manifest
	for j in FloorPlan.LAYOUTS+1:
		zone.data=FloorPlan.new(3,0,j).result
		zone.nav.setup(zone.data)
		zone.nav.walls.append(zone.data.gate)
		for previous in 2:
			zone.sites.clear()
			for site in zone.data.sites:zone.sites[site.key]=site
			zone.sites.draft={"pos":preload("res://delves/chamber.gd").new()._threshold(zone)}
			if previous:
				var existing:Array=old.positions(zone)
				if not ok(existing.size()==3,"earlier scales"):return
				for i in 3:zone.sites[old.SITES[i]]={"pos":existing[i]}
			var points:Array=cargo.positions(zone)
			if not ok(points.size()==4,"four stations on layout "+str([j,previous])):return
			for i in 4:
				var p:Vector2=points[i]
				if not ok(zone.valid(p,.83) and not zone.nav.plan(zone.data.start,p).is_empty(),"reachable "+cargo.SITES[i]):return
				for trap in zone.data.traps:
					if not ok(p.distance_to(trap)>1.89,"outside traps"):return
				for k in zone.sites:
					if not ok(p.distance_to(zone.sites[k].pos)>1.89,"outside "+k):return
				for prev in i:
					if not ok(p.distance_to(points[prev])>2.82 and not zone.nav.plan(p,points[prev]).is_empty(),"separate, connected stations"):return
				anchors156+=1
	print("MANIFEST156 reachable stations ",anchors156)

func here156()->bool:
	return l.active and l.kind=="dungeon" and l.region==3 and l.level==0

func picture156(label:String):
	if capture_dir.is_empty() or DisplayServer.get_name()=="headless" or not failed.is_empty():return
	g.update_camera(1.)
	g.hud.queue_redraw()
	root.disable_3d=false
	for i in 2:
		await process_frame
		await RenderingServer.frame_post_draw
	var picture:=root.get_texture().get_image()
	ok(picture.save_webp(capture_dir.path_join(label+".webp"),false,.93)==OK,"capture "+label)
	root.disable_3d=true
	snapshots+=1

func transfer156():
	if not failed.is_empty():return
	var spot:Vector2=l._pos()
	var work:Dictionary=g.saga.witness.progress.duplicate()
	var ledger:Dictionary=g.saga.witness.history.duplicate(true)
	var silver:int=g.town.data.silver
	var step:int=g.saga.current()
	var awarded:int=g.saga.paid
	var prior:int=g.saga.deeds[155]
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
	if not ok(here156() and l.target.is_empty() and l.trail.is_empty() and spot.distance_to(l._pos())<.51 and l.saga_site()==route,"resume in the same hall"):return
	if work.get(624)==15:
		var load_node=l.sites[g.saga.witness.Manifest.SITES[3]].node.get_node("Load")
		if not ok(load_node.is_visible_in_tree() and g.xz(load_node.global_position).distance_to(spot)<1.05,"resume beside the cargo"):return
	ok(g.saga.witness.progress==work,"saved manifest "+str([work,g.saga.witness.progress]))
	ok(g.saga.witness.history==ledger,"saved history "+str([ledger,g.saga.witness.history]))
	ok(g.saga.current()==step and g.saga.deeds.get(155)==prior and g.saga.paid==awarded and g.town.data.silver==silver,"saved decision, step and payment")

func orders156(side:int):
	if not failed.is_empty():return
	var keys:Array=g.saga.witness.Manifest.SITES
	var result:String=g.saga.witness.Manifest.AFTER[side]
	if not ok(l.sites.has_all(g.saga.witness.Sediment.SITES)==bool(side),"optional earlier evidence"):return
	var prefix:="manifest156-%d-"%side
	if not ok(here156() and l.sites.has_all(keys) and not g.saga.ready() and not l.done("chest"),"arrive before any work"):return
	for k in keys:
		var point:Vector2=l.sites[k].pos
		if not ok(l.valid(point,.45) and not l.nav.plan(l.data.start,point).is_empty(),"route to "+k):return
	await use130(keys[0])
	if not ok(not g.saga.ready() and not g.saga.witness.progress.has(624),"seal refuses unchecked cargo"):return
	await use130(keys[1+side])
	if not ok(g.saga.witness.progress.get(624)==1+side and l.saga_site()==keys[2-side] and not g.saga.ready(),"first inspected crate"):return
	await picture156(prefix+"first")
	if side:
		await crossing_inside("chest")
		if not ok(l.done("chest") and g.saga.witness.progress.get(624)==2 and not g.saga.ready() and g.saga.paid==156,"regular chest does not replace manifest"):return
	await transfer156()
	if not failed.is_empty():return
	await use130(keys[2-side])
	if not ok(l.saga_site()==keys[0] and not g.saga.ready(),"either order leads to the seal"):return
	await use130(keys[0])
	if not ok(l.saga_site()==keys[3] and not g.saga.ready(),"signed manifest requires a cart"):return
	await use130(keys[3])
	if side:
		await use130(keys[3])
		if not ok(g.saga.witness.progress.get(624)==7 and not g.saga.ready(),"leave the cargo without losing the seal"):return
		await use130(keys[3])
	await picture156(prefix+"loaded")
	await transfer156()
	if not failed.is_empty():return
	if not ok(g.saga.witness.progress.get(624)==15 and not g.saga.ready() and not g.saga.witness.history.has(624),"loading alone never pays"):return
	carried156=0.
	jump156=0.
	await use130(keys[1+side])
	if not failed.is_empty():return
	if not ok(carried156>1. and not l.sites[keys[3]].node.get_node("Load").visible,"travel with cargo and unload"):return
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(624)==[3,"dungeon",side] and not g.saga.witness.progress.has(624),"actual delivery decides destination"):return
	if not ok(g.saga.encounter()[0]=="read" and l.done("chest")==bool(side),"independent chest and no extra ordeal"):return
	var coins:int=g.town.data.silver
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.awarded and g.saga.paid==157 and g.town.data.silver==coins+g.saga.silver(156),"one payment"):return
	var spot:Vector2=l._pos()
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	if not ok(here156() and l._pos().distance_to(spot)<.2 and g.saga.current()==157 and not g.saga.ready() and g.saga.promise(157)==side and g.saga.echo(157).contains(result),"consequence without teleport"):return
	await crossing_inside("exit")
	if not ok(w.active and not l.active and w.travel_target==null,"manual exit to the road"):return
	await road(w.center(3)+l.DEPTH+Vector2(5,0),"leave the arch")
	await road(w.center(3)+l.DEPTH,"return to the manifest","depth3")
	await transfer156()
	if not failed.is_empty():return
	if not ok(here156() and l.sites.has_all(keys) and g.saga.witness.history.get(624)==[3,"dungeon",side],"revisit after reward"):return
	var paid_now:int=g.town.data.silver
	await use130(keys[2-side])
	await picture156(prefix+"return")
	if not ok(g.notice==g.saga.witness.Manifest.RETURN_NOTE[side] and g.notice.length()<46 and g.saga.current()==157 and not g.saga.ready() and g.town.data.silver==paid_now and g.saga.echo(157).contains(result),"cannot change or collect twice"):return
	var models:=[]
	for i in [1,2]:models.append(hash(l.sites[keys[i]].node.mesh.get_faces()))
	outcomes156.append(models)
	print("MANIFEST156 ",side," ",g.saga.echo(157)," reloads ",reloads," carried ",carried156," max step ",jump156)

func go():
	root.disable_3d=true
	root.size=Vector2i(915,412)
	plans156()
	scene=load("res://world.tscn")
	for side in 2:
		if not failed.is_empty():break
		retro156=bool(side)
		save="user://manifest156_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		if not failed.is_empty():break
		for n in 156:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.witness.history[600]=[20,"dungeon",side]
		g.saga.witness.history[612]=[2,"city",side]
		g.saga.witness.history[616]=[3,"city",side]
		if side:g.saga.witness.history[617]=[3,"dungeon",1-side]
		g.saga.witness.history[620]=[3,"city",side]
		g.saga.witness.history[621]=[3,"city",1-side]
		g.saga.deeds[155]=side
		g.saga.paid=156
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(3)+Vector2(9,10))
		var origin:Vector2=w.pos()
		await menu_action("guide_saga")
		for cmd in ["saga_play","saga_close"]:await press(cmd)
		if not ok(w.active and w.pos()==origin and w.travel_target==null and l.saga_world_point()==w.center(3)+l.DEPTH,"stay on the trail until the player moves"):break
		await road(w.center(3)+l.DEPTH,"Lost City stair","depth3")
		await orders156(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	if failed.is_empty():
		ok(reloads==6 and physical>0 and local_steps>0,"two independent routes")
		for i in 2:ok(outcomes156[0][i]!=outcomes156[1][i],"different aftermath on each crate")
	print("MANIFEST156 ",count," checks ",length_m," m ",local_steps," steps ",reloads," DR34 ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
