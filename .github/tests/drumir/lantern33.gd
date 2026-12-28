extends "journeys23.gd"
# One fresh slot per route. Pass "job phase" to run each leg in a new
# Godot process sharing XDG_DATA_HOME. No quest state is written here.
const PATHS:=["plain","beam","collar"]
var profile:String
var mask:int
var answer:int
var evidence:int
var buttons:=0
var walked:=0.
var pass_id:=""
var found:=false
var captures:=OS.get_environment("LANTERN_SHOTS")

func require(ok:bool,what:String)->bool:
	if failed:return false
	if not ok:
		failed=true
		printerr("FAIL ",PATHS[job]," ",what," page=",game.page," kind=",t.kind," step=",t.step," screen=",v.screen," district=",v.row," task=",v.col," position=",game.hero.position," hp=",game.hp," notice=",game.notice)
	return ok

func tap(key:String):
	if failed:return
	var h=game.hud
	h.queue_redraw()
	await process_frame
	await process_frame
	if not require(key in h.zones,"missing "+key+" "+str(h.zones.keys())):return
	var z:Rect2=h.zones[key]
	if not require(Rect2(Vector2.ZERO,h.size).encloses(z),"bounds "+key):return
	buttons+=1
	for down in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.pressed=down
		e.position=z.get_center()
		e.index=1
		h._input(e)
	await process_frame

func shot(key:String):
	if captures=="" or failed or DisplayServer.get_name()=="headless":return
	game.hud.queue_redraw()
	await process_frame
	await process_frame
	for i in 3:RenderingServer.force_draw(false,DT)
	var img:=root.get_texture().get_image()
	require(img.save_webp(captures+"/"+PATHS[job]+"-"+key+".webp",false,.94)==OK,"save "+key)

func boot(fresh:bool):
	game=load("res://world.tscn").instantiate()
	game.save_path=profile
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.sound.set_enabled(false)
	t=game.trail
	v=t.voyage
	await process_frame
	if fresh:
		await tap("class"+str(job))
		await tap("next")
		await tap("next")
		await tap("enter")
	else:
		if not require(game.page=="title","cold start"):return
		await tap("continue")
	require(game.build.job==job and not v.classic,"class and campaign")

func advance(limit:int,stop_at_hub:=false):
	for i in limit:
		if failed or game.page!="":break
		if stop_at_hub and (game.in_city or game.wild.travel_target==null):break
		var p:Vector2=game.xz(game.hero.position)
		game.step(DT)
		if stop_at_hub and game.in_city:break
		var step:float=p.distance_to(game.xz(game.hero.position))
		if not require(step<.85,"walk without jumps"):return
		walked+=step
	game.update_camera(1.)

func prologue():
	if job==2:
		# Approach on foot from the gatehouse, opposite the usual shop side.
		game.town.visit("",Vector2(22.,0.))
		advance(270)
		require(game.hero.position.x>21.,"approach from gate")
	await tap("trail_map")
	await tap("trail_begin")
	advance(400)
	var s=game.town.hearing
	if not require(s.active and s.topic=="guard","walk to guard"):return
	var cam=s._old.cam
	var near=s._old.near
	var fov=s._old.fov
	for i in 36:game._process(DT)
	await shot("gate")
	require(s._axis.x>0. if job<2 else s._axis.x<0.,"opposite side")
	print("LENS ",PATHS[job]," ",root.size," hud=",game.hud.size," axis=",s._axis)
	if mask:
		await tap("hear33_lamp")
		for i in 40:game._process(DT)
		await shot("lamp")
		await tap("hear33_pipe")
		for i in 92:game._process(DT)
		require(s._last==7,"last knock")
	else:require(game.town.data.gate33==0,"no optional clue")
	await tap("trail_offer")
	require(not s.active and game.camera.transform==cam and game.camera.near==near and game.camera.fov==fov,"return to journal")
	await tap("trail_begin")
	require(game.in_city and t.road.agreed and game.town.data.gate33==mask,"accepted on site")

func hearing():
	var cues:={}
	for i in 950:
		if game.page!="trail_film23":break
		game._process(DT)
		if t.cinema.place in [0,1,2]:cues[t.cinema.place]=true
	if not require(cues.size()==3 and game.page=="trail_case","three original cues"):return
	require(t.voices._topic==("Звук в трубе" if mask else "Свидетель"),"first question")
	if mask:
		await shot("master")
		await tap("trail_voice_0_open_lamp")
		require(t.voices._line==v.doors.NOTE,"lead about the missing son")
		await shot("lead")
		await tap("trail_voice_0_lamp_open")
	if job==1:
		await tap("trail_voice_0_open_ask")
		await tap("trail_voice_0_ask_wrong")
		await tap("trail_voice_0_wrong_right")
		await tap("film23_replay")
		require(game.page=="trail_film23","replay")
		await tap("film23_skip")
		require(t.voices.phase=="right" and t.voices.clue==1,"replay keeps evidence")
	if job==2:await tap("trail_voice_0_open_trick")
	require(t.voices.clue==evidence,"optional proof")
	await shot("choice")
	await tap("trail_decide"+str(answer))
	require(t.choice(0)==answer and t.evidence(0)==evidence and t.kind==["craft","listen"][answer],"real fork")

