extends "hinter34.gd"

# Sweep all 36 districts with the same renderer-prefix and ground exclusions
# as hinter34. Keep the third, unrelated sample grid as a cross-check.
func _verify_totals():
	verify(full_count>=707 and field_count>=521 and total34>103000,"full dry, wet and roadless sample")
	verify(offgrid_count>88000 and offgrid_now==Vector3i.ZERO,"every exposed off-grid window has growth")
	verify(probe_count>88000 and left_now.x*4<left_then.x*3 and left_now.y<left_then.y and left_now.z<=left_then.z,"independent lattice")

func run():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://field45_%d.cfg"%Time.get_ticks_usec()
	await start()
	for key in ["class0","next","next","enter","world_open"]:await press(key)
	g.muted=true
	w.scenery.pasture.patches=probe
	w.scenery.pasture.recent.clear()
	g.display16.adaptive=false
	regions=range(36)
	caption="FIELD45"
	_sweep()
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("FIELD45 ",checks," checks ",failures.size()," failures")
	quit(int(not failures.is_empty()))
