extends "chapter1034.gd"
var resolved11:=[]

func photo10(_label:String):
	await process_frame

func photo11(label:String):
	await super.photo10(label)

func count11(r,beats:int):
	var clock=r.site(t).get_node("Clock")
	var expected:int=(beats-clock.pulse+4)%4
	for i in expected:await press5("stroke",r.MOVE)
	require(clock.pulse==beats and clock.manual,"manual drum")

func walk11():
	var route11:=int(t.choice(9)==0)
	await entrance6(10)
	if failed:return
	var r=t.mines.room
	await scene5(r.MOVE)
	if not require(t.road.marker()=="passage10" and t.road.point()==game.wild.center(2)+t.road.ENTRY[2],"weapon plaza"):return
	if not require(r.data.steps==1-route11,"book bypass"):return
	await press5("mode",r.MOVE)
	if route11:
		await count11(r,1)
		await press5("advance",r.MOVE)
		require(r.note!="" and r.data.steps==0,"skin repels")
	await count11(r,3)
	if not route11:await photo11("pause")
	await press5("advance",r.MOVE)
	await reboot()
	r=t.mines.room
	await scene5(r.MOVE)
	if not require(r.data.steps==2-route11 and r.site(t).get_node("Clock").manual,"approach saved"):return
	if route11:
		await count11(r,3)
		await press5("advance",r.MOVE)
	await count11(r,3)
	await press5("advance",r.ASK)
	await press5("third",r.ASK)
	require(r.note!="" and t.evidence(10)==0,"last strike")
	await press5("fourth" if route11 else "trick",r.RESCUE)
	if route11:
		await press5("signal",r.BEAT)
		await press5("long",r.BEAT)
		require(r.data.beats==0 and t.choice(10)<0,"wrong beat")
		await press5("short",r.BEAT)
		await reboot()
		r=t.mines.room
		await scene5(r.BEAT)
		require(r.data.beats==1 and r.site(t).get_node("Flash0").visible,"rhythm saved")
		await press5("short",r.BEAT)
		await photo11("rhythm")
		await press5("long",r.END)
	else:
		await press5("free",r.CUT)
		await photo11("braid")
		var center:Vector2=r.point(t,r.HAIR.lerp(r.ENDHAIR,.5))
		var normal:Vector2=r.point(t,r.HAIR).direction_to(r.point(t,r.ENDHAIR)).orthogonal()*83.
		await hand5([center-normal,center+normal],true)
		require(t.choice(10)<0,"cancelled cut")
		await hand5([center-normal,center+normal])
		advance(1)
		await scene5(r.END)
	if failed:return
	if not require(t.choice(10)==route11 and t.evidence(10)==2-route11,"freedom or breach"):return
	await photo11("breach" if route11 else "leaving")
	await collect5(10)
	if failed:return
	var trace=game.wild.objs["passage10"].mine_trace34
	require(trace.has_node("Rank2" if route11 else "Leaving"),"barracks after")
	resolved11.append(t.choice(10))


func start():
	root.disable_3d=true
	for i in [0,3]:
		branch=i
		job=floori(branch*.5)
		mask=0 if job==0 else 3
		answer=int(branch>=2)
		profile="user://qa_chapter1134_"+str(branch)+".cfg"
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
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("CHAPTER1134 ","FAIL" if failed else "PASS"," exports=",exports," touches=",buttons," walked=",snappedf(walked,.1)," road=",m5," arrived=",arrived," outcomes=",resolved11)
	quit(int(failed or arrived!=2 or resolved11!=[1,0]))
