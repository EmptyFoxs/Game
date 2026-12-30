extends "fieldglass34.gd"

# Check the same mobile camera before and after adding ground-level cover.
# No mesh positions, lights, weather, simulation time or shadow settings change.
class StableGeometry extends Previous:
	func advance(draw:Dictionary,fill:Array,s,cover,special:Array,blocks:Array,bridges:Array)->Dictionary:
		var final:=super.advance(draw,fill,s,cover,special,blocks,bridges)
		before[s._world]=[final,fill.duplicate()]
		return final

func run():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://vergelitter34_%d.cfg"%Time.get_ticks_usec()
	await start()
	for key in ["class0","next","next","enter","world_open"]:await press(key)
	g.muted=true
	g.display16.adaptive=false
	probe=StableGeometry.new()
	regions=[1,4,7]
	extra_views=regions.duplicate()
	projection_gain=1.15
	caption="VERGELITTER34"
	stamp="verge-litter"
	soil_switch="verge_litter34"
	shape_budget()
	for id in regions:
		for q in [1,2,3]:old_mesh[id*4+q]=probe._bed(id,q)
	w.scenery.pasture.patches=probe
	w.scenery.pasture.recent.clear()
	lenses={}
	grade(1)
	for id in regions:
		var at:Vector2=await pick_field(id)
		verify(at.is_finite(),"walkable bed "+str(id))
		if not at.is_finite():break
		lenses[id]=at
		await _showcase(id)
	verify(pair_count==6 and field_metres>3.,"both pairs for each region")
	if not OS.get_environment("TALES34_SHOTS").is_empty() and DisplayServer.get_name()!="headless":
		verify(pictures==12,"twelve paired frames")
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print(caption," ",checks," checks ",pair_count," pairs ",field_metres," metres ",pictures," pictures ",failures)
	quit(int(not failures.is_empty()))
