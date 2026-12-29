extends "chapter2534.gd"

var moments26:=0

func photo25(_label:String):
	await process_frame

func photo26(label:String):
	await super.photo25(label)
	moments26+=1

func wheels26():
	var path26:=int(bool(branch))
	await entrance6(25)
	if failed:return
	var r=t.mines.room
	await scene5(r.CARAVAN)
	var bell:int=t.ford.bell
	await press5("road",r.CART)
	if not require(r.data.lane==1-path26 and r.data.lane==int(game.world26.profile(6).route),"cargo route"):return
	var path:Array=r.lane()
	await turn9([path[0],path[1]],true)
	if not require(r.data.axle==0 and not r.site(t).get_node("Ruts0").visible,"wheel cancellation"):return
	await turn9([path[0],path[1],path[2]])
	await press5("haul",r.CART)
	if not require(r.data.axle==2 and r.note!="","cannot skip delivery"):return
	await reboot()
	r=t.mines.room
	await scene5(r.CART)
	if not require(r.data.axle==2 and r.site(t).get_node("Cart").position==path[2] and r.site(t).get_node("Ruts1").visible,"cart restored"):return
	await photo26("planks" if path26 else "ruts")
	await turn9([path[2],path[3],path[4]])
	var at:Vector2=game.wild.pos()
	await press5("haul",r.STONE)
	if not require(t.road.marker()=="witness26" and at.distance_to(game.wild.pos())>1.5,"timber to altar"):return
	if path26:
		await press5("shore",r.BOAT)
		await press5("hull",r.BOAT)
		await press5("seal",r.BOAT)
		if not require(r.note!="" and t.choice(25)<0,"no unseen seal"):return
		await press5("palm",r.BOAT)
		await reboot()
		r=t.mines.room
		await scene5(r.BOAT)
		if not require(r.site(t).get_node("Signet").visible,"reflection"):return
		await photo26("signet")
		await press5("seal",r.END)
	else:
		await press5("rain",r.SHOWER)
		var deadline:=Time.get_ticks_msec()+14000
		while r.data.drops<8 and Time.get_ticks_msec()<deadline:await process_frame
		if not require(r.data.drops==8 and r.site(t).get_node("Return").visible and t.choice(25)<0,"automatic rain without input"):return
		await press5("manual",r.SHOWER)
		for i in 7:await press5("drop",r.SHOWER)
		await press5("seven",r.SHOWER)
		await reboot()
		r=t.mines.room
		await scene5(r.SHOWER)
		if not require(r.data.drops==7 and not r.site(t).get_node("Return").visible,"one loop"):return
		await press5("drop",r.SHOWER)
		await press5("eight",r.SHOWER)
		if not require(t.choice(25)<0 and r.site(t).get_node("Return").visible,"repeat first"):return
		await photo26("rain")
		await press5("seven",r.END)
	if not require(t.choice(25)==path26 and t.house.entries==63 and t.ford.bell==bell,"delivery outcome"):return
	await photo26("dry" if not path26 else "short")
	await collect5(25)
	if failed:return
	var trace=game.wild.objs["passage25"].mine_trace34
	if not require(t.mines.wagon26==2-path26 and trace.has_node("Planks" if path26 else "SideRoad") and trace.get_node("Ruts3").visible and t.ford.bell==bell,"permanent ruts"):return
	valley.append(t.choice(25))

func start():
	root.disable_3d=true
	for i in [0,3]:
		branch=i
		job=floori(branch*.5)
		mask=0 if job==0 else 3
		answer=int(branch>=2)
		profile="user://qa_chapter2634_"+str(branch)+".cfg"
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
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("CHAPTER2634 ","FAIL" if failed else "PASS"," exports=",exports," touches=",buttons," walked=",snappedf(walked,.1)," road=",m5," arrived=",arrived," outcomes=",resolved12," records=",cases," banks=",banks," families=",families," valley=",valley," frames=",moments26)
	quit(int(failed or moments26!=6 or cases.size()!=2 or arrived!=2 or resolved12!=[0,2,1] or banks.size()!=8 or outcomes20!=[[1,1],[3,2],[2,1]] or families.size()!=8 or deeds!=[[2,1],[1,0],[3,1]] or valley.size()!=4))
