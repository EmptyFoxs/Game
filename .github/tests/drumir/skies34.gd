extends "world34.gd"

# Inspection points use the same outdoor approaches as roads34. They are
# not a traversal test. The climate and daylight clocks are independent.
const ENTRY:=[15.,-18.,-17.,-17.,16.,17.,0.,-18.,-17.,17.,18.,17.]
var shots:=0
var outdoor:Environment

func observe(i:int,h:int):
	g.watch.elapsed=(h*20.-192.)-w.travel_time
	w.climate._forecast(0.,true)
	w.climate._follow()
	verify(absf(g.watch.hour()-float(h))<.01,"sun time")
	verify(w.climate._game==g and g.camera.environment==outdoor,"live outdoor environment")
	verify(g.sun.light_energy<=1. and g.sun.light_energy>.10,"exposure range")
	var label:="%02d-hour%02d"%[i,h]
	shots+=1
	if DisplayServer.get_name()=="headless" or OS.get_environment("WORLD34_SHOTS").is_empty():return
	await capture(label)
	print("SKIES34 ",label," ",JSON.stringify({
		"biome":i,"hour":h,"rain":w.climate._rain,"snow":w.climate._snow,
		"calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		"primitives":Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
		"memory":Performance.get_monitor(Performance.MEMORY_STATIC)}))

func run():
	root.disable_3d=true
	path="user://skies34_%d.cfg"%Time.get_ticks_usec()
	await start()
	for cmd in ["class0","next","next","enter"]:await press(cmd)
	g.display16.adaptive=false
	g.display16.shadow_mode=2
	g.quality=3
	g.tune_rendering()
	var initial:Environment=g.camera.environment
	var sun:Basis=g.sun.basis
	var old:Node3D
	for i in 12:
		# Use local forecast. Marsh stays wet, glacial highland snows.
		w.travel_time=48.
		var approach:Vector2=w.center(i)+Vector2(-17. if i==6 else 0.,ENTRY[i])
		w.enter(approach)
		await process_frame
		await process_frame
		verify(w.biome(w.region(w.pos()))==i,"biome "+str(i))
		verify(not is_instance_valid(old),"previous weather released")
		outdoor=g.camera.environment
		old=w.climate._fall
		var lamps:Node3D=w.chunks[w.cell(w.pos())].root.get_node("LampGlow")
		await observe(i,12)
		var high:float=g.sun.light_energy
		var noon_glow:float=w.climate._light
		verify(lamps.visible==(w.climate._rain+.69*w.climate._snow>.04) and noon_glow<=.251,"daylight lamps only under cloud")
		await observe(i,18)
		await observe(i,0)
		verify(g.sun.light_energy<high*.55 and lamps.visible and w.climate._light>noon_glow+.97,"night "+str(i))
		verify(old.get_parent()==w.root and w.root.find_children("Weather","MultiMeshInstance3D",true,false).size()==1,"one weather field")
		if i==9:verify(w.climate._rain>.5,"marsh")
		if i==10:verify(not old.visible,"canyon")
		if i==11:verify(w.climate._snow>.48,"snow")
	g.spawn_stage(0,true)
	await process_frame
	verify(g.camera.environment==initial and sun.is_equal_approx(g.sun.basis) and not is_instance_valid(old),"city restored")
	verify(shots==36,"12 biomes by three daylight samples")
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("SKIES34 ",checks," checks ",shots," samples ",failures.size()," errors")
	quit(int(not failures.is_empty()))
