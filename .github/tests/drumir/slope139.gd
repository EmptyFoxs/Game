extends "quiver137.gd"

const Bank139=preload("res://saga/slope139.gd")
var works139:=[]
var restores139:=0

func guide139():
	var at:Vector2=l.saga_world_point()
	await menu_action("guide_saga")
	await press("saga_go")
	if not ok(w.active and w.travel_target==at and w.auto_interact.is_empty(),"guide without automatic work"):return
	for i in 550:
		if not failed.is_empty() or w.travel_target==null:break
		var p:Vector2=w.pos()
		g.step(DELTA)
		g.update_camera(DELTA)
		var d:float=p.distance_to(w.pos())
		length_m+=d
		if not ok(d<.45 and w.data.land(w.pos()) and not w.sail() and w.active and g.page=="" and g.hp>0.,"continuous route on foot"):return
		if i%45==0:await process_frame
	if not ok(w.pos().distance_to(at)<.85,"walked to work site "+str([w.pos(),at])):return
	if not ok(w.focus==Bank139.SITES[Bank139.guide(g.saga)],"correct work site"):return
	await press("world_use")

func save139():
	await restore128()
	restores139+=1

func site139(id:int):
	var key:String=Bank139.SITES[id]
	await road(w.objs[key].pos,key,key)

func job139(side:int):
	if not ok(Bank139.guide(g.saga)==2*side,"the choice at the inn suggests a route"):return
	for key in Bank139.SITES:
		if not ok(w.objs.has(key) and w.available(w.objs[key]) and w.valid(w.objs[key].pos,.64),"reachable "+key):return
	g.emit_event("gather",18,"wood")
	if not ok(not g.saga.ready(),"ordinary harvest cannot change the road"):return
	if side==0:
		await site139(0)
		if not ok(Bank139.stage(g.saga)==Bank139.CARRY,"carrying timber"):return
		await guide139()
		if not ok(Bank139.stage(g.saga)==Bank139.LEFT,"near stake driven"):return
		await press("world_use")
		if not ok(not g.saga.ready(),"same side twice cannot brace the span"):return
		await save139()
		if not ok(Bank139.stage(g.saga)==Bank139.LEFT,"half-built deck saved"):return
		await guide139()
	else:
		await site139(1)
		if not ok(Bank139.stage(g.saga)==Bank139.EMPTY,"no flood before digging"):return
		await site139(2)
		if not ok(Bank139.stage(g.saga)==Bank139.DRAIN,"trench opened"):return
		await site139(1)
		if not ok(Bank139.stage(g.saga)==Bank139.FLOW,"sluice opened"):return
		await save139()
		if not ok(Bank139.stage(g.saga)==Bank139.FLOW,"saved current"):return
		await site139(2)
	if not ok(g.saga.ready() and g.saga.witness.history.get(Bank139.KEY)==[18,"city",side],"physical evidence"):return
	await press("saga_watch" if side==0 else "saga_care")
	await press("saga_close")
	await save139()
	if not ok(g.saga.decision==1-side and g.saga.echo(140)==Bank139.AFTER[side],"independent report and rescue"):return
	await road(w.center(18)+l.DOOR,"gate","door18")
	await venue("exit")
	await site139(2)
	if not ok(g.notice==Bank139.AFTER[side],"same bank after re-entry"):return
	var prop=w.objs[Bank139.SITES[2]]
	var mesh:Mesh=prop.node.get_node("BankWorks").mesh
	if not ok(mesh.get_surface_count()==1 and mesh.surface_get_array_index_len(0)<3000,"one surface for the result"):return
	works139.append(hash(mesh.get_faces()))
	await take("embankment-"+str(side))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://slope139_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in Bank139.ID:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=Bank139.ID
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(Bank139.REGION)+Vector2(0,19))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_trace")
		await press("saga_close")
		await job139(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():ok(works139.size()==2 and works139[0]!=works139[1],"distinct after geometry")
	print("SLOPE139 ",count," checks ",length_m," m ",restores139," restores ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
