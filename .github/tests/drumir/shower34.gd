extends "world34.gd"

# Walk onto the deck in the full game. Only the time of day and profile
# are fixtures. Publish pairs taken during the very same weather sample.
var mats:=[]
var snaps:=0
var climate

func expect(depth:float,label:String):
	for m in mats:
		var film=m.get_shader_parameter("rain34")
		verify(film is float and absf(film-depth)<.001,label+" "+m.shader.resource_path)

func hour34(time:float):
	g.watch.elapsed=time-w.travel_time
	climate._forecast(0.,true)
	climate._follow()

func sample34(label:String):
	snaps+=1
	if DisplayServer.get_name()=="headless" or OS.get_environment("WORLD34_SHOTS").is_empty():return
	await capture(label)

func weather34(location:String):
	hour34(528.)
	expect(0.,"clear")
	await sample34(location+"-day")
	hour34(1008.)
	verify(climate._rain>.98,"rain")
	expect(climate._wet,"soaked")
	# Isolate the material change from the sky colour and the rain.
	for mat in mats:mat.set_shader_parameter("rain34",0.)
	await sample34(location+"-before")
	for mat in mats:mat.set_shader_parameter("rain34",climate._wet)
	await sample34(location+"-after")
	g.watch.elapsed=528.-w.travel_time
	for i in 16:climate._forecast(.25,false)
	verify(climate._rain<.05 and climate._wet>.60,"shower has passed, surface still wet")
	expect(climate._wet,"drying")
	await sample34(location+"-drying")
	for i in 260:climate._forecast(.25,false)
	verify(climate._wet<.003,"surface dried")
	expect(climate._wet,"dry")
	hour34(648.)
	await sample34(location+"-dusk")
	hour34(248.)
	await sample34(location+"-night")
	hour34(528.)

func run():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://shower34_%d.cfg"%Time.get_ticks_usec()
	await start()
	for key in ["class0","next","next","enter"]:await press(key)
	g.muted=true
	g.display16.adaptive=false
	g.quality=3
	g.display16.shadow_mode=2
	g.tune_rendering()
	await enter_trail(0)
	await press("meet")
	tick(390)
	await press("accept")
	fight(0)
	if g.page=="perks":await press("gift0")
	verify(g.stage==1 and g.abbey.visible and not w.active,"crossing in campaign")
	climate=g.bridge28
	var ground:ShaderMaterial=g.abbey.get_node("GnollHill/Meadow").material_override
	verify(ground==g.abbey.get_node("GnollHill/HuntingGrounds").material_override,"same weather, both meadows")
	mats=[ground,g.display16.lighting.decor.finish,g.abbey.get_node("Relief24/Mill").material_override]
	await weather34("south")
	for point in Trail.WALK:
		for frame in 240:
			var p:Vector2=w.pos()
			if g.page!="" or g.hp<=0 or p.distance_to(point)<.4:break
			if frame%4==0:
				g.update_camera(DT*4.)
				drive(p.direction_to(point))
				if g.hp<g.max_hp*.56 and g.cooldown[4]<=0.:skill(4)
			g.step(DT)
			verify(p.distance_to(w.pos())<.52,"walk")
		if not verify_pos(point):break
		if absf(point.y)<1. and snaps==6:
			drive(Vector2.ZERO)
			await weather34("bridge")
			hour34(1008.)
			for q in [0,1,2,3]:
				for shadow in 3:
					g.quality=q
					g.display16.shadow_mode=shadow
					g.tune_rendering()
					expect(climate._wet if q else .0,"profile "+str(q))
					verify(g.sun.shadow_enabled==(shadow>0),"shadow "+str(shadow))
			hour34(528.)
	drive(Vector2.ZERO)
	if failures.is_empty():await weather34("camp")
	verify(snaps==18,"three locations")
	hour34(1008.)
	# Use the normal return to town. The props material is shared with the
	# city's stonework. There must be no residual wetness or weather owner.
	await press("pause")
	await press("home")
	verify(g.in_city and climate._game==null,"weather released")
	expect(0.,"cleared for town")
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("SHOWER34 ",checks," checks ",snaps," views ",failures.size()," errors")
	quit(int(not failures.is_empty()))

func verify_pos(p:Vector2)->bool:
	var reached:bool=g.page=="" and g.hp>0. and w.pos().distance_to(p)<.44
	verify(reached,"walking to "+str(p))
	return reached
