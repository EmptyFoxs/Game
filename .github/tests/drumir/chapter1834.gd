extends "chapter1734.gd"

var moments18:=0

func photo17(_label:String):
	await process_frame

func photo18(label:String):
	await super.photo17(label)
	moments18+=1

func debt18():
	var path18:=int(bool(branch))
	await entrance6(17)
	if failed:return
	var r=t.mines.room
	await scene5(r.GROVE)
	if not path18:await photo18("grove")
	await press5("bark",r.MARKS)
	await turn9([r.SIGNS[0]])
	if not require(r.data.mask==0 and not r.note.is_empty(),"letter preserved"):return
	await turn9([r.SIGNS[1]],true)
	if not require(r.data.mask==0,"no wax on cancellation"):return
	await turn9([r.SIGNS[1]])
	await press5("read",r.MARKS)
	if not require(r.data.mask==2 and t.ford.witness==0,"partial wax"):return
	await reboot()
	r=t.mines.room
	await scene5(r.MARKS)
	if not require(r.site(t).get_node("Wax1").visible and not r.site(t).get_node("Wax2").visible,"wax on load"):return
	await turn9([r.SIGNS[2]])
	if not path18:await photo18("wax")
	await press5("read",r.DEBT)
	if not require(r.data.mask==6 and r.site(t).has_node("Witness")==bool(path18) and (r.text(t,1)[0]=="Свидетель")==bool(path18),"witness history"):return
	if path18:
		var at:Vector2=game.wild.pos()
		await press5("wife",r.WIFE)
		if not require(at.distance_to(game.wild.pos())>1.5 and t.road.marker()=="witness18","walk to wife"):return
		await photo18("surety")
		await press5("home",r.PIN)
		if not require(at.distance_to(game.wild.pos())<3.8 and t.road.marker()=="passage17","back to tree"):return
		await turn9([r.SLIP,r.NAIL],true)
		if not require(t.choice(17)<0 and r.site(t).get_node("Receipt").position==r.SLIP,"cancel receipt"):return
		await photo18("receipt")
		await turn9([r.SLIP,r.NAIL])
		await scene5(r.END)
	else:await press5("erase",r.END)
	if failed:return
	if not require(t.ford.witness==(1 if path18 else 2) and t.choice(17)==path18,"payment"):return
	await photo18("pinned" if path18 else "healed")
	await collect5(17)
	if failed:return
	var trace=game.wild.objs["passage17"].mine_trace34
	if not require(trace.has_node("Receipt" if path18 else "NewBark") and t.ford.witness==(1 if path18 else 2),"tree after reload"):return
	banks.append(t.choice(17))

func start():
	root.disable_3d=true
	for i in [0,3]:
		branch=i
		job=floori(branch*.5)
		mask=0 if job==0 else 3
		answer=int(branch>=2)
		profile="user://qa_chapter1834_"+str(branch)+".cfg"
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
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("CHAPTER1834 ","FAIL" if failed else "PASS"," exports=",exports," touches=",buttons," walked=",snappedf(walked,.1)," road=",m5," arrived=",arrived," outcomes=",resolved12," records=",cases," banks=",banks," frames=",moments18)
	quit(int(failed or moments18!=6 or cases.size()!=2 or arrived!=2 or resolved12!=[0,2,1] or banks.size()!=4))
