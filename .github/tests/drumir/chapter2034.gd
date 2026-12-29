extends "chapter1934.gd"

var moments20:=0
var outcomes20:=[]

func photo19(_label:String):
	await process_frame

func photo20(label:String):
	await super.photo19(label)
	moments20+=1

func ending20(route:int,bell:int):
	if failed:return
	var r=t.mines.room
	var before:Array=t.letters.status.duplicate()
	await press5(["","parry","flag","hold"][route],r.PARRY+route-1)
	if failed:return
	await turn9([r._origin(0),r._target(0)],true)
	if not require(t.ford.route==0 and t.ford.bell==0 and r.data.bolts==0,"aborted at ford"):return
	await turn9([r._origin(0),r._origin(0)+Vector3.LEFT*.153])
	if not require(t.ford.route==0 and r.note!="" and r.data.bolts==0,"bad lift"):return
	if route==1:await photo20("parry")
	if route==2:await photo20("flag")
	await turn9([r._origin(0),r._target(0)])
	if route==3:
		await reboot()
		r=t.mines.room
		await scene5(r.HOLD)
		if not require(r.data.bolts==1 and t.ford.route==0,"root brace persisted"):return
		await photo20("roots")
		await turn9([r._origin(1),r._target(1)])
	await scene5(r.BELL)
	if not require(t.ford.guard==route and t.ford.bell==0 and t.choice(19)<0,"bell independent"):return
	await reboot()
	r=t.mines.room
	await scene5(r.BELL)
	if failed:return
	if route==1:await photo20("bell")
	await turn9([r._origin(bell),r._target(bell)],true)
	if not require(t.ford.guard==route and t.choice(19)<0 and t.ford.bell==0,"rope canceled"):return
	await turn9([r._origin(bell),r._target(bell)])
	await scene5(r.END)
	if not require(t.ford.bell==bell+1 and t.choice(19)==bell and t.ford.route==route,"pair resolved"):return
	if route!=1:await photo20("silent" if bell else "retreat")
	var old:Vector2=game.wild.pos()
	var coins:int=game.town.data.silver
	var gross:int=t.silver_reward()
	await tap("mines34_finish")
	await tap("trail_claim")
	game.command("trail_claim")
	if not require(t.index==20 and t.mines.remember(t,19) and game.page=="" and game.town.data.silver==coins+gross and game.wild.pos().distance_to(old)<.2,"single claim"):return
	await restart4()
	if failed:return
	var trace=game.wild.objs["passage19"].mine_trace34
	if not require(trace.has_node("Bell")==not bool(bell) and trace.has_node("White")==bool(route==2) and t.ford.guard==route and t.ford.bell==bell+1 and t.letters.status==before,"river outcome, Mira intact"):return
	if not require(t.road.marker()=="witness20" and t.road.unlocked(3),"road into next region"):return
	outcomes20.append([route,bell+1])

func orders20():
	var path20:=int(bool(branch))
	await entrance6(19)
	if failed:return
	var r=t.mines.room
	await scene5(r.ORDERS)
	if failed:return
	var real=r.site(t).get_node("Order0")
	var fake=r.site(t).get_node("Order1")
	if not require(real.voice28>0. and real.voice28<.2 and fake.voice28==0. and real.mood28!=fake.mood28,"whisper face"):return
	if not path20:await photo20("whisper")
	await press5("r",r.ORDERS)
	if not require(r.note!="" and t.ford.guard==0,"no blind choice"):return
	await press5("second",r.ORDERS)
	if not require(fake.voice28>.7 and real.voice28==0. and r.text(t,1)[0]==t.ford.COPY,"copy face"):return
	if not path20:await photo20("cry")
	await press5("proof",r.ORDERS)
	await reboot()
	r=t.mines.room
	await scene5(r.ORDERS)
	if not require(r.data.heard==7 and r.site(t).has_node("Witness" if path20 else "Boatman"),"recorded evidence"):return
	if path20:await photo20("orders")
	await press5("r" if path20 else "l",r.ORDERS)
	if not require(r.note!="" and t.ford.guard==0,"wrong voice"):return
	await press5("l" if path20 else "r",r.COUNTER)
	if not require(t.ford.knows_flag(t) and t.ford.proof(t),"proof opens white edge"):return
	if not path20:
		var original:=profile
		var cfg:=ConfigFile.new()
		profile="user://qa_spare_ford.cfg"
		if not require(cfg.load(original)==OK and cfg.save(profile)==OK,"copy before order"):return
		game.save_path=profile
		await ending20(1,0)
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
		await scene5(t.mines.room.COUNTER)
	await ending20(2 if path20 else 3,1-path20)
	if failed:return
	banks.append(t.choice(19))
	var goal:Vector2=t.road.point()
	print("FORD20 leaving ",game.wild.pos()," for ",goal)
	await hike(game.wild.pos().lerp(goal,.5))
	if failed:return
	await hike(goal)
	if failed:return
	if not require(game.wild.region(game.wild.pos())==5 and t.road.near(),"arrived at the deep forest"):return
	game.save_game()
	await tap("world_use")
	require(game.page=="trail_map" and t.journal.introduction(t)[0]==t.Story.JOURNEYS[19].answers[t.choice(19)][2],"ford carried into next act")

func start():
	root.disable_3d=true
	for i in [0,3]:
		branch=i
		job=floori(branch*.5)
		mask=0 if job==0 else 3
		answer=int(branch>=2)
		profile="user://qa_chapter2034_"+str(branch)+".cfg"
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
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("CHAPTER2034 ","FAIL" if failed else "PASS"," exports=",exports," touches=",buttons," walked=",snappedf(walked,.1)," road=",m5," arrived=",arrived," outcomes=",resolved12," records=",cases," banks=",banks," frames=",moments20)
	quit(int(failed or moments20!=9 or cases.size()!=2 or arrived!=2 or resolved12!=[0,2,1] or banks.size()!=8))
