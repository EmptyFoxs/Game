extends "chapter3634.gd"

# Follow one of the three optional news threads as soon as it opens. Play
# through the main road to unlock it. No injected rank, position or choice.
var visits34:=0
var traces34:=[]
func side_id()->int:return 0
func venture(_b:bool):push_error("Missing destination")
func view34(label:String):
	var folder:=OS.get_environment("TALES34_SHOTS")
	visits34+=1
	if failed or folder.is_empty() or DisplayServer.get_name()=="headless":return
	root.disable_3d=false
	game.update_camera(1.)
	game.hud.queue_redraw()
	for i in 2:
		await process_frame
		await RenderingServer.frame_post_draw
	require(root.get_texture().get_image().save_webp(folder.path_join(label+str(branch)+".webp"),false,.92)==OK,"save "+label)
	root.disable_3d=true

func scene5(n:int):
	if t.route==0:
		await super.scene5(n)
		return
	if failed:return
	for i in 2:await process_frame
	var r=t.mines.room
	if not require(r!=null and t.mines.close_up(t) and r.stage==n and t.mines.present(t) and game.wild.region(game.wild.pos())==side_id()+8,"expedition stage "+str(n)+" at "+str(game.wild.pos())):return
	for cmd in game.hud.zones:
		if not cmd.begins_with("mines34_"):continue
		var rect:Rect2=game.hud.zones[cmd]
		require(rect.size.y>=50. and Rect2(Vector2.ZERO,game.hud.size).encloses(rect),"screen "+cmd)
		for key in game.hud.zones:
			if key!=cmd:require(not rect.intersects(game.hud.zones[key]),cmd+" overlaps "+key)

func advance_story(i:int,result:int):
	if failed:return
	if not require(t.index==i and t.choice(i)==result and t.mines.ready(t),"settled "+str(i)):return
	var silver:int=game.town.data.silver+t.silver_reward()
	var last:=i%4==3
	var p:Vector2=game.wild.pos()
	await tap("mines34_finish")
	if not require(t.reward and game.page=="trail_reward","reward at site"):return
	await tap("trail_claim")
	game.command("trail_claim")
	if not require(t.index==i+1 and t.mines.remember(t,i) and game.town.data.silver==silver and game.wild.pos().distance_to(p)<.2,"single reward"):return
	if last:
		if not require(game.page=="trail_final","branch end"):return
		await tap("trail_back")
	await restart4()
	if not require(t.route==side_id() and t.mines.remember(t,i) and game.wild.objs["passage"+str(i)].has("mine_trace34"),"trace on return "+str(i)):return
	traces34.append(t.choice(i))
	if last:
		var ledger=[null,t.marsh32,t.forge32,t.frost32][side_id()]
		require(ledger.outcome==result and t.progress(side_id())==4 and t.progress(0)==t.road.UNLOCK[side_id()],"ledger after reload")
		return
	await tap("track16_open")
	await tap("track16_go")
	advance(1300)
	await entrance6(i+1)

func reach34():
	if game.page=="":
		await tap("track16_open")
		await tap("track16_read")
	if failed:return
	var p:Vector2=game.wild.pos()
	if not require(game.page=="trail_map" and t.route==0,"unlocked while walking"):return
	for i in side_id():await tap("trail_routes")
	if not require(t.route==side_id() and t.index==t.first() and not t.road.agreed and p.distance_to(game.wild.pos())<.2,"only pin changed"):return
	await tap("trail_back")
	var target:Vector2=t.road.point()
	await hike(game.wild.pos().lerp(target,.5))
	if failed:return
	game.save_game()
	await restart4()
	if not require(t.route==side_id() and t.road.point()==target and not t.road.near(),"resume between towns"):return
	await hike(target)
	if failed:return
	await tap("world_use")
	await entrance6(t.first())
	if not failed:await venture(bool(branch))

func start():
	root.disable_3d=true
	for i in [0,3]:
		branch=i
		job=floori(branch*.5)
		mask=0 if job==0 else 3
		answer=int(branch>=2)
		profile="user://qa_side_%d_%d.cfg"%[side_id(),branch]
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
		if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390) if branch%2 else Vector2i(1280,720)
		await boot(true)
		await prologue()
		if not failed:await outside()
		previous=walked
		if not failed:await walk2()
		if not failed:await walk3()
		if not failed:await walk4()
		if side_id()>=2:
			if not failed:await hill()
			if not failed:await walk5()
			if not failed:await walk6()
			if not failed:await walk7()
			if not failed:await walk8()
			if not failed:await walk9()
			if not failed:await walk10()
			if not failed:await walk11()
			if not failed:await walk12()
		if side_id()==3:
			if not failed:await hearings()
			if not failed:await birch17()
			if not failed:await debt18()
			if not failed:await post19()
			if not failed:await orders20()
		if not failed:await reach34()
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("SIDEWAYS34 ",side_id()," traces=",traces34," touches=",buttons," transfers=",exports," distance=",walked," views=",visits34," failed=",failed)
	quit(int(failed or traces34.size()!=8 or traces34.slice(0,4)==traces34.slice(4)))
