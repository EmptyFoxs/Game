extends "wander28.gd"

# Evaluate the actual vertex rings independently of the motion clamp. The
# highest wake strip is at -0.059, the nearshore shelf is lower still.
const Ship=preload("res://mounts/ship.gd")
const AT=Vector2(-420,16)
const DT:=1./60.
var low:=INF
var lifted:=0
var strokes:=0

func sail(hull:int,tier:int):
	g.quality=tier
	g.display16.shadow_mode=2 if tier==0 else 0
	g.tune_rendering()
	g.stable.levels[3+hull]=1
	g.stable.ship=hull
	w.enter(AT)
	var sea=w.sea
	var boat=sea.vessel
	var edge:=PackedVector3Array()
	for side in [-1.,1.]:
		for i in 19:edge.append(boat._at(i/9.-1.,side,.51))
	var p:=AT
	var f:=Vector2.UP
	var hits:=0
	var sunny:=0.
	var gusts:=0.
	for j in 420:
		var moving:=j<318
		if j in [0,150]:
			g.watch.elapsed=48. if j==0 else 248.
			w.travel_time=0.
			w.climate._forecast(0.,true)
			var light:Vector3=sea.style.get_shader_parameter("sea_light")
			if j==0:sunny=light.x
			else:gusts=light.x
		w.travel_time+=DT
		w.climate._rain=1.
		if moving:
			f=f.rotated((.061 if j<176 else -.053) if j>50 else 0.)
			p+=f*.129
		g.state="run" if moving else "idle"
		g.hero.position=Vector3(p.x,0.,p.y)
		g.aim(g.hero,f)
		sea.update(g,p,true,DT)
		var pose:Transform3D=sea.boat.global_transform
		var inverse:Transform3D=sea.style.get_shader_parameter("to_boat")
		var min_y:=INF
		for v in edge:min_y=minf(min_y,(pose*v).y)
		low=minf(low,min_y)
		if min_y<-.0419:lifted+=1
		verify(min_y>-.05,"water reaches deck")
		verify((inverse*pose*edge[j%38]).distance_to(edge[j%38])<.0002,"contact follows tilt")
		verify(absf(sea.style.get_shader_parameter("thrust")-boat.force)<.0001,"bow wash tracks thrust")
		if j==317:hits=sea.spray.oars
		if j==342:verify(sea.wake.visible,"wake rolls on after braking")
	verify(hits>=2,"oar tips enter and leave the water")
	strokes+=hits
	verify(sunny>gusts and sea.wake.light==sea.spray.light and sea.wake.light==sea.style.get_shader_parameter("sea_light"),"shared daylight")
	verify(sea.wake.retro==(tier==0) and g.sun.shadow_enabled==(tier==0),"independent shadows and effects")
	verify(not sea.wake.visible and sea.spray.multimesh.visible_instance_count==0,"no permanent foam when stopped")
	verify(sea.vessel.force==0. and w.pos().distance_to(p)<.001 and w.sail(),"swell never displaces rider")
	# Exercise the largest possible tilt on each construction.
	for i in 260:
		f=f.rotated(.09 if i%108<54 else -.09)
		var t:Transform3D=boat.motion(DT,true,AT+f*5.,f,1.,i*.35,12.)
		var floor_y:=INF
		for v in edge:floor_y=minf(floor_y,(t*v).y)
		verify(floor_y>-.05,"exposed in gust")
		low=minf(low,floor_y)
		if floor_y<-.0419:lifted+=1

func run():
	path="user://tide28_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.draft.preset()
	g.command("enter")
	g.display16.adaptive=false
	for hull in 3:
		for tier in [0,3]:
			sail(hull,tier)
			await process_frame
			if not failures.is_empty():break
		if not failures.is_empty():break
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("TIDE28 ",checks," checks, lowest ",low," limited ",lifted," blade contacts ",strokes," failures ",failures.slice(0,4))
	quit(int(not failures.is_empty()))