func mine():
	var acts:=[]
	for frame in 13500:
		if failed or v.active:break
		if game.page=="trail_film23":
			await hearing()
			continue
		if not require(game.page=="" and game.hp>0,"mine blocked"):return
		if acts.size()<=t.step:
			acts.append(t.kind)
			print("MINE ",t.step," ",t.kind)
		game.attack_held=false
		game.move_dir=Vector2.ZERO
		if t.can_touch():
			await tap("trail_use")
			continue
		if game.alive_count()>0:combat()
		elif not t.done and not t.guided and t.may_walk():await tap("trail_go")
		game.step(DT)
		if frame%240==0:await process_frame
	require(v.active and acts==["rescue","meet",["craft","listen"][answer],"trace"],"four acts "+str(acts))

func reload_doors(expected:String):
	game.trail.speech.stop()
	game.queue_free()
	await process_frame
	await process_frame
	await boot(false)
	require(game.page==v.PAGE and v.screen=="lamp33" and v.reports[0]==15 and v.doors.line==expected,"return to "+expected)

func doors():
	var receipt:int=game.town.data.silver
	require(bool(mask) and v.row==4 and not found and v.doors.result==0,"lamp room")
	await shot("entry")
	game.command("voy_next")
	require(v.screen=="lamp33" and v.reports[0]==15,"stale continue")
	await tap("voy_left")
	await shot("left")
	game.command("voy_unbolt0")
	require(v.doors.result==0,"both voices required")
	await tap("voy_right")
	await shot("doors")
	if job==1:
		await tap("voy_unbolt1")
		require(v.doors.line=="empty" and v.doors.result==2 and game.town.data.silver==receipt,"false echo")
		await shot("echo")
		await reload_doors("empty")
		await tap("voy_right")
		await tap("voy_left")
	await tap("voy_unbolt"+str(answer))
	if not require(v.doors.line=="hand" and v.doors.result==1,"recognised the dent"):return
	var cfg:=ConfigFile.new()
	require(cfg.load(profile)==OK and cfg.get_value("chronicle","lamp33")==1,"saved before receipt")
	var transfer=game.profiles.transfer
	var copy=transfer.decode(transfer.encode(cfg))
	require(copy!=null and copy.get_value("chronicle","lamp33")==1,"DR28 rescued son")
	cfg.set_value("chronicle","lamp33",3)
	require(transfer.decode(transfer.encode(cfg))==null,"invalid lamp record")
	if job==2:await reload_doors("hand")
	found=true
	await shot("hand")
	await tap("voy_next")
	require(game.town.data.silver==receipt+2 and v.reports[0]==31,"single receipt")

func districts():
	var key:=""
	var since:=0
	var reports:=0
	var coins:int=game.town.data.silver
	for frame in 45000:
		if failed or not v.active:break
		var id:="%d:%d:%s"%[v.row,v.col,v.kind]
		if id!=key:
			key=id
			since=frame
			if v.col==0:print("DISTRICT ",v.row," ",v.kind," silver=",game.town.data.silver)
		if not require(frame-since<3600 and game.hp>0,"blocked at "+key):return
		if game.page==v.PAGE:
			match v.screen:
				"brief":await tap("voy_boon_2")
				"puzzle":await tap("voy_key_%d_%d"%[v.board.version,v.board.hint()])
				"report":
					reports+=1
					await tap("voy_next")
				"lamp33":await doors()
				"letter":await tap("voy_next")
				"crossing":await tap("voy_path_"+str(1+answer))
				_:require(false,"unexpected screen")
			continue
		if not require(game.page=="","district page"):return
		game.attack_held=false
		game.move_dir=Vector2.ZERO
		if v.can_use(game):
			await tap("voy_use")
			continue
		if game.alive_count()>0 and (v.kind!="stealth" or game.watch.alert()):combat()
		elif game.destination==null:game.command("voy_go")
		var pos:Vector2=game.xz(game.hero.position)
		game.step(DT)
		var d:float=pos.distance_to(game.xz(game.hero.position))
		if not require(d<1.5,"district jump"):return
		walked+=d
		if frame%300==0:await process_frame
	require(found==bool(mask) and v.complete(0) and reports==7 and game.town.data.silver==coins+14 and v.promises[0]==3+answer,"district receipts")

func road():
	if not require(t.road.agreed and game.in_city and game.town.data.gate33==mask,"saved conversation"):return
	await expedition()

