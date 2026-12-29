extends "chapter934.gd"
var resolved10:=[]

func photo9(_label:String):
	await process_frame

func photo10(label:String):
	await super.photo9(label)

func swap10(a:int,b:int,excepted:=false):
	var r=t.mines.room
	await turn9([r.strip(a),r.strip(b)],excepted)

func walk10():
	var route10:int=t.choice(8)
	await entrance6(9)
	if failed:return
	var r=t.mines.room
	await scene5(r.ROWS)
	var start_order:=231 if route10 else 312
	if not require(r.data.order==start_order,"seal order"):return
	await swap10(0,1,true)
	require(r.data.order==start_order,"cancelled slab")
	await swap10(0,1)
	if not route10:await photo10("vow")
	await reboot()
	r=t.mines.room
	await scene5(r.ROWS)
	if not require(r.data.order==(321 if route10 else 132),"slabs restored"):return
	await swap10(0 if route10 else 1,2)
	await scene5(r.TERM)
	if not require(r.site(t).has_node("Cord" if route10 else "Helmet"),"previous watch"):return
	await press5("bell" if route10 else "heart",r.LISTEN)
	await press5("ask",r.LISTEN)
	await press5("born",r.LISTEN)
	if not require(t.evidence(9)==0 and t.living.oath==1+route10,"no evidence yet"):return
	await press5("trick" if route10 else "death",r.LISTEN)
	if not require(t.evidence(9)==1+route10,"scribe or book"):return
	if not route10:
		await press5("pen",r.INK)
		await turn9([r.PEN,r.PEN.lerp(r.SEAL,.35)])
		require(r.note!="" and t.choice(9)<0,"short stroke")
		await photo10("ink")
		await turn9([r.PEN,r.SEAL])
	else:
		var d:float=walked
		await press5("family",r.FAMILY)
		if not require(t.road.marker()=="witness9" and walked-d>12.,"walk to kitchens"):return
		await press5("blue",r.FAMILY)
		game.command("mines34_bring")
		if not require(r.data.cup==1 and r.stage==r.FAMILY,"wrong cup"):return
		await press5("clay",r.FAMILY)
		await reboot()
		r=t.mines.room
		await scene5(r.FAMILY)
		if not require(r.data.cup==2 and r.site(t).get_node("Cup").position.y>1.,"mug kept"):return
		await photo10("mug")
		require(game.wild.clear(r.departure(t),r.doorstep(t),.355),"kitchen alley clear")
		await tap("mines34_bring")
		if not require(game.page=="" and r.stage==r.CUP,"walk to altar"):return
		var kin=r.site(t).get_node("Kin")
		var at=r.departure(t)
		var distance:=0.
		for i in 900:
			if game.page!="":break
			advance(1)
			var next:Vector2=game.xz(kin.global_position)
			var shift:float=next.distance_to(at)
			if not require(shift<6.85*DT and game.wild.valid(next,.32),"kin on foot "+str([shift,at,next,r.data.paces,game.wild.valid(next,.32),kin.global_position])):return
			distance+=shift
			at=next
		if not require(distance>16. and at.distance_to(r.doorstep(t))<.015,"kin arrives"):return
		await scene5(r.CUP)
		if not require(t.road.marker()=="passage9" and walked-d>25. and r.site(t).has_node("Kin"),"return together"):return
		await photo10("kin")
		await press5("tea",r.END)
	await scene5(r.END)
	if failed:return
	var tag:="Cup" if route10 else "Signature"
	if not require(t.choice(9)==route10 and r.site(t).has_node(tag),"remembrance"):return
	await photo10("bound" if route10 else "free")
	await collect5(9)
	if failed:return
	var trace=game.wild.objs["passage9"].mine_trace34
	require(trace.has_node(tag) and trace.has_node("Bound" if route10 else "Free"),"altar on return")
	require(t.living.oath==1+route10 and t.evidence(9)==1+route10,"right to call off watch")
	resolved10.append(t.choice(9))




func start():
	root.disable_3d=true
	for i in [0,3]:
		branch=i
		job=floori(branch*.5)
		mask=0 if job==0 else 3
		answer=int(branch>=2)
		profile="user://qa_chapter1034_"+str(branch)+".cfg"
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
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("CHAPTER1034 ","FAIL" if failed else "PASS"," exports=",exports," touches=",buttons," walked=",snappedf(walked,.1)," road=",m5," arrived=",arrived," outcomes=",resolved10)
	quit(int(failed or arrived!=2 or resolved10!=[0,1]))
