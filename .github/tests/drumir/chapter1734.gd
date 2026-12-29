extends "chapter1634.gd"

var banks:=[]
var moments17:=0

func photo16(_label:String):
	await process_frame

func photo17(label:String):
	await super.photo16(label)
	moments17+=1

func scene5(n:int):
	if t.index<16:
		await super.scene5(n)
		return
	if failed:return
	for i in 2:await process_frame
	var r=t.mines.room
	if not require(t.mines.close_up(t) and r.stage==n and t.mines.present(t) and game.wild.region(game.wild.pos())==4,"forest stage "+str(n)+" current "+str(r.stage)+" at "+str(game.wild.pos())):return
	for cmd in game.hud.zones:
		if not cmd.begins_with("mines34_"):continue
		var box:Rect2=game.hud.zones[cmd]
		require(box.size.y>=50. and Rect2(Vector2.ZERO,game.hud.size).encloses(box),"screen "+cmd)
		for key in game.hud.zones:
			if key!=cmd:require(not box.intersects(game.hud.zones[key]),cmd+" overlaps "+key)

func birch17():
	if not require(t.index==16 and t.road.near() and t.road.marker()=="witness16","scout reached"):return
	if game.page=="":await tap("world_use")
	await entrance6(16)
	if failed:return
	var r=t.mines.room
	await scene5(r.SCOUT)
	var path17:=int(bool(branch))
	var route:int=r.STARS if path17 else r.SHOAL
	await press5("ask",r.SCOUT)
	if not path17:await photo17("birch")
	var at:Vector2=game.wild.pos()
	await press5("sky" if path17 else "sand",route)
	if failed:return
	if not require(t.road.marker()==("passage16" if path17 else "witness17") and (at.distance_to(game.wild.pos())>1.5)==(not path17),"at shoal or landing"):return
	await press5("view",route)
	if not require(r.note!="" and t.ford.sign==0,"not aligned"):return
	await turn9([r.knob(),r.hub()+Vector3(r.WHEEL,.057,.0).rotated(Vector3.UP,PI*.5)],true)
	require(r.data.slot==0,"aborted dial")
	await turn9([r.knob(),r.hub()+Vector3(r.WHEEL,.057,.0).rotated(Vector3.UP,-PI*.5 if path17 else PI*.5)])
	if not require(r.data.slot==(6 if path17 else 2),"turned"):return
	await photo17("holes" if path17 else "shoal")
	await reboot()
	r=t.mines.room
	await scene5(route)
	if not require(r.data.slot==(6 if path17 else 2),"dial restored"):return
	if path17:await turn9([r.hub(),r.CENTER+r.TARGET])
	else:await press5("left",route)
	if not require(r.aligned() and r.site(t).get_node("Mark1").visible,"physical registration"):return
	await photo17("constellation" if path17 else "reflected")
	await press5("view",r.READ)
	if not require(t.ford.sign==0 and t.choice(16)<0,"no early clue"):return
	await press5("red",r.READ)
	require(r.note!="" and t.choice(16)<0,"wrong order")
	await press5("white",r.END)
	if failed:return
	if not require(t.ford.sign==1 and t.choice(16)==path17,"seal remembered"):return
	if path17:await photo17("whiteedge")
	await collect5(16)
	if failed:return
	var trace=game.wild.objs["passage16"].mine_trace34
	if not require(trace.has_node("ThreeStars" if path17 else "Mirror") and t.ford.sign==1,"lasting mark"):return
	banks.append(t.choice(16))

func start():
	root.disable_3d=true
	for i in [0,3]:
		branch=i
		job=floori(branch*.5)
		mask=0 if job==0 else 3
		answer=int(branch>=2)
		profile="user://qa_chapter1734_"+str(branch)+".cfg"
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
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("CHAPTER1734 ","FAIL" if failed else "PASS"," exports=",exports," touches=",buttons," walked=",snappedf(walked,.1)," road=",m5," arrived=",arrived," outcomes=",resolved12," records=",cases," banks=",banks," frames=",moments17)
	quit(int(failed or moments17!=6 or cases.size()!=2 or arrived!=2 or resolved12!=[0,2,1] or banks.size()!=2))
