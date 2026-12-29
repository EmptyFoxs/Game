extends "chapter1134.gd"
var resolved12:=[]

func photo11(_label:String):
	await process_frame

func photo12(label:String):
	await super.photo11(label)

func send12(r,side:int):
	await turn9([r.handle(side),r.handle(side)+Vector3.UP*.46])
	await scene5(r.WOUNDED)

func parade12(result:int):
	if failed:return
	var r=t.mines.room
	if result==0:
		await press5("ditch",r.BANNER)
		await turn9([r.FIELD[0],r.FIELD[3]])
		if not require(r.note!="" and r.data.steps==0 and t.choice(11)<0,"no shortcut"):return
		await turn9([r.FIELD[0],r.FIELD[1]])
		if not require(r.data.post==1 and r.site(t).get_node("Shield1").rotation.y>1.,"ranks turn"):return
		await photo12("standard")
		await reboot()
		r=t.mines.room
		await scene5(r.BANNER)
		if not require(r.data.post==1 and r.site(t).get_node("Pennant").position.is_equal_approx(r.FIELD[1]),"saved flag"):return
		await turn9([r.FIELD[1],r.FIELD[2]])
		await turn9([r.FIELD[2],r.FIELD[3]])
	elif result==1:
		await press5("call",r.WOUNDED)
		if failed:return
		if r.data.left==0:await send12(r,0)
		await send12(r,0)
		if not require(r.data.left==1 and r.data.right==0 and r.note!="","off balance"):return
		await photo12("litter")
		await send12(r,1)
		await send12(r,1)
		await send12(r,0)
		if not require(is_zero_approx(r.site(t).get_node("Frame").rotation.z),"carried level"):return
		await press5("lift",r.FILM_END)
	else:
		await press5("call",r.RELEASE)
		if failed:return
		await turn9([r.SIGN,r.HAND])
		if not require(r.data.aim==1,"token given"):return
		await photo12("hands")
		await turn9([r.HAND,r.HAND+Vector3.UP*.687])
		await press5("out",r.FILM_END)
	await scene5(r.FILM_END)
	if not require(r.data.verdict==result and t.choice(11)<0,"outro before commit"):return
	await press5("next",r.FILM_END)
	await reboot()
	r=t.mines.room
	await scene5(r.FILM_END)
	if not require(r.data.cue==1 and r.data.verdict==result and r._take()==result+12,"three endings in dub23"):return
	await photo12(["ditch","stretcher","lights"][result])
	await press5("next",r.FILM_END)
	await press5("next",r.END)
	if failed:return
	if not require(t.living.ending(t)==result,"inherited watch"):return
	var spot:Vector2=game.wild.pos()
	var silver:int=game.town.data.silver
	var gross:int=t.silver_reward()
	await tap("mines34_finish")
	await tap("trail_claim")
	game.command("trail_claim")
	if not require(t.index==12 and t.mines.remember(t,11) and game.page=="" and game.town.data.silver==silver+gross and game.wild.pos().distance_to(spot)<.2,"single payout"):return
	await restart4()
	if failed:return
	var trace=game.wild.objs["passage11"].mine_trace34
	if not require(trace.has_node(r.TAKES[result]) and t.living.ending(t)==result and t.road.unlocked(2),"visible outcome and charter"):return
	resolved12.append(result)

func walk12():
	var primary:=2 if t.living.oath==1 else 1
	await entrance6(11)
	if failed:return
	var r=t.mines.room
	await scene5(r.MARK)
	if not require(t.road.marker()=="passage11" and t.road.point()==game.wild.center(2)+t.road.ENTRY[3],"ditch"):return
	await press5("hand",r.MARK)
	require(t.evidence(11)==0 and r.note!="","wrong order")
	await press5("cord" if primary==2 else "trick",r.CHOOSE)
	if not require(r.can_signal(t)==(primary==2) and t.evidence(11)==3-primary,"right to sound retreat"):return
	if primary==2:
		var original:=profile
		var cfg:=ConfigFile.new()
		profile="user://qa_spare_fortress.cfg"
		if not require(cfg.load(original)==OK and cfg.save(profile)==OK,"copy prior to order"):return
		game.save_path=profile
		await parade12(0)
		if failed:return
		game.queue_free()
		await process_frame
		await process_frame
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
		profile=original
		await boot(false)
		await tap("track16_open")
		await tap("track16_read" if t.road.near() else "track16_go")
		advance(1100)
		await scene5(t.mines.room.CHOOSE)
	await parade12(primary)
	if failed:return
	await hike(t.road.point())
	if failed:return
	if not require(t.road.marker()=="witness12" and t.road.near() and game.wild.region(game.wild.pos())==3,"lost city"):return
	game.save_game()
	await tap("world_use")
	require(game.page=="trail_map" and t.journal.introduction(t)[0]==t.Story.JOURNEYS[11].answers[t.choice(11)][2],"at throne room")

func start():
	root.disable_3d=true
	for i in [0,3]:
		branch=i
		job=floori(branch*.5)
		mask=0 if job==0 else 3
		answer=int(branch>=2)
		profile="user://qa_chapter1234_"+str(branch)+".cfg"
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
		if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390) if branch%2 else Vector2i(1280,720)
		await boot(true)
		await prologue()
		if not failed:await outside()
		previous=walked
		if not failed:await walk2()
		if not failed:await walk3()
		if not failed:await walk4()
		if not failed:await hill()
		if not failed:await walk5()
		if not failed:await walk6()
		if not failed:await walk7()
		if not failed:await walk8()
		if not failed:await walk9()
		if not failed:await walk10()
		if not failed:await walk11()
		if not failed:await walk12()
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("CHAPTER1234 ","FAIL" if failed else "PASS"," exports=",exports," touches=",buttons," walked=",snappedf(walked,.1)," road=",m5," arrived=",arrived," outcomes=",resolved12)
	quit(int(failed or arrived!=2 or resolved12!=[0,2,1]))
