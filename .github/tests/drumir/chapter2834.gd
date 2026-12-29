extends "chapter2734.gd"

var moments28:=0

func photo27(_label:String):
	await process_frame

func photo28(label:String):
	await super.photo27(label)
	moments28+=1

func crypt28():
	var path28:=int(bool(branch))
	var stay:int=t.house.lodging
	var owner:int=t.house.owner
	await entrance6(27)
	if failed:return
	var r=t.mines.room
	await scene5(r.REGISTER)
	await press5("read",r.REGISTER)
	# Make publication the opposite of the earlier lodging decision.
	await press5("public" if path28 else "private",r.TRACK)
	if not require(t.house.copy==2-path28 and t.house.lodging==stay and t.choice(27)<0,"address separate from lodging"):return
	var pos:Vector2=game.wild.pos()
	if path28:
		await press5("stones",r.RITE)
		if not require(t.road.marker()=="witness25" and game.wild.pos().distance_to(pos)>1.5,"to the slab"):return
		await press5("rune0",r.RITE)
		if not require(r.data.rite==0 and r.note!="","order matters"):return
		await press5("rune1",r.RITE)
		await press5("rune3",r.RITE)
		await reboot()
		r=t.mines.room
		await scene5(r.RITE)
		if not require(r.data.rite==10 and r.site(t).get_node("Petal3").visible,"two names remembered"):return
		await photo28("heather")
		await press5("rune0",r.RITE)
		await press5("rune2",r.BRONZE)
	else:
		await press5("elder",r.VAULT)
		if not require(t.road.marker()=="witness24" and game.wild.pos().distance_to(pos)>1.5,"to the crypt"):return
		await turn9([r.STUD,r.RELEASE])
		if not require(r.data.latch==0 and r.note!="","held by lower bolt"):return
		await turn9([r.HANDLE,r.HANDLE+Vector3.UP*.293],true)
		if not require(r.data.latch==0,"latch canceled"):return
		await turn9([r.HANDLE,r.HANDLE+Vector3.UP*.293])
		await reboot()
		r=t.mines.room
		await scene5(r.VAULT)
		if not require(r.data.latch==1 and r.site(t).get_node("Other").position.x<-.3,"keeper held other bolt"):return
		await photo28("vault")
		await turn9([r.STUD,r.RELEASE])
		await scene5(r.BRONZE)
	if not require(t.choice(27)<0 and t.house.copy==2-path28 and t.house.lodging==stay,"address intact at altar"):return
	await photo28("keeper" if path28 else "tongue")
	await press5("take",r.END)
	if not require(t.house.entries==255 and t.choice(27)==path28 and t.house.owner==owner,"old bronze separate"):return
	await photo28("public" if path28 else "private")
	var silver:int=game.town.data.silver
	var gross:int=t.silver_reward()
	var at:Vector2=game.wild.pos()
	await tap("mines34_finish")
	await tap("trail_claim")
	game.command("trail_claim")
	if not require(t.index==28 and t.mines.remember(t,27) and game.page=="" and game.town.data.silver==silver+gross and game.wild.pos().distance_to(at)<.2,"single claim"):return
	await restart4()
	if failed:return
	var trace=game.wild.objs["passage27"].mine_trace34
	if not require(trace.has_node("Open" if path28 else "Closed") and t.house.copy==2-path28 and t.house.lodging==stay and t.house.owner==owner and t.house.entries==255,"book on return"):return
	valley.append(t.choice(27))
	await hike(t.road.point())
	if failed:return
	if not require(t.road.marker()=="witness28" and t.road.near() and game.wild.region(game.wild.pos())==7,"frontier"):return
	game.save_game()
	await tap("world_use")
	require(game.page=="trail_map" and t.journal.introduction(t)[0]==t.Story.JOURNEYS[27].answers[t.choice(27)][2],"frontier handoff")

func start():
	root.disable_3d=true
	for i in [0,3]:
		branch=i
		job=floori(branch*.5)
		mask=0 if job==0 else 3
		answer=int(branch>=2)
		profile="user://qa_chapter2834_"+str(branch)+".cfg"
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
		if not failed:await door25()
		if not failed:await wheels26()
		if not failed:await rest27()
		if not failed:await crypt28()
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("CHAPTER2834 ","FAIL" if failed else "PASS"," exports=",exports," touches=",buttons," walked=",snappedf(walked,.1)," road=",m5," arrived=",arrived," outcomes=",resolved12," records=",cases," banks=",banks," families=",families," valley=",valley," frames=",moments28)
	quit(int(failed or moments28!=6 or cases.size()!=2 or arrived!=2 or resolved12!=[0,2,1] or banks.size()!=8 or outcomes20!=[[1,1],[3,2],[2,1]] or families.size()!=8 or deeds!=[[2,1],[1,0],[3,1]] or valley.size()!=8))
