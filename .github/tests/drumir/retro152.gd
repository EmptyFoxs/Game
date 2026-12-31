extends "lower152.gd"

# Reuse both routes, including the escort and the real exit and re-entry.
# The fixture starts on the road. Change only the settings via the menu.
func retro_enabled()->bool:
	return g.quality==0 and g.detail_quality()==0 and g.display16.shadow_mode==0 and not g.sun.shadow_enabled

func press(key:String):
	if key=="settings16_back":
		await super.press("quality")
		await super.press("shadows")
	await super.press(key)
	if key in ["resume","continue"] and failed.is_empty():
		ok(retro_enabled(),"Retro and no shadows on start or continue")

func frame_inside():
	super()
	if failed.is_empty():ok(retro_enabled(),"Retro and no shadows in motion")

func inspect_gate(id:int):
	var tile:Vector2i=w.cell(w.pos())
	if not ok(tile==w.data.CELLS[id] and w.chunks.has(tile),"hub streamed"):return
	var visible:=0
	for child in w.chunks[tile].root.get_children():
		if child is MultiMeshInstance3D and child.name.begins_with("Road34_") and child.is_visible_in_tree():
			visible+=child.multimesh.visible_instance_count
	if ok(visible==0 and retro_enabled(),"no additional roadside layer in Retro"):gate_tiles.append(id)
