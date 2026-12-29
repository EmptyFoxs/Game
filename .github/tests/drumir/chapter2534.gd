extends "chapter2434.gd"

var valley:=[]
var moments25:=0

func photo24(_label:String):
	await process_frame

func photo25(label:String):
	await super.photo24(label)
	moments25+=1

func scene5(n:int):
	if t.index<24:
		await super.scene5(n)
		return
	if failed:return
	for i in 2:await process_frame
	var r=t.mines.room
	if not require(t.mines.close_up(t) and r.stage==n and t.mines.present(t) and game.wild.region(game.wild.pos())==6,"valley stage "+str(n)+" current "+str(r.stage)+" at "+str(game.wild.pos())):return
	for cmd in game.hud.zones:
		if not cmd.begins_with("mines34_"):continue
		var box:Rect2=game.hud.zones[cmd]
		require(box.size.y>=50. and Rect2(Vector2.ZERO,game.hud.size).encloses(box),"screen "+cmd)
		for key in game.hud.zones:
			if key!=cmd:require(not box.intersects(game.hud.zones[key]),cmd+" overlaps "+key)

func door25():
	var path25:=int(bool(branch))
	await entrance6(24)
	if failed:return
	var r=t.mines.room
	await scene5(r.TURN)
	var family:int=t.house.owner
	if not require(family==(3 if path25 else 1) and r.text(t,0)[1]==t.house.address(),"owner address"):return
	if not path25:await photo25("chalk")
	await press5("where",r.TURN)
	var start:Vector2=game.wild.pos()
	if path25:
		await press5("carry",r.ADDRESS)
		if not require(t.road.marker()=="witness25" and start.distance_to(game.wild.pos())>1.5,"real move to courtyard"):return
		await press5("mill",r.ADDRESS)
		if not require(r.note!="" and r.site(t).has_node("Yard") and t.choice(24)<0,"wrong door"):return
		await photo25("yard")
		await press5("yard",r.PLANK)
		await turn9([r.RAIL,r.MEL],true)
		if not require(t.choice(24)<0 and r.site(t).get_node("Rail").scale.x<.38,"grip canceled"):return
		await reboot()
		r=t.mines.room
		await scene5(r.PLANK)
		await photo25("rail")
		await turn9([r.RAIL,r.MEL])
		await scene5(r.CALL)
	else:
		await press5("chase",r.KEEL)
		await press5("keel",r.KEEL)
		await press5("bridge",r.KEEL)
		if not require(r.note!="" and r.data.saw==0,"clue first"):return
		await press5("map",r.KEEL)
		await reboot()
		r=t.mines.room
		await scene5(r.KEEL)
		if not require(r.data.saw and r.site(t).get_node("Boat").visible,"boat on load"):return
		await photo25("keel")
		await press5("keel",r.CALL)
	if not require(t.road.marker()=="passage25" and start.distance_to(game.wild.pos())>15.,"two pines"):return
	await press5("rescue",r.END)
	if not require(t.house.entries==31 and t.house.owner==family and t.choice(24)==path25,"resettled"):return
	await photo25("twodoors" if path25 else "mill")
	await collect5(24)
	if failed:return
	var trace=game.wild.objs["passage24"].mine_trace34
	if not require(trace.has_node("Yard" if path25 else "Mill") and trace.has_node("Rail" if path25 else "Map"),"new home on return"):return
	valley.append(t.choice(24))

func start():
	root.disable_3d=true
	for i in [0,3]:
		branch=i
		job=floori(branch*.5)
		mask=0 if job==0 else 3
		answer=int(branch>=2)
		profile="user://qa_chapter2534_"+str(branch)+".cfg"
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
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("CHAPTER2534 ","FAIL" if failed else "PASS"," exports=",exports," touches=",buttons," walked=",snappedf(walked,.1)," road=",m5," arrived=",arrived," outcomes=",resolved12," records=",cases," banks=",banks," families=",families," valley=",valley," frames=",moments25)
	quit(int(failed or moments25!=6 or cases.size()!=2 or arrived!=2 or resolved12!=[0,2,1] or banks.size()!=8 or outcomes20!=[[1,1],[3,2],[2,1]] or families.size()!=8 or deeds!=[[2,1],[1,0],[3,1]] or valley.size()!=2))
