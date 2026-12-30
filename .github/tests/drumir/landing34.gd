extends "wheel34.gd"

# Reach the incident from the first fight on a clean save. All movement
# during the rescue is by screen drag, without the optional approach keys.
var visited:=0
var distance:=0.

func check_overlay():
	g.update_camera(1.)
	for pt in [Wheel.FUSE,Wheel.KEG,Wheel.WINCH,Wheel.START]:
		var point:Vector2=g.camera.unproject_position(g.floor_pos(pt))
		verify(Rect2(25.,12.,g.hud.size.x-50.,g.hud.size.y-176.).has_point(point),"visible station "+str([pt,point,g.hud.size]))
	for id in g.hud.zones:
		if not id.begins_with("wheel34_"):continue
		var rect:Rect2=g.hud.zones[id]
		verify(rect.size.y>=76. and rect.position.x>268.,"button space "+str(rect))
		for key in g.hud.zones:
			if key!=id:verify(not rect.intersects(g.hud.zones[key]),"overlap "+key)

func steer(pt:Vector2):
	if not failures.is_empty():return
	g.update_camera(1.)
	for i in 320:
		var p:Vector2=w.pos()
		var d:=p.distance_to(pt)
		if d<.22:break
		drive(p.direction_to(pt)*clampf(d*1.75,.38,1.))
		if i==0:verify(g.hud.stick_id==3 and g.destination==null,"manual steering")
		g.step(DT)
		var moved:float=p.distance_to(w.pos())
		verify(moved<.22 and g.destination==null,"walk without shortcuts")
		distance+=moved
		steps+=1
	drive(Vector2.ZERO)
	advance(10)
	await process_frame
	await process_frame
	verify(pt.distance_to(w.pos())<.59 and g.hud.stick_id==-20,"steered "+str([pt,w.pos()]))
	if failures.is_empty():check_overlay()

func resume_station():
	var at:Vector2=w.pos()
	var teeth:int=event.turns
	var phase:int=event.stage
	drive(Vector2.RIGHT)
	g.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	verify(g.page=="pause" and g.hud.stick_id==-20 and g.move_dir.is_zero_approx(),"release on interruption")
	g.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	code_check()
	var cfg:=ConfigFile.new()
	verify(cfg.load(path)==OK,"real checkpoint")
	var codec=Transfer.new()
	var copy=codec.decode(codec.encode(cfg))
	if not verify_copy(copy,at):return
	await finish()
	await start()
	await press("continue")
	event=g.wheel34
	verify(w.pos().distance_to(at)<.002 and event.stage==phase and event.turns==teeth and g.muted,"resume same plank "+str([w.pos(),at]))
	verify(g.page=="" and g.move_dir.is_zero_approx() and not g.hud.held.size(),"no ghost touch")

func verify_copy(copy,at:Vector2)->bool:
	if copy==null:
		verify(false,"transfer loss")
		return false
	var state:=Wheel.new()
	state.read_save(copy)
	verify(state.station.distance_to(at)<.002,"DR34 same plank")
	copy.erase_section_key("story","wheel34_x")
	copy.erase_section_key("story","wheel34_z")
	state.read_save(copy)
	verify(state.station==Wheel.START and state.stage==event.stage,"previous build")
	copy.set_value("story","wheel34_x",32000)
	copy.set_value("story","wheel34_z",-23000)
	state.read_save(copy)
	verify(state.station==Wheel.START,"outside bridge")
	return true

func landing(job:int):
	await begin(10+job,job)
	if not failures.is_empty():return
	verify(event.art.miller.point34>.99 and event.art.refugee.point34>.99,"both signals")
	var coins:int=g.town.data.silver
	for key in ["wedge","notch","stud","free"]:await hit(key)
	await steer(Wheel.START)
	if not failures.is_empty():return
	await hit("quit")
	verify(event.leaving and not event.paid,"safe exit prompt")
	await hit("stay")
	if job==1:
		await steer(Wheel.KEG)
		await hit("water")
		await resume_station()
		verify(event.water and event.art.cask.visible and event.art.carried.visible,"kept water")
	if job==2:
		await steer(Wheel.FUSE)
		await hit("cut")
		verify(event.fire and not event.nicked,"paired blades")
	await steer(Wheel.WINCH)
	await hit("crank")
	if job==1:
		verify(event.turns==2 and not event.water and g.elements.pools.any(func(pool):return pool.kind=="ice" and pool.p==Wheel.WINCH),"ice brake")
	elif job==0:verify(event.turns==2,"shield stop")
	else:verify(event.turns==1,"no free turn")
	if job!=1:await resume_station()
	if not failures.is_empty():return
	await picture("pawl"+str(job))
	for n in 3-event.turns:await hit("crank")
	if job!=2:
		verify(event.boat and not event.fire,"skiff safe")
		await steer(Wheel.FUSE)
		await hit("cut")
		await hit("cut")
	verify(not event.timed and event.outcome==Wheel.BOTH and event.boat and event.fire and event.paid,"saved both")
	verify(g.town.data.silver==coins+29 and g.hud.stick_id==-20,"single payment")
	code_check()
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	visited+=1

func run():
	root.disable_3d=true
	views=OS.get_environment("TALES34_SHOTS")
	for i in 3:
		if DisplayServer.get_name()=="headless":root.size=[Vector2i(640,360),Vector2i(844,390),Vector2i(932,430)][i]
		await landing(i)
		if not failures.is_empty():break
	verify(visited==3 and distance>28.,"all classes")
	if not views.is_empty() and DisplayServer.get_name()!="headless":verify(frames==6,"three signals and three winch positions")
	print("LANDING34 ",visited," jobs, ",taps," actions, ",distance," m, ",checks," checks, failures ",failures)
	quit(int(not failures.is_empty()))
