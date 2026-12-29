extends "chapter2334.gd"

var moments24:=0
var deeds:=[]
func photo23(_label:String):
	await process_frame
func photo24(label:String):
	await super.photo23(label)
	moments24+=1

func deeds24(claim:int,choir:int):
	if failed:return
	var r=t.mines.room
	var wood:int=game.gear.stock(1)
	await turn9([r.token(0),r.ROOMS[1]],true)
	if not require(r.data.rita<0 and r.data.tim<0 and t.house.owner==0,"canceled zoning"):return
	await turn9([r.token(0),r.ROOMS[1]])
	await turn9([r.token(1),r.ROOMS[1]])
	await press5("claim",r.PLAN)
	if not require(r.note!="" and r.data.tim<0 and t.house.owner==0,"same room"):return
	await turn9([r.token(0),r.ROOMS[2 if claim==2 else 0]])
	await reboot()
	r=t.mines.room
	await scene5(r.PLAN)
	if not require(r.data.rita==(2 if claim==2 else 0) and r.data.tim<0,"first room restored"):return
	await turn9([r.token(1),r.ROOMS[[1,0,3][claim-1]]])
	if not require(r.owner()==claim and t.house.owner==0,"preview before claim"):return
	if claim==3 and wood<3:
		await press5("claim",r.PLAN)
		if not require(t.house.owner==0 and game.gear.stock(1)==wood,"lumber required"):return
		await press5("order",r.PLAN)
		await reboot()
		r=t.mines.room
		await scene5(r.PLAN)
		if not require(r.data.order==1 and game.gear.stock(1)==wood,"no free timber"):return
	await photo24("yard"+str(claim))
	var old:Vector2=game.wild.pos()
	await press5("claim",r.CHORUS)
	if not require(t.house.owner==claim and t.choice(23)<0 and t.road.marker()=="witness23" and game.wild.pos().distance_to(old)>1.5,"house before choir"):return
	var stock:int=wood-(3 if claim==3 and wood>=3 else 0)
	if not require(game.gear.stock(1)==stock and (claim!=3 or t.house.lumber==1),"exact lumber charge"):return
	await reboot()
	r=t.mines.room
	await scene5(r.CHORUS)
	if not require(t.house.owner==claim and t.choice(23)<0 and game.gear.stock(1)==stock,"signed before song"):return
	await press5("listen",r.CHORUS)
	await photo24("choir"+str(claim))
	await press5("pairs" if choir else "stay",r.END)
	if not require(t.house.owner==claim and t.choice(23)==choir and t.house.entries==15,"choir independent of ownership"):return
	await photo24("address"+str(claim))
	var silver:int=game.town.data.silver
	var gross:int=t.silver_reward()
	var at:Vector2=game.wild.pos()
	await tap("mines34_finish")
	await tap("trail_claim")
	game.command("trail_claim")
	if not require(t.index==24 and t.mines.remember(t,23) and game.page=="" and game.town.data.silver==silver+gross and game.wild.pos().distance_to(at)<.2,"single claim"):return
	await restart4()
	if failed:return
	var trace=game.wild.objs["passage23"].mine_trace34
	if not require(t.house.owner==claim and trace.has_node(["Stove","Bench","Annex"][claim-1]) and trace.has_node("Middle")==not bool(choir) and game.gear.stock(1)==stock,"owned address"):return
	deeds.append([claim,choir])

func house24():
	var path24:=int(bool(branch))
	await entrance6(23)
	if failed:return
	var r=t.mines.room
	await scene5(r.TERMS)
	await press5("tim",r.TERMS)
	await press5("plan",r.TERMS)
	if not require(r.note!="" and t.house.owner==0,"two consents"):return
	await press5("rita",r.TERMS)
	await press5("plan",r.PLAN)
	if not path24:
		var original:=profile
		var cfg:=ConfigFile.new()
		profile="user://qa_spare_hearth.cfg"
		if not require(cfg.load(original)==OK and cfg.save(profile)==OK,"copy before deed"):return
		game.save_path=profile
		await deeds24(2,1)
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
		await scene5(t.mines.room.PLAN)
	await deeds24(3 if path24 else 1,path24)
	if failed:return
	families.append(t.house.owner)
	await hike(t.road.point())
	if failed:return
	if not require(game.wild.region(game.wild.pos())==6 and t.road.marker()=="witness24" and t.road.near(),"reached next district"):return
	game.save_game()
	await tap("world_use")
	require(game.page=="trail_map" and t.journal.introduction(t)[0]==t.Story.JOURNEYS[23].answers[t.choice(23)][2],"guard carried forward")

func start():
	root.disable_3d=true
	for i in [0,3]:
		branch=i
		job=floori(branch*.5)
		mask=0 if job==0 else 3
		answer=int(branch>=2)
		profile="user://qa_chapter2434_"+str(branch)+".cfg"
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
		if not failed:await hearings()
		if not failed:await birch17()
		if not failed:await debt18()
		if not failed:await post19()
		if not failed:await orders20()
		if not failed:await ember21()
		if not failed:await candle22()
		if not failed:await turn23()
		if not failed:await house24()
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("CHAPTER2434 ","FAIL" if failed else "PASS"," exports=",exports," touches=",buttons," walked=",snappedf(walked,.1)," road=",m5," arrived=",arrived," outcomes=",resolved12," records=",cases," banks=",banks," families=",families," frames=",moments24)
	quit(int(failed or moments24!=9 or cases.size()!=2 or arrived!=2 or resolved12!=[0,2,1] or banks.size()!=8 or outcomes20!=[[1,1],[3,2],[2,1]] or families.size()!=8))
