extends "lantern33.gd"
# Same guard, save slot, touch events and world movement as the indoor route.
func reboot():
	game.trail.speech.stop()
	game.queue_free()
	await process_frame
	await process_frame
	await boot(false)
	await tap("track16_open")
	await tap("track16_read" if t.road.near() else "track16_go")
	advance(1100)

func field_walk(key:String,n:int):
	var id:int=game.hero.get_instance_id()
	await tap("rescue34_"+key if n>1 else "trail_rescue34")
	advance(1100)
	print("RESCUE34 ",n," ",game.page," ",game.wild.pos()," -> ",t.road.point()," marker=",t.road.marker())
	if not failed:
		var it=game.wild.objs[t.road.marker()]
		require(it.node.visible and it.has("prop34")==bool(n%2),"landmark model")
		if n%2:require(it.prop34.mesh.get_surface_count()==1,"single surface")
		for who in [game.hero,it.node]:
			var place:Vector2=game.camera.unproject_position(who.position+Vector3.UP*.86)
			var size:Vector2=game.hud.size
			var end:float=size.x-t.rescue.width34(size)-30.
			require(place.x>36. and place.x<end and place.y>30. and place.y<size.y-64.,"exposed pair "+str(place)+" "+str(size))
		if n==3:
			require(it.prop34.has_node("Master") and it.prop34.has_node("Mel"),"both miners")
		if n==1:
			var old_pos:Vector3=game.hero.position
			await tap("trail_back")
			require(game.page=="" and game.hero.position==old_pos,"look around without advancing")
			await tap("world_use")
			require(t.rescue.stage==1 and t.road.near(),"return to inspection")
	require(game.wild.active and not t.active and t.rescue.stage==n and t.road.near() and game.page=="trail_map" and game.hero.get_instance_id()==id,"walk to "+key)

func outside():
	await tap("trail_map")
	await tap("trail_begin")
	advance(400)
	await tap("buy_leave")
	await tap("track16_open")
	await tap("track16_go")
	advance(1100)
	if not require(t.road.near() and game.page=="trail_map","at cave"):return
	if not require(game.wild.objs.passage0.node.has_node("Approach34") and game.wild.objs.passage0.title=="Разбитые рельсы","rail from road"):return
	await sample("outside")
	await field_walk("rail",1)
	await tap("rescue34_rail")
	game.command("rescue34_smith")
	if not require(t.rescue.stage==1 and t.rescue.marks==1,"cannot skip pipe"):return
	await reboot()
	if not require(t.rescue.stage==1 and t.rescue.marks==1,"rail saved"):return
	await tap("rescue34_pipe")
	await sample("pipe")
	await field_walk("smith",2)
	await tap("rescue34_tracks")
	if not require(t.rescue.stage==2 and t.rescue.wrong,"retry"):return
	await field_walk("drain",3)
	await sample("rescue")
	await field_walk("beam" if answer==0 else "collar",4)
	if not require(t.choice(0)==answer and t.evidence(0)==1,"rescue choice"):return
	if mask:
		await tap("rescue34_hear0")
		await tap("rescue34_hear1")
		await tap("rescue34_open"+str(1-answer))
		if not require(v.doors.result==2,"wrong door"):return
		await tap("rescue34_open"+str(answer))
		if not require(v.doors.result==1,"son"):return
	await field_walk("circle",5)
	await sample("token")
	await tap("rescue34_seal")
	if not require(game.page=="trail_lock","seal"):return
	if mask:
		for cmd in t.lock.solution_commands():await tap(cmd)
	else:
		await tap("lock_skip")
		await tap("lock_confirm")
	if not require(game.page=="trail_reward","reward"):return
	await reboot()
	if game.page=="trail_map":await tap("rescue34_seal")
	if not require(game.page=="trail_reward" and t.choice(0)==answer and t.evidence(0)==1,"pending reward"):return
	var silver:int=game.town.data.silver
	var payout:int=t.silver_reward()
	var p:Vector2=game.wild.pos()
	var id:int=game.hero.get_instance_id()
	await tap("trail_claim")
	game.command("trail_claim")
	require(t.index==1 and t.rescue.stage==0 and game.town.data.silver==silver+payout,"single reward")
	require(game.wild.pos()==p and game.hero.get_instance_id()==id and game.page=="","no rebuild")
	require(t.steps23()[0]==("knock" if answer else "weigh") and t.can_visit_father()==bool(mask),"next opening")
	await reboot()
	require(t.index==1 and t.choice(0)==answer and t.rescue.stage==0 and t.road.near(),"next witness after reboot")

func sample(label:String):
	if job!=2 or OS.get_environment("TALES34_SHOTS")=="" or DisplayServer.get_name()=="headless":return
	root.disable_3d=false
	game.hud.queue_redraw()
	for n in 2:
		await process_frame
		await RenderingServer.frame_post_draw
	var dest:=OS.get_environment("TALES34_SHOTS").path_join(label+".webp")
	require(root.get_texture().get_image().save_webp(dest,false,.92)==OK,"save "+label)
	root.disable_3d=true

func start():
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	root.disable_3d=true
	for cls in [0,1,2]:
		job=cls
		mask=0 if job==0 else 3
		answer=int(job==2)
		profile="user://qa_rescue34_"+PATHS[job]+".cfg"
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
		await boot(true)
		await prologue()
		if not failed:await outside()
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
	print("RESCUE34 ","FAIL" if failed else "PASS"," ",PATHS[job]," touches=",buttons," walked=",snappedf(walked,.1))
	quit(int(failed))
