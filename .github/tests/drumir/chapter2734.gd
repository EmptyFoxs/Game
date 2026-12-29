extends "chapter2634.gd"

var moments27:=0

func photo26(_label:String):
	await process_frame

func photo27(label:String):
	await super.photo26(label)
	moments27+=1

func rest27():
	var path27:=int(bool(branch))
	await entrance6(26)
	if failed:return
	var r=t.mines.room
	await scene5(r.GUEST)
	await press5("ask",r.GUEST)
	await press5("sleep",r.MATS)
	if not require(r.data.host==path27,"stove or central doorway"):return
	await turn9([r.ROLL,r.SLOTS[path27]])
	await press5("give",r.MATS)
	if not require(r.data.plan==0 and r.note!="","keep access"):return
	await turn9([r.ROLL,r.SLOTS[2]],true)
	if not require(r.data.plan==0,"canceled placement"):return
	await turn9([r.ROLL,r.SLOTS[2]])
	await reboot()
	r=t.mines.room
	await scene5(r.MATS)
	if not require(r.data.plan==4 and r.site(t).get_node("Mat2").visible,"first mat after reload"):return
	if not path27:await photo27("guest")
	await turn9([r.ROLL,r.SLOTS[1-path27]])
	await press5("give",r.GIVE)
	if not require(t.house.lodging==0 and r.site(t).has_node("Sleeper2"),"two sleeping travelers"):return
	if path27:await photo27("twobeds")
	var pos:Vector2=game.wild.pos()
	await press5("inn" if path27 else "home",r.SHADOW)
	if not require((game.wild.pos().distance_to(pos)>1.5)==bool(path27) and t.house.lodging==1+path27,"spare blanket"):return
	if path27:
		await press5("wall",r.HEART)
		await turn9([r.measure(0),r.measure(7)])
		await press5("check",r.HEART)
		if not require(r.data.count==7 and not r.site(t).get_node("Pulse").visible,"seven rail joints"):return
		await reboot()
		r=t.mines.room
		await scene5(r.HEART)
		await turn9([r.measure(7),r.measure(8)],true)
		if not require(r.data.count==7 and not r.site(t).get_node("Pulse").visible,"canceled pulse"):return
		await turn9([r.measure(7),r.measure(8)])
		if not require(r.data.count==8 and r.site(t).get_node("Pulse").visible,"eighth pulse"):return
		await photo27("pulse")
		await press5("check",r.END)
	else:
		await press5("arm",r.HAND)
		await turn9([r.YOUR,r.PALM],true)
		if not require(t.choice(26)<0 and r.site(t).get_node("HeroHand").position==r.YOUR,"no scar yet"):return
		await photo27("shadow")
		await turn9([r.YOUR,r.PALM])
		await scene5(r.END)
	if not require(t.house.entries==127 and t.choice(26)==path27,"old scar or matching beat"):return
	await photo27("wall" if path27 else "scar")
	await collect5(26)
	if failed:return
	var trace=game.wild.objs["passage26"].mine_trace34
	if not require(trace.has_node("Pulse" if path27 else "Scar") and trace.has_node("Sleeper"+str(1-path27)) and t.house.lodging==1+path27,"resting spot"):return
	if not require(game.world26.rest_fee(5,7)==(5 if path27 else 0) and (not path27 or game.world26.rest_fee(6,7)==5),"real lodging fees"):return
	valley.append(t.choice(26))

func start():
	root.disable_3d=true
	for i in [0,3]:
		branch=i
		job=floori(branch*.5)
		mask=0 if job==0 else 3
		answer=int(branch>=2)
		profile="user://qa_chapter2734_"+str(branch)+".cfg"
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
		if not failed:await wheels26()
		if not failed:await rest27()
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("CHAPTER2734 ","FAIL" if failed else "PASS"," exports=",exports," touches=",buttons," walked=",snappedf(walked,.1)," road=",m5," arrived=",arrived," outcomes=",resolved12," records=",cases," banks=",banks," families=",families," valley=",valley," frames=",moments27)
	quit(int(failed or moments27!=6 or cases.size()!=2 or arrived!=2 or resolved12!=[0,2,1] or banks.size()!=8 or outcomes20!=[[1,1],[3,2],[2,1]] or families.size()!=8 or deeds!=[[2,1],[1,0],[3,1]] or valley.size()!=6))
