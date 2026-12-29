extends "chapter1834.gd"

var moments19:=0

func photo18(_label:String):
	await process_frame

func photo19(label:String):
	await super.photo18(label)
	moments19+=1

func post19():
	var path19:=int(bool(branch))
	await entrance6(18)
	if failed:return
	var r=t.mines.room
	await scene5(r.CURRENT)
	if not path19:await photo19("float")
	await press5("net",r.NET)
	await turn9([r.tip(path19),r.CATCH],true)
	if not require(r.data.tied==0,"untied"):return
	await turn9([r.tip(path19),r.CATCH])
	if not require(r.data.tied==(1<<path19) and not game.hud.zones.has("mines34_ink"),"one switch"):return
	await reboot()
	r=t.mines.room
	await scene5(r.NET)
	if not require(r.data.tied==(1<<path19) and r.tip(path19)==r.CATCH,"tied on load"):return
	if path19:await photo19("onebranch")
	await turn9([r.tip(1-path19),r.CATCH])
	if not require(r.data.tied==3 and r.site(t).has_node("Float") and t.ford.letter==0,"postal net"):return
	if not path19:await photo19("weir")
	var at:Vector2=game.wild.pos()
	await press5("follow" if path19 else "ink",r.CHILDREN if path19 else r.DARK)
	if not require((at.distance_to(game.wild.pos())>1.5)==bool(path19) and r.site(t).has_node("Child0" if path19 else "Ink"),"shore or glass"):return
	if path19:await photo19("children")
	await press5("read",r.LETTER)
	if not require(r.text(t,1)[0]=="Письмо Ивы" and r.site(t).has_node("Witness" if path19 else "Boatman"),"identity"):return
	if not path19:
		await press5("carry",r.LETTER)
		if not require(r.note!="" and t.ford.letter==0,"boatman substitute"):return
	await press5("back",r.LETTER)
	await reboot()
	r=t.mines.room
	await scene5(r.LETTER)
	if not require(r.data.flip==1 and absf(r.site(t).get_node("Letter").basis.z.z+1.)<.01,"reverse on load"):return
	if not path19:await photo19("reverse")
	await press5("carry",r.END)
	if not require(t.ford.letter==path19+1 and t.choice(18)==path19,"separate letter"):return
	if path19:await photo19("reader")
	await collect5(18)
	if failed:return
	var trace=game.wild.objs["passage18"].mine_trace34
	if not require(trace.has_node("Child2" if path19 else "Ink") and t.ford.letter==path19+1,"readers on load"):return
	banks.append(t.choice(18))

func start():
	root.disable_3d=true
	for i in [0,3]:
		branch=i
		job=floori(branch*.5)
		mask=0 if job==0 else 3
		answer=int(branch>=2)
		profile="user://qa_chapter1934_"+str(branch)+".cfg"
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
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("CHAPTER1934 ","FAIL" if failed else "PASS"," exports=",exports," touches=",buttons," walked=",snappedf(walked,.1)," road=",m5," arrived=",arrived," outcomes=",resolved12," records=",cases," banks=",banks," frames=",moments19)
	quit(int(failed or moments19!=6 or cases.size()!=2 or arrived!=2 or resolved12!=[0,2,1] or banks.size()!=6))
