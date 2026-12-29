extends "chapter2834.gd"

var front:=[]
var moments32:=0

func photo28(_label:String):
	await process_frame

func photo32(label:String):
	await super.photo28(label)
	moments32+=1

func scene5(n:int):
	if t.index<28:
		await super.scene5(n)
		return
	if failed:return
	for i in 2:await process_frame
	var r=t.mines.room
	if not require(t.mines.close_up(t) and r.stage==n and t.mines.present(t) and game.wild.region(game.wild.pos())==7,"frontier stage "+str(n)+" current "+str(r.stage)+" at "+str(game.wild.pos())):return
	for cmd in game.hud.zones:
		if not cmd.begins_with("mines34_"):continue
		var box:Rect2=game.hud.zones[cmd]
		require(box.size.y>=50. and Rect2(Vector2.ZERO,game.hud.size).encloses(box),"screen "+cmd)
		for key in game.hud.zones:
			if key!=cmd:require(not box.intersects(game.hud.zones[key]),cmd+" overlaps "+key)

func collect32(index:int):
	if failed:return
	var p:Vector2=game.wild.pos()
	var silver:int=game.town.data.silver
	var value:int=t.silver_reward()
	await tap("mines34_finish")
	if not require(t.index==index and t.reward and game.page=="trail_reward","pending"):return
	await tap("trail_claim")
	game.command("trail_claim")
	if not require(t.index==index+1 and t.mines.remember(t,index) and game.page=="" and game.town.data.silver==silver+value and game.wild.pos().distance_to(p)<.2,"single payout"):return
	await restart4()
	var marker=game.wild.objs["passage"+str(index)]
	if not require(t.mines.remember(t,index) and marker.has("mine_trace34") and marker.mine_trace34.visible,"on return"):return
	if not require(t.journal.introduction(t)[0]==t.name27.answer(t,index,t.choice(index))[2],"new journal entry"):return
	if not require(t.name27.proof==(1<<(index-27))-1 and not t.name27.signed_name and t.name27.charter==-1 and t.name27.heard==0,"no premature council or signature"):return
	front.append(t.choice(index))
	if index==31:return
	await tap("track16_open")
	await tap("track16_go")
	advance(1300)
	require(game.page=="trail_map" and t.road.near() and t.road.marker()=="witness"+str(index+1),"next witness")

func form29():
	var path29:=int(bool(branch))
	await entrance6(28)
	if failed:return
	var r=t.mines.room
	await scene5(r.FOUNDRY)
	await press5("river",r.FOUNDRY)
	await press5("vent",r.COOL)
	await turn9([r.HANDLE,r.STEAM],true)
	if not require(r.data.shut==0 and is_zero_approx(r.site(t).get_node("Jet").rotation.z),"vent canceled"):return
	await turn9([r.HANDLE,r.HANDLE+Vector3.RIGHT*.31])
	if not require(r.note!="" and t.name27.proof==0,"not enough heat diverted"):return
	if not path29:await photo32("vent")
	await turn9([r.HANDLE,r.STEAM])
	await scene5(r.LEAD)
	await reboot()
	r=t.mines.room
	await scene5(r.LEAD)
	if not require(r.data.shut==1 and r.site(t).has_node("Wax"),"cooled form saved"):return
	if path29:
		var pos:Vector2=game.wild.pos()
		await press5("rear",r.BACK)
		if not require(t.road.marker()=="witness30" and game.wild.pos().distance_to(pos)>2.,"walk to mill"):return
		await turn9([r.CUTS[0],r.CUTS[3]])
		if not require(r.note!="" and t.name27.proof==0,"no shortcut"):return
		await photo32("casting")
		await turn9(r.CUTS)
	else:await turn9([r.WAX,r.WAX+Vector3.DOWN*.529])
	await scene5(r.END)
	if not require(t.choice(28)==path29 and t.name27.proof==1,"first proof"):return
	await photo32("hallmark" if path29 else "opened")
	await collect32(28)
	if failed:return
	var trace=game.wild.objs["passage28"].mine_trace34
	if not require(trace.has_node("Apprentice") and trace.has_node("Number" if path29 else "Door"),"apprentice rescued"):return

