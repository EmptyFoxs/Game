extends "chapter634.gd"
var resolved7:=[]

func photo6(_label:String):
	await process_frame

func photo7(label:String):
	await super.photo6(label)

func walk7():
	var route7:int=t.choice(5)
	await entrance6(6)
	if failed:return
	var r=t.mines.room
	await scene5(r.FLOW)
	if failed:return
	if not require(r.data.order==(1325 if not route7 else 5231) and signi(r.torque())==(1 if not route7 else -1),"Mel affects the balance"):return
	var angle:float=r.site(t).get_node("Beam").rotation.z
	await press5("drain",r.FLOW)
	require(t.living.drainage==0,"no drain while tilted")
	var water:float=r.site(t).get_node("Water").position.y
	await press5("mass0",r.FLOW)
	await press5("mass2",r.FLOW)
	require(r.site(t).get_node("Water").position.y>water and r.site(t).get_node("Beam").rotation.z!=angle,"physical flood and tilt")
	if not route7:
		await press5("mass2",r.FLOW)
		await photo7("counter")
		await reboot()
		r=t.mines.room
		await scene5(r.FLOW)
		if not require(r.data.selected==2 and r.data.order==2315,"weights restored"):return
		await press5("mass3",r.FLOW)
		if not require(r.torque()==0 and is_zero_approx(r.site(t).get_node("Beam").rotation.z),"torque zero"):return
		await photo7("equilibrium")
		await press5("drain",r.DECIDE)
	else:
		for i in [0,2,0,2]:await press5("mass"+str(i),r.FLOW)
		if not require(r.data.rise==3,"less water with sluice clue"):return
		await photo7("flood")
		await press5("break",r.DECIDE)
	if failed:return
	if not require(t.living.drainage==1+route7 and t.choice(6)<0,"sluice outcome"):return
	await press5("cord",r.DECIDE)
	require(t.evidence(6)==0,"broken cable")
	await press5("key" if route7 else "rail",r.DECIDE)
	if not require(t.evidence(6)==1+route7,"foreman clue"):return
	if route7:
		await press5("share",r.FLAMES)
		await press5("lamp2",r.FLAMES)
		require(r.data.lamps==0,"rescue first")
		await press5("lamp1",r.FLAMES)
		await reboot()
		r=t.mines.room
		await scene5(r.FLAMES)
		if not require(r.rescued()==3 and r.site(t).get_node("Lamp1").visible,"lamp saved"):return
		await press5("lamp2",r.FLAMES)
		if not require(r.rescued()==5,"two groups"):return
		await press5("lamp0",r.END)
		if not require(r.site(t).has_node("Upstream"),"lost light"):return
		await photo7("upstream")
	else:
		await press5("lift",r.CHAIN)
		await press5("pull",r.CHAIN)
		require(r.data.level==0,"brake first")
		var y:float=r.site(t).get_node("Cage").position.y
		await press5("brake",r.CHAIN)
		await press5("pull",r.CHAIN)
		require(r.site(t).get_node("Cage").position.y>y,"cage lifted")
		await press5("brake",r.END)
		if failed:return
		for i in 7:require(r.site(t).has_node("Notch"+str(i)),"seven marks")
		await photo7("notches")
	await collect5(6)
	if failed:return
	require(game.wild.objs["passage6"].mine_trace34.has_node("Upstream" if route7 else "Notch6"),"lasting flood")
	resolved7.append(t.choice(6))

func start():
	root.disable_3d=true
	for i in [0,3]:
		branch=i
		job=floori(branch*.5)
		mask=0 if job==0 else 3
		answer=int(branch>=2)
		profile="user://qa_chapter734_"+str(branch)+".cfg"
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
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("CHAPTER734 ","FAIL" if failed else "PASS"," exports=",exports," touches=",buttons," walked=",snappedf(walked,.1)," road=",m5," arrived=",arrived," outcomes=",resolved7)
	quit(int(failed or arrived!=2 or resolved7!=[0,1]))