func expedition():
	await tap("trail_map")
	await tap("trail_begin")
	advance(400)
	await tap("buy_leave")
	await tap("track16_open")
	await tap("track16_go")
	advance(1100)
	if not require(t.road.near() and game.page=="trail_map","walk to cave"):return
	var door:Vector2=game.wild.pos()
	await tap("trail_begin")
	if not require(t.active and t.index==0 and t.step==0,"start rescue"):return
	await mine()
	if failed:return
	await districts()
	if not require(game.page=="trail_lock","seal"):return
	if job==0:
		await tap("lock_skip")
		await tap("lock_confirm")
	else:
		for cmd in t.lock.solution_commands():await tap(cmd)
	if not require(game.page=="trail_reward","reward"):return
	var silver:int=game.town.data.silver
	await shot("reward")
	await tap("trail_claim")
	require(game.wild.active and door.distance_to(game.wild.pos())<.05,"same doorway")
	require(game.town.data.silver==silver+(7 if job==0 else 15) and t.index==1,"reward once")

func returning():
	if not require(game.wild.active and t.index==1 and v.complete(0) and t.choice(0)==answer and t.evidence(0)==evidence and game.town.data.gate33==mask,"saved reward"):return
	require(t.steps23()[0]==["weigh","knock"][answer],"next chapter")
	require(v.doors.result==int(bool(mask)),"saved lamp room")
	if mask:
		await tap("track16_open")
		await tap("track16_read")
		await shot("journal")
		await tap("trail_father33")
		require(game.wild.active and game.wild.travel_target==game.wild.center(0),"walk to the father")
	else:
		await tap("world_map")
		await tap("chart_hero")
		await tap("chart_walk")
	advance(950,true)
	if not game.in_city:await tap("world_use")
	if not require(game.in_city,"walk home"):return
	await shot("city")
	var city=game.town.root
	require(city.get_meta("returns23")[0]==answer and city.get_node_or_null("ShiftLights")!=null,"lights at gate")
	require(city.has_node("EighthLight")==bool(mask),"extra lamp only after rescue")
	if mask:
		await tap("trail_map")
		await tap("trail_father33")
	else:
		await tap("journal")
		await tap("go_guard")
	advance(420)
	var s=game.town.hearing
	if not require(game.page=="talk" and s.active==bool(mask),"heard son"):return
	if mask:
		require(s.topic==["nuts","second"][answer],"father response")
		require(game.town.data.gate33==3,"response not consumed on opening")
		if job==1:
			game.trail.speech.stop()
			game.queue_free()
			await process_frame
			await process_frame
			await boot(false)
			if not require(game.in_city and game.town.data.gate33==3,"interrupted father greeting"):return
			await tap("trail_map")
			await tap("trail_father33")
			advance(420)
			s=game.town.hearing
			require(s.active and s.topic=="nuts","recovered greeting")
		for i in 122:game._process(DT)
		await shot("father")
	if job==2 and mask:
		await tap("buy_leave")
		if not require(game.wild.active and game.town.data.gate33==7,"direct departure"):return
		await tap("site:v0_3")
		advance(420,true)
		if not game.in_city:await tap("world_use")
		if not require(game.in_city,"back through the gate"):return
	else:await tap("resume")
	require(game.town.data.gate33==(7 if mask else 0),"acknowledgement")
	await tap("journal")
	await tap("go_guard")
	advance(420)
	require(not s.active and game.page=="talk","no repeat")
	await tap("resume")
	await tap("trail_map")
	await tap("trail_back")
	await tap("world_open")
	require(game.wild.active and t.index==1 and t.choice(0)==answer,"open world after return")
	print("ENDING ",PATHS[job]," next=",t.steps23()[0]," gate=",game.town.data.gate33," clues=",t.evidence(0)," reports=",v.reports[0]," balance=",game.town.data.silver)

func start():
	var args:=OS.get_cmdline_user_args()
	if args.size()>0:job=int(args[0])
	if args.size()>1:pass_id=args[1]
	if job not in [0,1,2] or pass_id not in ["","start","road","home"]:
		quit(2)
		return
	mask=0 if job==0 else 3
	answer=1 if job==2 else 0
	evidence=job
	root.disable_3d=captures==""
	profile="user://qa_lantern33_"+PATHS[job]+".cfg"
	for leg in ["start","road","home"]:
		if pass_id!="" and pass_id!=leg:continue
		if leg=="start":DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
		await boot(leg=="start")
		if not failed:
			match leg:
				"start":await prologue()
				"road":await road()
				"home":await returning()
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		# Give the dummy audio driver time to release the last Ogg stream.
		OS.delay_msec(75)
		await process_frame
		if failed:break
	print("LANTERN33 ","FAIL" if failed else "PASS"," ",PATHS[job]," ",pass_id," touches=",buttons," walked=",snappedf(walked,.1))
	quit(int(failed))