func letter30():
	var path30:=int(bool(branch))
	await entrance6(29)
	if failed:return
	var r=t.mines.room
	await scene5(r.TOKEN)
	await press5("why",r.TOKEN)
	await press5("flip" if path30 else "fit",r.FLIP if path30 else r.FIT)
	if path30:
		await turn9([r.EDGE,r.REVERSE],true)
		if not require(is_zero_approx(r.site(t).get_node("Whole").rotation.y),"front intact"):return
		await photo32("token")
		await turn9([r.EDGE,r.REVERSE])
	else:
		await turn9([r.DONOR,r.DEST])
		if not require(r.note!="" and t.name27.proof==1,"wrong orientation"):return
		await photo32("letterslot")
		await press5("left",r.FIT)
		await reboot()
		r=t.mines.room
		await scene5(r.FIT)
		if not require(r.data.turn==1,"aligned saved"):return
		await turn9([r.DONOR,r.DEST])
	await scene5(r.WORDS)
	await press5("army",r.WORDS)
	if not require(r.note!="" and t.choice(29)<0 and not t.name27.signed_name,"not army order"):return
	await reboot()
	r=t.mines.room
	await scene5(r.WORDS)
	await photo32("turnover" if path30 else "restoreletter")
	await press5("own",r.END)
	if not require(t.choice(29)==path30 and t.name27.proof==3,"second proof"):return
	await collect32(29)
	if failed:return
	var trace=game.wild.objs["passage29"].mine_trace34
	if not require(trace.has_node("Whole" if path30 else "Letter"),"visible metal"):return

func roster31():
	var path31:=int(bool(branch))
	await entrance6(30)
	if failed:return
	var r=t.mines.room
	await scene5(r.CAPTAIN)
	await press5("why",r.CAPTAIN)
	if path31:
		var before:Vector2=game.wild.pos()
		await press5("post",r.PATROL)
		if not require(game.wild.pos().distance_to(before)>1.5 and t.road.marker()=="witness31","patrol on foot"):return
		await press5("lead",r.PATROL)
		if not require(r.note!="" and t.name27.proof==3,"freedom to refuse"):return
		await photo32("patrol")
		await press5("ask",r.CALL)
	else:
		await press5("paper",r.LEAF)
		await press5("pause",r.LEAF)
		await turn9([r.PASS,r.SLOT])
		if not require(r.note!="" and t.name27.proof==3,"gate shut"):return
		await press5("lift",r.LEAF)
		await reboot()
		r=t.mines.room
		await scene5(r.LEAF)
		if not require(r.data.manual==1 and r.data.open==1 and r.door(t).phase==1.,"manual latch"):return
		await turn9([r.PASS,r.SLOT],true)
		if not require(r.site(t).get_node("Sheet").position.is_equal_approx(r.PASS),"sheet returned"):return
		await photo32("grille")
		await turn9([r.PASS,r.SLOT])
		await scene5(r.CALL)
	var eligible:int=t.name27.available(t)
	for i in 7:
		var ok:=bool(eligible&(1<<i))
		if not require(game.hud.zones.has("mines34_send")==ok and r.data.index==i,"send eligibility "+str(i)):return
		if ok and path31:await press5("send",r.CALL)
		if i!=6:await press5("next",r.CALL)
	await reboot()
	r=t.mines.room
	await scene5(r.CALL)
	if not require(t.name27.called==(eligible if path31 else 0) and t.name27.heard==0 and r.site(t).get_node("Seal6").visible==bool(path31),"only invitations, no appearance yet"):return
	await photo32("names" if path31 else "unfilled")
	await press5("finishcalls",r.END)
	if not require(t.choice(30)==path31 and t.name27.proof==7,"third proof"):return
	await collect32(30)
	if failed:return
	var trace=game.wild.objs["passage30"].mine_trace34
	if not require(trace.has_node("Shift" if path31 else "Sheet"),"visible shift"):return

