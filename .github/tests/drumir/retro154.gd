extends "sediment154.gd"

# Put the book aside midway and walk to the other post. Switching to the
# optional investigation cannot carry an unbroken strip around the wall.
const Field154=preload("res://saga/trail154.gd")

func retro154(mode:int)->bool:
	return g.quality==0 and g.detail_quality()==0 and not g.display16.adaptive and g.display16.shadow_mode==mode and g.display16.effective_shadows()==mode and g.sun.shadow_enabled==(mode!=0)

func press(key:String):
	if key=="settings16_back" and failed.is_empty():
		await super.press("quality")
		if not ok(retro154(2),"retain original shadows when changing quality"):return
		await super.press("shadows")
	await super.press(key)
	if key in ["resume","continue"] and failed.is_empty():
		ok(retro154(0),"Retro and no shadows after resume")

func inspect_gate(id:int):
	if not ok(retro154(0) and w.cell(w.pos())==w.data.CELLS[id],"Retro at hub"):return
	for child in w.chunks[w.cell(w.pos())].root.get_children():
		if child is MultiMeshInstance3D and child.name.begins_with("Road34_") and child.is_visible_in_tree():
			if not ok(child.multimesh.visible_instance_count==0,"no extra foliage"):return
	gate_tiles.append(id)

func stop154(i:int):
	await road(w.center(3)+Field154.OFFSETS[i],"trace "+str(i),Field154.SITES[i])

func switch154():
	var before:Vector2=w.pos()
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	ok(w.pos()==before and w.travel_target==null,"journal does not transport or steer")

func wash154(side:int):
	if not failed.is_empty():return
	var pans:=Sediment.SITES
	await use130(pans[side])
	var partial:=4 if side else 1
	await crossing_inside("exit")
	await switch154()
	if not ok(Field154.live(g.saga) and Sediment.stage(g.saga)==partial,"leave a sample downstairs"):return
	for i in [side,1-side,2+side]:await stop154(i)
	if not ok(Field154.stage(g.saga)==7+4*side,"stretch the strip"):return
	await switch154()
	await road(w.center(3)+l.DEPTH,"detour to the scales","depth3")
	if not ok(Field154.stage(g.saga)==3 and Sediment.stage(g.saga)==partial,"detour breaks the strip but keeps tracks and clay"):return
	await transfer154()
	var models:=[]
	for k in pans:models.append(hash(l.sites[k].node.mesh.get_faces()))
	var where:Vector2=l._pos()
	await press("pause")
	await press("settings16")
	for mode in [1,2,0]:
		await press("shadows")
		if not ok(retro154(mode),"independent shadows in the hall"):return
	await super.press("settings16_back")
	await press("resume")
	if not ok(l._pos()==where and Field154.stage(g.saga)==3 and Sediment.stage(g.saga)==partial,"settings preserve both investigations"):return
	await use130(pans[1-side])
	if not ok(Sediment.stage(g.saga)==5,"second pan after profile transfer"):return
	await crossing_inside("exit")
	await switch154()
	await stop154(3-side)
	if not ok(not g.saga.ready() and Field154.stage(g.saga)==11-4*side,"the other end starts a fresh strip"):return
	await stop154(2+side)
	if not ok(g.saga.ready() and g.saga.witness.history.get(616)==[3,"city",1-side] and Sediment.stage(g.saga)==5,"field result with two open samples"):return
	for cmd in ["saga_pick0","saga_next","saga_close"]:await press(cmd)
	if not ok(g.saga.current()==155 and not g.saga.witness.progress.has(617) and not g.saga.witness.history.has(617) and g.saga.paid==155,"unsigned partial samples give no verdict"):return
	models154.append(models)
	print("RETRO154 interrupted ",side," outcome ",1-side," shadows 0 1 2 0, paid ",g.saga.paid)
