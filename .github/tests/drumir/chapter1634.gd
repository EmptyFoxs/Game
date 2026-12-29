extends "chapter1234.gd"

var moments:=0
var cases:=[]

func photo12(_label:String):
	await process_frame

func photo16(label:String):
	await super.photo12(label)
	moments+=1

func scene5(n:int):
	if t.index<12:
		await super.scene5(n)
		return
	if failed:return
	for i in 2:await process_frame
	var r=t.mines.room
	if not require(t.mines.close_up(t) and r.stage==n and t.mines.present(t) and game.wild.region(game.wild.pos())==3,"palace stage "+str(n)+" current "+str(r.stage)):return
	for cmd in game.hud.zones:
		if not cmd.begins_with("mines34_"):continue
		var box:Rect2=game.hud.zones[cmd]
		require(box.size.y>=50. and Rect2(Vector2.ZERO,game.hud.size).encloses(box),"screen "+cmd)
		for key in game.hud.zones:
			if key!=cmd:require(not box.intersects(game.hud.zones[key]),cmd+" overlaps "+key)

func interruption34():
	var r=t.mines.room
	var tray=t.imprint.lamp
	var saved:=int(tray.slot)
	var down:=InputEventScreenTouch.new()
	down.pressed=true
	down.index=9
	down.position=r.point(t,r.rim(saved))
	game.hud._input(down)
	if not require(t.mines.pointer==9,"finger before suspend"):return
	var drag:=InputEventScreenDrag.new()
	drag.index=9
	drag.position=r.point(t,r.rim(4))
	game.hud._input(drag)
	require(r.drag_slot==4,"lit during drag")
	if branch:
		var screen:Vector2i=root.size
		root.size=Vector2i(screen.y,screen.x)
		for i in 3:await process_frame
		root.size=screen
		for i in 3:await process_frame
	else:
		game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	require(game.page=="trail_map" and t.mines.pointer==-20 and r.hold==-1,"interrupted grip released")
	down.position=drag.position
	down.pressed=false
	game.hud._input(down)
	await process_frame
	require(tray.slot==saved and tray.found==0 and game.page=="trail_map","stale finger changed no testimony")

func dial(n:int,cancel:=false):
	var r=t.mines.room
	await turn9([r.rim(t.imprint.lamp.slot),r.rim(n)],cancel)
	require(cancel or t.imprint.lamp.slot==n,"turned by dragging")
	await scene5(r.WORK)

func porch_scene(n:int):
	if failed:return
	await entrance6(n)
	if failed:return
	var r=t.mines.room
	await scene5(r.LISTEN)
	await press5("ask",r.LISTEN)
	if n==12:await photo16("widow"+str(branch))
	await press5("desk",r.WORK)
	game.command("mines34_a")
	require(t.choice(n)<0,"no bypass")
	match n:
		12:
			await interruption34()
			if failed:return
			await dial(2,true)
			require(t.imprint.lamp.slot==0,"aborted turn")
			await press5("up",r.WORK)
			await dial(9)
			await press5("find",r.WORK)
			require(t.imprint.lamp.found==2,"paper boat")
			await reboot()
			r=t.mines.room
			await scene5(r.WORK)
			require(t.imprint.lamp.found==2 and not t.imprint.lamp.raised,"find restored")
			await dial(5)
			await press5("push",r.WORK)
			await press5("find",r.WORK)
			if not require(t.imprint.lamp.found==6,"hand visible"):return
			await photo16("marks"+str(branch))
			game.command("mines34_copy")
			require(not t.imprint.lamp.copied,"copy requires seal")
			if branch:
				await press5("up",r.WORK)
				await dial(2)
				await press5("find",r.WORK)
				await press5("copy",r.CHOICE)
			else:await press5("mel",r.CHOICE)
			require(t.imprint.lamp.custody==(3 if branch else 1),"custody")
		13:
			await press5("turn",r.WORK)
			require(t.imprint.coin==0,"cannot flip first")
			await press5("wax",r.WORK)
			await reboot()
			r=t.mines.room
			await scene5(r.WORK)
			require(t.imprint.coin==1,"wax kept")
			await press5("turn",r.WORK)
			await photo16("edge"+str(branch))
			await turn9([Vector3(-.48,1.12,.08),Vector3(.51,1.12,.08)],true)
			require(t.imprint.coin==2,"no free impression")
			await turn9([Vector3(-.48,1.12,.08),Vector3(.51,1.12,.08)])
		14:
			game.command("mines34_heel")
			if not require(t.imprint.stroke<0,"must inspect the rim"):return
			var start_pos:Vector2=r.point(t,r.CORE)
			await hand5([start_pos,start_pos+Vector2.UP*95.])
			if not require(r.data.side==1,"crown turned"):return
			await photo16("nib"+str(branch))
			await press5("heel" if branch else "knife",r.CHOICE)
			require(t.imprint.identified==bool(branch),"scribe")
		15:
			await photo16("gate"+str(branch))
			match t.living.ending(t):
				0:
					await press5("beam",r.WORK)
					for i in 3:await press5("right",r.WORK)
					await press5("beam",r.CHOICE)
				1:await press5("porter",r.CHOICE)
				2:
					await press5("tap",r.WORK)
					await press5("tap",r.WORK)
					await press5("beat",r.CHOICE)
				_:await press5("lift",r.CHOICE)
			require(t.imprint.entry==t.living.ending(t)+2,"watch matters")
	if failed:return
	await scene5(r.CHOICE)
	if not require(t.imprint.solved(n),"physical evidence "+str(n)):return
	await press5("b" if branch else "a",r.END)
	if failed:return
	require(t.choice(n)==int(bool(branch)) and t.imprint.record&(1<<(n-12)),"case on file")
	await photo16("ruling"+str(n)+"-"+str(branch))
	if n<15:
		await collect5(n)
		if failed:return
		require(t.imprint.solved(n),"dossier after reload")
		return
	var p:Vector2=game.wild.pos()
	await tap("mines34_finish")
	if not require(game.page=="trail_reward","verdict"):return
	await tap("trail_claim")
	if not require(t.index==16 and p.distance_to(game.wild.pos())<.19,"no warp to ford"):return
	await restart4()
	if not require(t.imprint.record==15 and t.mines.remember(t,15) and t.choice(15)==int(bool(branch)),"four decisions"):return
	var item=game.wild.objs["passage15"].mine_trace34
	if not require(item.has_node("Fragments" if branch else "Order"),"visible decree"):return
	cases.append([t.imprint.lamp.custody,t.imprint.identified,t.imprint.entry,t.choice(15)])
	await hike(t.road.point())
	if not failed:require(t.road.near() and t.road.marker()=="witness16","ford on foot")

func hearings():
	for n in range(12,16):
		if failed:break
		await porch_scene(n)
func start():
	root.disable_3d=true
	for i in [0,3]:
		branch=i
		job=floori(branch*.5)
		mask=0 if job==0 else 3
		answer=int(branch>=2)
		profile="user://qa_chapter1634_"+str(branch)+".cfg"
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
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("CHAPTER1634 ","FAIL" if failed else "PASS"," exports=",exports," touches=",buttons," walked=",snappedf(walked,.1)," road=",m5," arrived=",arrived," outcomes=",resolved12," records=",cases," moments=",moments)
	quit(int(failed or moments!=18 or cases.size()!=2 or arrived!=2 or resolved12!=[0,2,1]))
