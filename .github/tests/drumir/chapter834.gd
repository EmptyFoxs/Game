extends "chapter734.gd"
var resolved8:=[]

func photo7(_label:String):
	await process_frame

func photo8(label:String):
	await super.photo7(label)

func walk8():
	var route8:int=t.choice(6)
	await entrance6(7)
	if failed:return
	var r=t.mines.room
	await scene5(r.BREATH)
	if failed:return
	var i:=1 if route8 else 2
	require(r.target==i and r.site(t).get_node("Breath").get_child_count()==3,"visible breath")
	await press5("cask0",r.BREATH)
	await press5("open",r.BREATH)
	if not require(t.evidence(7)==0 and r.note!="","false echo"):return
	await press5("cask"+str(i),r.BREATH)
	if not route8:await photo8("breath")
	await reboot()
	r=t.mines.room
	await scene5(r.BREATH)
	if not require(r.data.look==i and r.site(t).get_node("Trace"+str(i)).visible,"condensation saved"):return
	await press5("open",r.ROUTE)
	if failed:return
	if route8:
		await press5("stall",r.ROUTE)
		await press5("below",r.DIVE)
		await press5("node1",r.DIVE)
		await press5("node4",r.DIVE)
		await press5("node5",r.DIVE)
		if not require(r.data.at==0 and t.choice(7)<0,"no knife, safe return"):return
		await press5("node1",r.DIVE)
		await press5("node2",r.DIVE)
		require(r.data.air==3,"air pocket")
		await photo8("diver")
		await press5("node3",r.DIVE)
		await reboot()
		r=t.mines.room
		await scene5(r.DIVE)
		if not require(r.data.air==2 and r.data.at==3 and not r.site(t).get_node("Blade").visible,"knife saved"):return
		await press5("node5",r.END)
		if failed:return
		await photo8("scrap")
	else:
		await press5("below",r.DIVE)
		await press5("return",r.ROUTE)
		await press5("rails",r.SWITCH)
		await press5("push",r.SWITCH)
		if not require(r.data.cart==0 and r.note!="","must change switch"):return
		await press5("change",r.SWITCH)
		await press5("push",r.SWITCH)
		if not require(r.site(t).get_node("Point").rotation.y>.44 and r.site(t).get_node("Cart").position.x>.6,"cart on incline"):return
		await photo8("rails")
		await press5("stop",r.END)
		if failed:return
		await photo8("ledger")
	require(t.choice(7)==route8 and t.evidence(7)==1+route8,"document")
	await tap("mines34_finish")
	if not require(game.page=="trail_lock" and t.has_seal(),"seal preserved"):return
	if route8:
		await tap("lock_skip")
		await tap("lock_confirm")
	else:
		for cmd in t.lock.solution_commands():await tap(cmd)
	if not require(t.reward and game.page=="trail_reward","reward pending"):return
	await reboot()
	if game.page=="trail_map":await tap("mines34_finish")
	if not require(t.reward and game.page=="trail_reward" and t.skipped==bool(route8),"pending seal preserved"):return
	var p:Vector2=game.wild.pos()
	var silver:int=game.town.data.silver
	var net:int=t.silver_reward()
	var seals:int=t.solved
	await tap("trail_claim")
	game.command("trail_claim")
	require(t.index==8 and t.choice(7)==route8 and game.wild.pos().distance_to(p)<.19 and game.town.data.silver==silver+net and t.solved==seals+1-route8,"chapter 8 closed")
	await restart4()
	if failed:return
	for n in [4,5,6,7]:
		var item=game.wild.objs["passage"+str(n)]
		require(item.has("mine_trace34") and item.mine_trace34.is_visible_in_tree(),"four landmarks "+str(n))
	require(game.wild.objs["passage7"].mine_trace34.has_node("Scrap" if route8 else "Ledger"),"document stays")
	require(t.journal.introduction(t)[0]==t.Story.JOURNEYS[7].answers[route8][2],"chapter 9 remembers outcome")
	await hike(t.road.point())
	if failed:return
	if not require(t.road.marker()=="witness8" and t.road.near() and game.wild.region(game.wild.pos())==2,"fortress reached"):return
	await tap("world_use")
	if not require(game.page=="trail_map","watchman"):return
	resolved8.append(t.choice(7))

func start():
	root.disable_3d=true
	for i in [0,3]:
		branch=i
		job=floori(branch*.5)
		mask=0 if job==0 else 3
		answer=int(branch>=2)
		profile="user://qa_chapter834_"+str(branch)+".cfg"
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
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("CHAPTER834 ","FAIL" if failed else "PASS"," exports=",exports," touches=",buttons," walked=",snappedf(walked,.1)," road=",m5," arrived=",arrived," outcomes=",resolved8)
	quit(int(failed or arrived!=2 or resolved8!=[0,1]))
