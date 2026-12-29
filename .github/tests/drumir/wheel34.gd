extends "world34.gd"

const Wheel=preload("res://bank34/wheel34.gd")
var frames:=0
var taps:=0
var tested:=0
var event
var views:=OS.get_environment("WHEEL34_SHOTS")

func hit(cmd:String):
	if not failures.is_empty():return
	await press("wheel34_"+cmd)
	taps+=1

func picture(name:String):
	if views.is_empty() or DisplayServer.get_name()=="headless":return
	root.disable_3d=false
	g.update_camera(1.)
	g.hud.queue_redraw()
	for tick_id in 2:
		await process_frame
		await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	verify(img.save_webp(views.path_join(name+".webp"),false,.935)==OK,"capture "+name)
	root.disable_3d=true
	frames+=1

func advance(n:int):
	for i in n:
		if g.page!="":break
		var p:Vector2=w.pos()
		g.step(DT)
		steps+=1
		verify(p.distance_to(w.pos())<.52,"no warp")

func go(key:String,target:Vector2):
	await hit(key)
	advance(260)
	verify(w.pos().distance_to(target)<1.43,key+" approach "+str(w.pos()))

func code_check():
	var cfg:=ConfigFile.new()
	verify(cfg.load(path)==OK,"saved")
	var codec:=Transfer.new()
	var copy:=codec.decode(codec.encode(cfg))
	verify(copy!=null,"export round trip")
	if copy==null:return
	var read:=Wheel.new()
	read.read_save(copy)
	for key in ["stage","outcome","paid","prep","helper","water","timed","turns","holes","fire","boat","nicked"]:
		verify(event.get(key)==read.get(key),"export "+key)

func begin(id:int,job:int):
	path="user://wheel34_%d_%d.cfg"%[id,Time.get_ticks_usec()]
	await start()
	for key in ["class"+str(job),"next","next","enter"]:await press(key)
	g.muted=true
	g.display16.adaptive=false
	g.quality=3
	g.tune_rendering()
	await enter_trail(0)
	await press("meet")
	tick(390)
	await press("accept")
	fight(0)
	if g.page!="perks":
		verify(false,"first fight "+str(job))
		return
	await press("gift0")
	event=g.wheel34
	verify(event.present(g) and event.stage==Wheel.WAIT and g.build.job==job,"fresh per hero")
	g.command("wheel34_crank")
	verify(event.turns==0,"no remote action")
	for i in 260:
		if event._close(g,Wheel.START,2.16) or g.page!="":break
		var p:Vector2=w.pos()
		g.update_camera(DT)
		drive(g.direction_to(p,Wheel.START))
		if g.hp<g.max_hp*.43:skill(4)
		g.step(DT)
	drive(Vector2.ZERO)
	verify(event._close(g,Wheel.START,2.3),"reach miller "+str(w.pos()))
	await hit("begin")
	verify(event.stage==Wheel.INTRO and event.art.cask.name==Wheel.BARREL,"unique incident")
	advance(97)
	await picture("%d-threat"%id)
	await hit("next")
	for detail in [1,0,2,3]:
		g.quality=detail
		g.tune_rendering()
		verify(event.art.low.visible==(detail<2) and event.art.wheel.drive==0.,"stopped across profiles")
	verify(event.stage==Wheel.PLAN and event.left==Wheel.LIMIT,"no time spent in scene")

func incident(id:int,job:int):
	await begin(id,job)
	if not failures.is_empty():return
	if id==3:
		await hit("wedge")
		await hit("stud")
		verify(event.holes==1,"misalignment cannot solve")
		await hit("notch")
		await hit("stud")
		verify(event.prep==1,"stopper")
	await hit("race" if id==4 else "free")
	var balance:int=g.town.data.silver
	var witness:int=g.trail.ford.guard
	await press("pause")
	var remain:float=event.left
	advance(80)
	verify(event.left==remain,"paused")
	await press("resume")
	await picture("%d-control"%id)
	match id:
		1:
			await go("bucket",Wheel.KEG)
			await hit("water")
			await go("fire",Wheel.FUSE)
			await hit("wet")
		2:
			await go("winch",Wheel.WINCH)
			for n in 3:await hit("crank")
		3:
			advance(2300)
			verify(event.outcome==0,"untimed mode")
			await go("fire",Wheel.FUSE)
			await hit("cut")
			code_check()
			await finish()
			await start()
			await press("continue")
			event=g.wheel34
			verify(event.nicked and event.prep==1 and event.active(g),"resume halfway")
			verify(w.pos().distance_to(Wheel.FUSE)<.18,"same board after reload")
			await hit("cut")
			await go("winch",Wheel.WINCH)
			for n in 3:await hit("crank")
		4:advance(2161)
	verify(event.outcome==id and event.paid and g.trail.ford.guard==witness,"result "+str(id))
	var coins:int=g.town.data.silver
	verify(coins-balance==[0,13,16,29,0][id],"reward")
	await hit_if_forbidden()
	code_check()
	await press("pause")
	await press("home")
	verify(g.in_city and event.art==null and g.town.data.silver==coins,"unloaded")
	await enter_trail(1)
	verify(event.art.setpiece.name==["","SashAtPost","RepairCrew","RopeWalk","Detour"][id],"visible return")
	verify(event.art.board.get_shader_parameter("breach34")==(id in [2,4]),"breach")
	verify(event.paid and event.outcome==id and g.town.data.silver==coins,"no duplicate reward")
	if event.art.upper:
		verify(event.art.upper.get_shader_parameter("breach34")==(id in [2,4]),"detail breach")
	verify(event.lodging(0)==[0,-1,1,-1,2][id] and event.lodging(4)==0,"lodging")
	verify(not event.testimony(g).is_empty(),"local witness")
	await picture("%d-return"%id)
	if id==4:
		# Leave the hero exposed to the real garrison after the detour.
		for i in 320:
			if g.page!="" or w.pos().y<.8:break
			drive(g.direction_to(w.pos(),Vector2(0,0)))
			g.step(DT)
		drive(Vector2.ZERO)
		advance(4600)
		verify(g.page=="dead","garrison reached hero "+g.page)
		if g.page=="dead":
			await press("retry")
			verify(event.art!=null and event.outcome==id and event.paid and g.town.data.silver==coins,"retry and reward")
	verify(g.clear_path(Vector2(0,5),Vector2(0,-5),.345),"main path remains")
	await press("pause")
	await press("home")
	await press("quarter")
	verify(g.locals.sites.has("citizen34") and g.locals.sites.has("citizen2"),"resident and new witness")
	if g.locals.sites.has("citizen34"):
		verify(g.locals.sites.citizen34.say==event.testimony(g),"witness statement")
	print("WHEEL34 result ",id," job ",job," coins ",coins," at ",w.pos())
	tested+=1
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func hit_if_forbidden():
	var silver:int=g.town.data.silver
	for k in ["begin","crank","cut","quit"]:g.command("wheel34_"+k)
	verify(g.town.data.silver==silver,"idempotence")
	await process_frame

func run():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	for id in [1,2,3,4]:
		await incident(id,[0,0,2,1,0][id])
		if not failures.is_empty():break
	verify(tested==4,"four outcomes")
	if not views.is_empty() and DisplayServer.get_name()!="headless":verify(frames==12,"requested captures")
	print("WHEEL34 ",checks," checks ",steps," steps ",taps," taps ",frames," captures failures ",failures)
	quit(int(not failures.is_empty()))