func shield32():
	var path32:=int(bool(branch))
	await entrance6(31)
	if failed:return
	var r=t.mines.room
	await scene5(r.HORN)
	await press5("ask",r.HORN)
	var before:Vector2=game.wild.pos()
	var breeze:int=r.data.wind
	if not require(breeze==(-1 if t.choice(30)==1 else 1),"wind through gate"):return
	await press5("low" if path32 else "high",r.GROUND if path32 else r.SHIELD)
	if path32:
		if not require(t.road.marker()=="witness28" and game.wild.pos().distance_to(before)>1.5,"walk below wall"):return
		await turn9([r.ANCHOR,r.ENDPEG])
		if not require(r.note!="" and t.name27.proof==7,"direct path intercepted"):return
		await turn9([r.ANCHOR,r.PEG,r.ENDPEG],true)
		if not require(r.site(t).get_node("Mirror3").position.is_equal_approx(r.ANCHOR),"chain canceled"):return
		await photo32("picket")
		await turn9([r.ANCHOR,r.PEG,r.ENDPEG])
	else:
		await turn9([r.BASE,r.socket(breeze)])
		if not require(r.note!="" and t.name27.proof==7,"leeward failure"):return
		await reboot()
		r=t.mines.room
		await scene5(r.SHIELD)
		if not require(r.data.wind==breeze,"wind persists"):return
		await turn9([r.BASE,r.socket(-breeze)],true)
		if not require(r.site(t).get_node("Baffle").position.is_equal_approx(r.BASE),"shield canceled"):return
		await photo32("gust")
		await turn9([r.BASE,r.socket(-breeze)])
	await scene5(r.ANSWER)
	await reboot()
	r=t.mines.room
	await scene5(r.ANSWER)
	if not require(r.site(t).has_node("Signal3" if path32 else "Fourth") and r.site(t).has_node("Horn"),"visible answer"):return
	await press5("horn",r.ANSWER)
	if not require(r.note!="" and t.choice(31)<0 and t.name27.proof==7,"horn cannot sign"):return
	await photo32("mirrors" if path32 else "brazier")
	await press5("wait",r.END)
	if not require(t.choice(31)==path32 and t.name27.proof==15,"fourth proof"):return
	await collect32(31)
	if failed:return
	var trace=game.wild.objs["passage31"].mine_trace34
	if not require(trace.has_node("Signal3" if path32 else "Fourth") and trace.has_node("Horn"),"signal at wall"):return
	if not path32 and not require(trace.get_node("Baffle").position.is_equal_approx(r.socket(-breeze)),"same socket on return"):return
	var goal:Vector2=t.road.point()
	await hike(game.wild.pos().lerp(goal,.5))
	if failed:return
	await hike(goal)
	if failed:return
	if not require(t.road.marker()=="witness32" and t.road.near() and game.wild.region(game.wild.pos())==8,"arrived at wild forest"):return
	game.save_game()
	await tap("world_use")
	require(game.page=="trail_map" and t.journal.introduction(t)[0]==t.name27.answer(t,31,t.choice(31))[2],"story carried over")

func start():
	root.disable_3d=true
	for i in [0,3]:
		branch=i
		job=floori(branch*.5)
		mask=0 if job==0 else 3
		answer=int(branch>=2)
		profile="user://qa_chapter3234_"+str(branch)+".cfg"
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
		if not failed:await form29()
		if not failed:await letter30()
		if not failed:await roster31()
		if not failed:await shield32()
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("CHAPTER3234 ","FAIL" if failed else "PASS"," exports=",exports," touches=",buttons," walked=",snappedf(walked,.1)," road=",m5," arrived=",arrived," outcomes=",resolved12," records=",cases," banks=",banks," families=",families," valley=",valley," guests=",front," frames=",moments32)
	quit(int(failed or moments32!=16 or cases.size()!=2 or arrived!=2 or resolved12!=[0,2,1] or banks.size()!=8 or outcomes20!=[[1,1],[3,2],[2,1]] or families.size()!=8 or deeds!=[[2,1],[1,0],[3,1]] or valley.size()!=8 or front.size()!=8))
