extends "chapter834.gd"
var resolved9:=[]

func photo8(_label:String):
	await process_frame

func photo9(label:String):
	await super.photo8(label)

func scene5(n:int):
	if t.index<8:
		await super.scene5(n)
		return
	if failed:return
	for i in 2:await process_frame
	var r=t.mines.room
	if not require(t.mines.close_up(t) and r.stage==n and t.mines.present(t) and game.wild.region(game.wild.pos())==2,"fortress stage "+str(n)+" here "+str(game.wild.pos())+" at "+str(t.road.point())):return
	for cmd in game.hud.zones:
		if not cmd.begins_with("mines34_"):continue
		var box:Rect2=game.hud.zones[cmd]
		require(box.size.y>=50. and Rect2(Vector2.ZERO,game.hud.size).encloses(box),"screen "+cmd)
		for key in game.hud.zones:
			if key!=cmd:require(not box.intersects(game.hud.zones[key]),cmd+" overlaps "+key)

func turn9(path:Array,cancel:=false):
	var r=t.mines.room
	var points:=[]
	for p in path:points.append(r.point(t,p))
	await hand5(points,cancel)
	advance(1400)

func walk9():
	var route9:int=t.choice(7)
	await entrance6(8)
	if failed:return
	var r=t.mines.room
	await scene5(r.ROLL)
	if failed:return
	await press5("shout",r.ROLL)
	require(r.note!="" and t.evidence(8)==0,"no reply")
	await press5("look",r.ROLL)
	if not route9:await photo9("relief")
	await press5("trick" if route9 else "write",r.WATCH)
	if not require(t.evidence(8)==1+route9,"receipt or feint"):return
	if not route9:
		await press5("helm",r.HELM)
		await turn9([r.RACK,r.SEAT],true)
		require(r.data.rack==0,"cancelled")
		await turn9([r.RACK,r.SEAT])
		if not require(r.data.rack==1 and r.site(t).get_node("Post").position.is_equal_approx(r.SEAT),"support in slot"):return
		await reboot()
		r=t.mines.room
		await scene5(r.HELM)
		require(r.data.rack==1,"saved support")
		await photo9("helmet")
		await turn9([r.CROWN,r.REST])
	else:
		await press5("thread",r.THREAD)
		await turn9([r.PATH[0],r.PATH[1]])
		if not require(r.data.safe==0 and r.caught,"alarm sweep"):return
		await turn9([r.PATH[0],Vector3(-1.25,.33,1.13),r.PATH[1]])
		if not require(r.data.safe==1,"first gap"):return
		await reboot()
		r=t.mines.room
		await scene5(r.THREAD)
		if not require(r.data.safe==1,"cover saved"):return
		await photo9("wire")
		await turn9([r.PATH[1],r.PATH[2]])
		if not require(r.data.safe==2,"second cover"):return
		await turn9([r.PATH[2],Vector3(1.25,.33,-1.15),r.PATH[3]])
	await scene5(r.END)
	var tag:="Bolt" if route9 else "Relief"
	if not require(t.choice(8)==route9 and r.site(t).has_node(tag),"served"):return
	await photo9("bolt" if route9 else "centuries")
	await collect5(8)
	if failed:return
	require(game.wild.objs["passage8"].mine_trace34.has_node(tag),"post on return")
	resolved9.append(t.choice(8))


func start():
	root.disable_3d=true
	for i in [0,3]:
		branch=i
		job=floori(branch*.5)
		mask=0 if job==0 else 3
		answer=int(branch>=2)
		profile="user://qa_chapter934_"+str(branch)+".cfg"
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
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("CHAPTER934 ","FAIL" if failed else "PASS"," exports=",exports," touches=",buttons," walked=",snappedf(walked,.1)," road=",m5," arrived=",arrived," outcomes=",resolved9)
	quit(int(failed or arrived!=2 or resolved9!=[0,1]))
