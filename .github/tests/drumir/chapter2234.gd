extends "chapter2134.gd"

var moments22:=0
func photo21(_label:String):
	await process_frame
func photo22(label:String):
	await super.photo21(label)
	moments22+=1

func candle22():
	var path22:=int(bool(branch))
	await entrance6(21)
	if failed:return
	var r=t.mines.room
	await scene5(r.DESK)
	var spot:Vector2=game.wild.pos()
	await press5("wait",r.WINDOW)
	if not require(game.camera.near>5.,"foreground at the windows"):return
	if not require(game.watch.night() and r.data.detour==1-path22 and r.site(t).has_node("Candle"),"evening shift"):return
	await press5("pane1",r.WINDOW)
	if not require(r.note!="" and t.house.ledger==0,"steady light"):return
	if not path22:await photo22("reflections")
	await press5("pane0" if path22 else "pane2",r.DOOR)
	if not require(t.road.marker()==("witness23" if path22 else "witness22") and spot.distance_to(game.wild.pos())>2.,"clerk took correct road"):return
	await reboot()
	r=t.mines.room
	await scene5(r.DOOR)
	if not require(game.watch.night() and r.site(t).has_node("Crossing" if path22 else "Detour"),"night restored"):return
	if path22:await photo22("shutters")
	await press5("pane1" if path22 else "pane0",r.TREASURY)
	if not require(spot.distance_to(game.wild.pos())<3.7 and t.house.ledger==0,"clerk followed back"):return
	if not require(game.camera.near>5. and game.camera.is_position_in_frustum(r.site(t).get_node("Treasurer").global_position+Vector3.UP),"treasurer in frame"):return
	if path22:await photo22("treasurer")
	await press5("pay" if path22 else "ask",r.PAGES)
	if not require(is_equal_approx(game.camera.near,.18),"release forest lens"):return
	await turn9([r.MARKS[1]])
	if not require(r.note!="" and r.data.proof==0,"dismiss coins"):return
	var i:=3 if path22 else 0
	await turn9([r.MARKS[i]],true)
	if not require(r.data.proof==0,"no accidental entry"):return
	await turn9([r.MARKS[i]])
	await press5("read",r.PAGES)
	if not require(t.house.ledger==(1<<path22) and t.choice(21)<0,"one ledger"):return
	await reboot()
	r=t.mines.room
	await scene5(r.PAGES)
	if not require(r.site(t).get_node("Seal"+str(i)).visible and t.house.ledger==r.data.proof,"first impression persists"):return
	await turn9([r.MARKS[3-i]])
	if not path22:await photo22("ledgers")
	await press5("read",r.END)
	if not require(t.house.ledger==3 and t.house.entries==3 and t.choice(21)==path22,"both signatures"):return
	await photo22("purse" if path22 else "unpaid")
	await collect5(21)
	if failed:return
	var trace=game.wild.objs["passage21"].mine_trace34
	if not require(trace.has_node("Purse" if path22 else "Unpaid") and t.house.ledger==3,"proof on return"):return
	families.append(t.choice(21))

func start():
	root.disable_3d=true
	for i in [0,3]:
		branch=i
		job=floori(branch*.5)
		mask=0 if job==0 else 3
		answer=int(branch>=2)
		profile="user://qa_chapter2234_"+str(branch)+".cfg"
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
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("CHAPTER2234 ","FAIL" if failed else "PASS"," exports=",exports," touches=",buttons," walked=",snappedf(walked,.1)," road=",m5," arrived=",arrived," outcomes=",resolved12," records=",cases," banks=",banks," families=",families," frames=",moments22)
	quit(int(failed or moments22!=6 or cases.size()!=2 or arrived!=2 or resolved12!=[0,2,1] or banks.size()!=8 or outcomes20!=[[1,1],[3,2],[2,1]] or families.size()!=4))
