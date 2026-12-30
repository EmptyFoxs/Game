extends "slope139.gd"

const Garden=preload("res://saga/sprout147.gd")
var gardens:=[]
var outdoor_saves:=0

func take(label:String):
	if label.begins_with("memory-lun-garden-"):await super.take(label)

func garden_save():
	var before:=Garden.stage(g.saga)
	await restore128()
	outdoor_saves+=1
	ok(Garden.stage(g.saga)==before,"same irrigation and shield on reload")

func near_bed(job:int,outside:bool):
	# Approach with the touch stick, including a deliberate mistake on each
	# route. The rider must be able to reset a bad angle after a restart.
	var key:String=Garden.SITES[job]
	var sign_x:=1. if job==0 else -1.
	var destination:Vector2=w.objs[key].pos
	if job!=2:destination.x+=sign_x*(-1.49 if outside else 1.49)
	if job==1 and outside:
		await road(w.center(33)+Vector2(0.,15.),"west rock")
		await road(w.center(33)+Vector2(9.,15.),"east rock")
	var aim:=destination
	finger(true)
	for i in 650:
		if not failed.is_empty() or w.pos().distance_to(destination)<.18:break
		if i%16==0 or w.pos().distance_to(aim)<.48:aim=destination if w.clear(w.pos(),destination,.49) else bearing(destination)
		steer(aim,w.pos().distance_to(destination)<2.6)
		recover()
		advance()
		if i%36==0:await process_frame
	finger(false)
	for i in 8:advance()
	if not ok(w.focus==key and w.pos().distance_to(destination)<.67,"manual approach "+str([key,destination,w.focus,w.pos()])):return
	await press("world_use")

func follow_bed(job:int):
	if not failed.is_empty():return
	var key:String=Garden.SITES[job]
	var at:Vector2=l.saga_world_point()
	var before:=Garden.stage(g.saga)
	if not ok(Garden.guide(g.saga)==job and at.distance_to(w.objs[key].pos)<w.DIST,"the book indicates the right bed"):return
	await menu_action("guide_saga")
	await press("saga_go")
	if not ok(w.active and w.travel_target==at and w.auto_interact.is_empty(),"no automatic work"):return
	for i in 550:
		if not failed.is_empty() or w.travel_target==null:break
		var p:Vector2=w.pos()
		g.step(DELTA)
		g.update_camera(DELTA)
		var d:float=p.distance_to(w.pos())
		length_m+=d
		if not ok(d<.45 and w.data.land(w.pos()) and not w.sail() and w.active and g.page=="" and g.hp>0.,"continuous walk through the beds"):return
		if i%32==0:await process_frame
	for i in 8:advance()
	if not ok(w.focus==key and w.pos().distance_to(at)<.89 and Garden.stage(g.saga)==before,"manual watering "+str([w.pos(),at,w.focus])):return
	await press("world_use")

func bed_shape(job:int)->int:
	var plot=w.objs[Garden.SITES[job]]
	var mesh:Mesh=plot.node.get_node("AshGarden").mesh
	if not ok(mesh!=null and mesh.get_surface_count()==1,"plot mesh"):return 0
	ok(mesh.surface_get_array_index_len(0)<6500,"plot triangle budget")
	return hash(mesh.get_faces())

func tend147(side:int):
	var s=g.saga
	for key in Garden.SITES:
		if not ok(w.objs.has(key) and w.available(w.objs[key]) and w.valid(w.objs[key].pos,.55),"reachable "+key):return
		for old in s.witness.Tackle.SITES:
			if not ok(w.objs[key].pos.distance_to(w.objs[old].pos)>2.*w.DIST,"separate from siege equipment"):return
	g.emit_event("gather",33,"grass")
	g.emit_event("gather",33,"wood")
	if not ok(not s.ready() and s.count==0 and Garden.guide(s)==side,"ordinary gathering is not credit"):return
	await near_bed(2,false)
	if not ok(not s.ready() and Garden.stage(s)==0,"no overflow before both beds"):return
	await near_bed(side,true)
	if not ok(Garden.stage(s)==Garden.GLARE<<side,"wrong direction on first bed "+str([side,Garden.stage(s)])):return
	await garden_save()
	await follow_bed(side)
	if not ok(Garden.stage(g.saga)==1<<side,"correct the work on reload"):return
	await press("world_use")
	if not ok(not g.saga.ready() and Garden.stage(g.saga)==1<<side,"repeated tap cannot substitute second shoot"):return
	await garden_save()
	await follow_bed(1-side)
	if not ok(Garden.stage(g.saga)==Garden.BOTH and not g.saga.ready(),"both treatments complete, still free to choose"):return
	await press("world_use")
	if not ok(not g.saga.ready() and Garden.stage(g.saga)==Garden.BOTH,"no accidental double tap can commit to either outcome"):return
	await garden_save()
	await take("memory-lun-garden-ready-"+str(side))
	var before:=bed_shape(2)
	# Follow the advice from 146 on the first two steps. The player
	# deliberately chooses the other outcome on the last step.
	if not ok(Garden.guide(g.saga)==2*(1-side),"146 field decision is remembered"):return
	await near_bed(2*side,true)
	if not ok(g.saga.ready() and g.saga.witness.history.get(Garden.KEY)==[33,"city",side],"garden outcome"):return
	var pos147:Vector2=w.pos()
	var due:int=g.town.data.silver+g.saga.silver(147)
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	if not ok(g.saga.current()==148 and g.saga.paid==148 and g.town.data.silver==due and pos147.distance_to(w.pos())<.15,"one payment, no warp"):return
	await road(w.center(33)+l.DOOR,"gate","door33")
	await portable67()
	await venue("exit")
	if not ok(g.saga.echo(148)==Garden.AFTER[side] and not g.saga.witness.progress.has(Garden.KEY),"the physical result survives DR34"):return
	await near_bed(2,false)
	if not ok(g.notice==Garden.AFTER[side] and g.town.data.silver==due,"return to an altered site without extra credit"):return
	var after:=bed_shape(2)
	if not ok(after!=before,"seed rack or irrigated garden"):return
	gardens.append(after)
	await take("memory-lun-garden-return-"+str(side))

func start_garden(side:int,prefix:String):
	save="user://%s_%d_%d.cfg"%[prefix,side,Time.get_ticks_usec()]
	await launch()
	for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
	# Seed the preceding chapter only; every action from 147 starts on foot.
	for n in Garden.ID:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
	g.saga.paid=Garden.ID
	g.saga._prepare()
	g.saga.witness.history[g.saga.witness.Ladder.KEY]=[33,"city",side]
	g.saga.witness.history[g.saga.witness.Tackle.KEY]=[33,"city",1-side]
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await press("world_open")
	w.enter(w.center(Garden.REGION)+Vector2(0,19))
	await menu_action("guide_saga")
	await press("saga_play")
	await press("saga_close")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for n in 256:ok(Garden.valid(n)==(n in [0,1,2,3,4,6,8,9,12]),"valid garden save "+str(n))
	for side in 2:
		await start_garden(side,"sprout147")
		await tend147(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():ok(gardens.size()==2 and gardens[0]!=gardens[1],"distinct return geometry")
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"garden frames")
	print("SPROUT147 ",count," checks ",length_m," m ",outdoor_saves," outdoor reloads ",reloads," DR34 ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
