extends "chapter2034.gd"

var moments21:=0
var families:=[]

func photo20(_label:String):
	await process_frame

func photo21(label:String):
	await super.photo20(label)
	moments21+=1

func scene5(n:int):
	if t.index<20:
		await super.scene5(n)
		return
	if failed:return
	for i in 2:await process_frame
	var r=t.mines.room
	if not require(t.mines.close_up(t) and r.stage==n and t.mines.present(t) and game.wild.region(game.wild.pos())==5,"deep forest stage "+str(n)+" current "+str(r.stage)+" at "+str(game.wild.pos())):return
	for cmd in game.hud.zones:
		if not cmd.begins_with("mines34_"):continue
		var box:Rect2=game.hud.zones[cmd]
		require(box.size.y>=50. and Rect2(Vector2.ZERO,game.hud.size).encloses(box),"screen "+cmd)
		for key in game.hud.zones:
			if key!=cmd:require(not box.intersects(game.hud.zones[key]),cmd+" overlaps "+key)

func ember21():
	var path21:=int(bool(branch))
	await entrance6(20)
	if failed:return
	var r=t.mines.room
	await scene5(r.ROAD)
	for area in [5,6]:
		var info:Dictionary=game.world26.profile(area)
		if not require(info.route==(not path21 or info.storm>1),"convoy route "+str(area)):return
	if not require(r.site(t).has_node("Detour" if game.world26.profile(5).route else "Convoy"),"wagon"):return
	await photo21("detour" if not path21 else "convoy")
	await press5("meet",r.FACES)
	await press5("tim" if path21 else "rita",r.FACES)
	await press5("wax",r.FACES)
	if not require(r.note!="" and t.house.heard==1<<path21 and t.house.entries==0,"one family"):return
	await reboot()
	r=t.mines.room
	await scene5(r.FACES)
	if not require(r.data.heard==1<<path21 and r.data.line==path21,"conversation saved"):return
	await press5("rita" if path21 else "tim",r.FACES)
	await press5("wax",r.ASH)
	await turn9([r.spot(0),r.spot(9)],true)
	if not require(r.mask()==0 and r.site(t).get_node("Ash0").visible,"ash restored"):return
	await turn9([r.spot(0),r.spot(9)])
	await reboot()
	r=t.mines.room
	await scene5(r.ASH)
	if not require(not r.readable() and not r.site(t).get_node("Ash4").visible and r.site(t).get_node("Ash54").visible,"partial rubbing persisted"):return
	if not path21:await photo21("soot")
	await turn9([r.spot(29),r.spot(20),r.spot(40),r.spot(49)])
	if not require(r.readable() and t.choice(20)<0,"old number revealed"):return
	await press5("new",r.ASH)
	if not require(r.data.read==0 and r.note!="","new plate is not old number"):return
	if path21:await photo21("tile")
	await press5("old",r.ASH)
	if path21:
		var at:Vector2=game.wild.pos()
		await press5("shop",r.SHOP)
		if not require(t.road.marker()=="witness21" and at.distance_to(game.wild.pos())>1.5,"walk to Tim"):return
		var cam=game.camera
		var site=r.site(t)
		for key in ["Daughter","Tim","Workshop"]:
			var anchor21:Vector3=site.get_node(key).global_position
			var depth:float=-(cam.global_transform.affine_inverse()*anchor21).z
			if not require(cam.near>5. and depth>cam.near+1. and cam.is_position_in_frustum(anchor21+Vector3.UP),"clear workshop "+key):return
		await photo21("daughter")
		await press5("pass",r.END)
		if not require(is_equal_approx(cam.near,.18),"release workshop lens"):return
	else:
		await press5("stove",r.END)
		await photo21("kettle")
	if not require(t.house.heard==3 and t.house.entries==1 and t.choice(20)==path21,"both families"):return
	await collect5(20)
	if failed:return
	var trace=game.wild.objs["passage20"].mine_trace34
	if not require(trace.has_node("Workshop" if path21 else "Kettle") and t.house.heard==3,"warm place persists"):return
	families.append(t.choice(20))

func start():
	root.disable_3d=true
	for i in [0,3]:
		branch=i
		job=floori(branch*.5)
		mask=0 if job==0 else 3
		answer=int(branch>=2)
		profile="user://qa_chapter2134_"+str(branch)+".cfg"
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
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("CHAPTER2134 ","FAIL" if failed else "PASS"," exports=",exports," touches=",buttons," walked=",snappedf(walked,.1)," road=",m5," arrived=",arrived," outcomes=",resolved12," records=",cases," banks=",banks," families=",families," frames=",moments21)
	quit(int(failed or moments21!=6 or cases.size()!=2 or arrived!=2 or resolved12!=[0,2,1] or banks.size()!=8 or outcomes20!=[[1,1],[3,2],[2,1]] or families.size()!=2))
