extends "chapter2234.gd"

var moments23:=0
func photo22(_label:String):
	await process_frame
func photo23(label:String):
	await super.photo22(label)
	moments23+=1

func keyturn(r,cancel:bool):
	await turn9([r.handle(),r.CENTER+Vector3(.431,-.431,0),r.CENTER+Vector3.DOWN*r.ARM],cancel)

func turn23():
	var path23:=int(bool(branch))
	await entrance6(22)
	if failed:return
	var r=t.mines.room
	await scene5(r.HEAR)
	await press5("key",r.HEAR)
	if not require(t.house.proof==0 and r.note!="","signature must be checked"):return
	await press5("name",r.HEAR)
	if not path23:await photo23("signature")
	await press5("key",r.LOCK)
	await press5("manual",r.LOCK)
	await keyturn(r,false)
	if not require(t.house.proof==1 and r.note!="" and not r.dial(t).quiet(),"locked out of time"):return
	await press5("step",r.LOCK)
	if path23:await photo23("sentries")
	await reboot()
	r=t.mines.room
	await scene5(r.LOCK)
	if not require(r.dial(t).step==1 and r.dial(t).manual,"one beat restored"):return
	for j in 2-path23:await press5("step",r.LOCK)
	if not require(r.dial(t).quiet() and r.dial(t).get_node("Bolt").position.y>.21,"bolt open"):return
	await keyturn(r,true)
	if not require(t.house.proof==1 and not r.dial(t).touching,"cancel half-turn"):return
	if not path23:await photo23("pause")
	await keyturn(r,false)
	await scene5(r.SONG)
	if not require(t.house.proof==3 and t.choice(22)<0,"proof before choice"):return
	if path23:await photo23("answer")
	await press5("mel" if path23 else "silence",r.END)
	if not require(t.house.entries==7 and t.choice(22)==path23,"last verse"):return
	await photo23("mel" if path23 else "verse")
	await collect5(22)
	if failed:return
	var trace=game.wild.objs["passage22"].mine_trace34
	if not require(trace.has_node("FirstNote" if path23 else "Verse") and t.house.proof==3,"note on load"):return
	families.append(t.choice(22))

func start():
	root.disable_3d=true
	for i in [0,3]:
		branch=i
		job=floori(branch*.5)
		mask=0 if job==0 else 3
		answer=int(branch>=2)
		profile="user://qa_chapter2334_"+str(branch)+".cfg"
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
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("CHAPTER2334 ","FAIL" if failed else "PASS"," exports=",exports," touches=",buttons," walked=",snappedf(walked,.1)," road=",m5," arrived=",arrived," outcomes=",resolved12," records=",cases," banks=",banks," families=",families," frames=",moments23)
	quit(int(failed or moments23!=6 or cases.size()!=2 or arrived!=2 or resolved12!=[0,2,1] or banks.size()!=8 or outcomes20!=[[1,1],[3,2],[2,1]] or families.size()!=6))
