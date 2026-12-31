extends "scent153.gd"

# Both scent trails start with the same touch controls as the base test.
# Keep Retro fixed as the player cycles shadows, including after a transfer.
func retro153(mode:int)->bool:
	return g.quality==0 and g.detail_quality()==0 and not g.display16.adaptive and g.display16.shadow_mode==mode and g.display16.effective_shadows()==mode and g.sun.shadow_enabled==(mode!=0)

func press(key:String):
	if key=="settings16_back" and failed.is_empty():
		await super.press("quality")
		if not ok(retro153(2),"Retro keeps the original high shadows"):return
		await super.press("shadows")
	await super.press(key)
	if key in ["resume","continue"] and failed.is_empty():
		ok(retro153(0),"Retro and no shadows on start or continue")

func frame_inside():
	super()
	if failed.is_empty():ok(retro153(0),"Retro and no shadows while moving through the moat")

func transfer153():
	await super()
	if not failed.is_empty():return
	var scent:=Scent.stage(g.saga)
	var here:Vector2=l._pos()
	await super.press("pause")
	await super.press("settings16")
	for mode in [1,2,0]:
		await super.press("shadows")
		if not ok(retro153(mode),"independent shadow setting "+str(mode)):return
		if mode:
			var split:=DirectionalLight3D.SHADOW_ORTHOGONAL if mode==1 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
			if not ok(g.sun.directional_shadow_mode==split,"directional light follows shadow mode"):return
	await super.press("settings16_back")
	await super.press("resume")
	if ok(retro153(0) and Scent.in_room(l) and l._pos()==here and Scent.stage(g.saga)==scent and g.page=="","settings leave the trail intact"):
		print("RETRO153 shadows 0-1-2-0 after transfer ",reloads," scent ",scent)

func inspect_gate(id:int):
	var tile:Vector2i=w.cell(w.pos())
	if not ok(tile==w.data.CELLS[id] and w.chunks.has(tile),"hub streamed"):return
	for child in w.chunks[tile].root.get_children():
		if child is MultiMeshInstance3D and child.name.begins_with("Road34_") and child.is_visible_in_tree():
			if not ok(child.multimesh.visible_instance_count==0,"no additional roadside layer in Retro"):return
	if ok(retro153(0),"Retro outdoors"):gate_tiles.append(id)
