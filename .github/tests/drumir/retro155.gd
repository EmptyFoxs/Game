extends "resume155.gd"

# Change shadow quality after the DR34 restore, without changing Retro or
# losing either the dropped net or the quiet approach to the occupied cage.
func retro155(mode:int)->bool:
	return g.quality==0 and g.detail_quality()==0 and not g.display16.adaptive and g.display16.shadow_mode==mode and g.display16.effective_shadows()==mode and g.sun.shadow_enabled==(mode!=0)

func press(key:String):
	if key=="settings16_back" and failed.is_empty():
		await super.press("quality")
		if not ok(retro155(2),"keep shadows when returning to Retro"):return
		await super.press("shadows")
	await super.press(key)
	if key in ["resume","continue"] and failed.is_empty():
		ok(retro155(0),"Retro with shadows off on resume")

func carry155(side:int):
	await super.carry155(side)
	if not failed.is_empty():return
	var stage:=Trap.stage(g.saga)
	var position:Vector2=w.pos()
	await super.press("pause")
	await super.press("settings16")
	for mode in [1,2,0]:
		await super.press("shadows")
		if not ok(retro155(mode),"independent shadows "+str(mode)):return
	await super.press("settings16_back")
	await super.press("resume")
	if ok(retro155(0) and w.active and w.pos()==position and Trap.stage(g.saga)==stage and g.page=="","settings leave the trap intact"):
		print("RETRO155 shadows 0-1-2-0 after transfer ",reloads," stage ",stage)

func inspect_gate(id:int):
	var tile:Vector2i=w.cell(w.pos())
	if not ok(tile==w.data.CELLS[id] and w.chunks.has(tile),"hub streamed"):return
	for child in w.chunks[tile].root.get_children():
		if child is MultiMeshInstance3D and child.name.begins_with("Road34_") and child.is_visible_in_tree():
			if not ok(child.multimesh.visible_instance_count==0,"no additional roadside layer in Retro"):return
	if ok(retro155(0),"Retro outdoors"):gate_tiles.append(id)
