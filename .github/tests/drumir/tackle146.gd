extends "slope139.gd"

const Rig=preload("res://saga/tackle146.gd")

func take(label:String):
	if label.begins_with("memory-lun-tackle-"):await super.take(label)

func guided146():
	var at:Vector2=l.saga_world_point()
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
		if not ok(d<.45 and w.data.land(w.pos()) and not w.sail() and w.active and g.page=="" and g.hp>0.,"continuous walking"):return
		if i%45==0:await process_frame
	if not ok(w.pos().distance_to(at)<.85 and w.focus==Rig.SITES[Rig.guide(g.saga)],"manual interaction "+str([w.pos(),at,w.focus])):return
	await press("world_use")

func job146(side:int):
	var s=g.saga
	for key in Rig.SITES:
		if not ok(w.objs.has(key) and w.available(w.objs[key]) and w.valid(w.objs[key].pos,.64),"reachable "+key):return
	g.emit_event("kill",33,"guard")
	if not ok(not s.ready() and Rig.guide(s)==side,"patrol cannot advance this lead"):return
	await guided146()
	if not ok(Rig.stage(s)==(Rig.FLAG if side==0 else Rig.LATCH),"the first device"):return
	if side==1:
		await press("world_use")
		if not ok(Rig.stage(s)==Rig.WOUND,"winch under tension"):return
	await save139()
	if not ok(Rig.stage(g.saga)==(Rig.FLAG if side==0 else Rig.WOUND),"physical state saved"):return
	await guided146()
	if not ok(g.saga.ready() and g.saga.witness.history.get(Rig.KEY)==[33,"city",side],"field result"):return
	await press("saga_watch" if side==0 else "saga_care")
	await press("saga_close")
	await save139()
	if not ok(g.saga.decision==1-side and g.saga.echo(147)==Rig.AFTER[side],"report independent of field result"):return
	await road(w.center(33)+l.DOOR,"gate","door33")
	await venue("exit")
	await road(w.objs[Rig.SITES[2]].pos,"sho ladder",Rig.SITES[2])
	if not ok(g.notice==Rig.AFTER[side],"device survived a real return"):return
	var mesh:Mesh=w.objs[Rig.SITES[2]].node.get_node("Tackle").mesh
	works139.append(hash(mesh.get_faces()))
	await take("memory-lun-tackle-"+str(side))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://tackle146_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Rig.ID:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Rig.ID
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(Rig.REGION)+Vector2(0,19))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_trace")
		await press("saga_close")
		await job146(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():ok(works139.size()==2 and works139[0]!=works139[1],"distinct after geometry")
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==2,"both devices captured")
	print("TACKLE146 ",count," checks ",length_m," m ",restores139," restores ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
