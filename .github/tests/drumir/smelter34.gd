extends "sideways34.gd"

func side_id()->int:return 2

func entrance6(index:int):
	# Ask the smith along for the hand, let him go before the lock.
	# The pointing finger must still be there after he has left.
	if branch==0 and index in [42,43]:
		await tap("company23")
		await tap("company23_view2")
		await tap("company23_add2" if index==42 else "company23_drop2")
		await tap("company23_back")
		if not require((2 in t.company.party)==(index==42),"smith joins and leaves"):return
		if index==43 and not require(t.mines.smith43,"smith's evidence is permanent"):return
	await super.entrance6(index)

func venture(b:bool):
	await breath41(b)
	if not failed:await wheel42(b)
	if not failed:await hand43(b)
	if not failed:await works44(b)

func breath41(b:bool):
	if failed:return
	var room=t.mines.room
	await scene5(room.DOOR)
	if failed:return
	game.update_camera(1.)
	if not require(game.camera.near>5. and t.mines.forest_near>0.,"clear the near roof"):return
	for at in room.CLOTH+room.PORTS:
		if not require(game.camera.is_position_in_frustum(game.floor_pos(t.road.point())+at),"no clipping at the furnace"):return
	if b:
		await press5("undress",room.COATS)
		await turn9([room.CLOTH[0],room.CLOTH[0]+room.RISE],true)
		if not require(room.data.off==0 and room.site(t).get_node("Worker0").visible,"cancel loop"):return
		await turn9([room.CLOTH[1],room.CLOTH[1]+room.RISE])
		await reboot()
		if failed:return
		room=t.mines.room
		if not require(room.data.off==2 and not room.site(t).get_node("Worker1").visible,"second worker went outside"):return
		await view34("aprons")
		await turn9([room.CLOTH[0],room.CLOTH[0]+room.RISE])
	else:
		await press5("valves",room.FLUES)
		await press5("cap0",room.FLUES)
		if not require(room.data.plug==0,"blast pushes plug out"):return
		for i in 155:room.tick34(t,1./60.)
		if not require(room.quiet(0) and not room.quiet(1),"breath reversal"):return
		await press5("cap0",room.FLUES)
		await reboot()
		if failed:return
		room=t.mines.room
		if not require(room.data.plug==1 and room.site(t).get_node("Plug0").visible,"plug retained"):return
		await press5("pace",room.FLUES)
		await press5("step",room.FLUES)
		await view34("nozzles")
		await press5("cap1",room.END)
	await scene5(room.END)
	if not require(room.site(t).has_node("Closed" if b else "Grinding"),"furnace trace"):return
	await view34("kiln")
	await advance_story(40,int(b))
	if not require(game.camera.near<1. and t.mines.forest_near<0.,"restore lens after furnace"):return

func wheel42(b:bool):
	var room=t.mines.room
	await scene5(room.AXLE)
	if failed:return
	for i in 20:room.tick34(t,1./60.)
	if not require(absf(room.site(t).get_node("Wheel").rotation.z)>.21,"live drive"):return
	if b:
		await press5("choir",room.CHOIR)
		await press5("voice0",room.CHOIR)
		if not require(room.data.voices==0,"wrong singer"):return
		await press5("voice1",room.CHOIR)
		await reboot()
		if failed:return
		room=t.mines.room
		if not require(room.site(t).get_node("Voice1").visible,"first voice kept"):return
		await press5("voice0",room.CHOIR)
		await view34("singers")
		await press5("voice2",room.END)
	else:
		await press5("wedge",room.WEDGE)
		await press5("work",room.WEDGE)
		if not require(not room.can_drag(),"wrong call"):return
		await press5("home",room.WEDGE)
		for i in 225:room.tick34(t,1./60.)
		if not require(not room.can_drag(),"tooth moved on"):return
		await press5("wait",room.WEDGE)
		await press5("home",room.WEDGE)
		for i in 249:room.tick34(t,1./60.)
		await turn9([room.MALLET,room.SOCKET],true)
		if not require(room.can_drag() and room.site(t).get_node("Gift").position==room.MALLET,"no rush and cancellation"):return
		await view34("wedge")
		await turn9([room.MALLET,room.SOCKET])
	await scene5(room.END)
	if not require(room.site(t).has_node("Lip" if b else "Gift"),"golem or wedge"):return
	await view34("wheel")
	await advance_story(41,int(b))

func hand43(b:bool):
	var room=t.mines.room
	await scene5(room.FIST)
	if failed:return
	if b:
		await press5("bell",room.CHIME)
		await press5("note1",room.CHIME)
		if not require(room.data.heard==0,"wrong first note"):return
		await press5("note0",room.CHIME)
		await press5("note1",room.CHIME)
		await reboot()
		if failed:return
		room=t.mines.room
		if not require(room.data.heard==2 and room.site(t).get_node("Tick1").visible,"ticking saved"):return
		await press5("note1",room.CHIME)
		await view34("chime")
		await press5("note0",room.END)
	else:
		await press5("ember",room.HEAT)
		await turn9([room.handle(),room.KNUCKLES[2],room.goal()])
		if not require(not room.data.link,"off the rail"):return
		for i in 2:await turn9([room.handle(),room.goal()])
		await reboot()
		if failed:return
		room=t.mines.room
		if not require(room.data.link==2 and room.site(t).get_node("Heat2").visible,"hot hinge saved"):return
		await view34("coal")
		for i in 2:await turn9([room.handle(),room.goal()])
	await scene5(room.END)
	if failed:return
	var smith:bool=2 in t.company.party
	await reboot()
	if failed:return
	room=t.mines.room
	if not require(smith==(not b) and t.mines.smith43==smith and room.site(t).has_node("West" if smith else "Sunset") and room.site(t).has_node("SpringKey"),"smith's promise"):return
	await view34("west")
	await advance_story(42,int(b))

func gate44():
	# Play the third ending on an exact duplicate of the earned profile.
	var original:=profile
	var copy:=ConfigFile.new()
	profile="user://qa_shift44_spare.cfg"
	if not require(copy.load(original)==OK and copy.save(profile)==OK,"copy before freeing crew"):return
	game.save_path=profile
	var room=t.mines.room
	await turn9([room.START]+room.STEPS)
	await scene5(room.END)
	if failed:return
	if not require(t.choice(43)==1 and room.site(t).has_node("Seal"),"gate sealed"):return
	await view34("seal")
	var main_traces=traces34
	traces34=[]
	await advance_story(43,1)
	if not require(traces34==[1] and t.forge32.wall_bonus(10)==0. and game.wild.objs.passage43.mine_trace34.has_node("Seal"),"spare outcome"):return
	traces34=main_traces
	game.queue_free()
	await process_frame
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	profile=original
	await boot(false)
	await tap("track16_open")
	await tap("track16_read" if t.road.near() else "track16_go")
	advance(1100)
	await scene5(t.mines.room.TURN)
	require(t.choice(43)<0 and t.forge32.outcome<0 and not t.forge32.pending,"original profile untouched")

func works44(b:bool):
	var room=t.mines.room
	await scene5(room.KEYS)
	if failed:return
	await press5("gate",room.TURN)
	await turn9([room.START,room.STEPS[3]])
	if not require(room.stage==room.TURN and t.choice(43)<0,"no shortcut"):return
	if not b:
		await gate44()
		if failed:return
		room=t.mines.room
	await press5("back",room.KEYS)
	await press5("signal" if b else "core",room.TURN)
	await turn9([room.START]+room.STEPS,true)
	if not require(t.choice(43)<0 and not t.forge32.pending,"turn cancelled"):return
	if not b:await view34("turn")
	await turn9([room.START]+room.STEPS)
	if b:
		await scene5(room.LAMPS)
		await press5("fire2",room.LAMPS)
		await press5("fire0",room.LAMPS)
		await reboot()
		if failed:return
		room=t.mines.room
		if not require(room.data.fires==5 and not t.forge32.pending and not room.site(t).get_node("Flame1").visible,"one lamp left"):return
		await view34("signal")
		await press5("fire1",room.END)
	await scene5(room.END)
	if failed:return
	var result:=2 if b else 0
	if not require(t.forge32.pending and t.forge32.outcome<0 and room.site(t).has_node("Keys" if b else "ColdCore"),"workshop pending"):return
	await view34("owners")
	await advance_story(43,result)
	if failed:return
	require(t.forge32.outcome==result and not t.forge32.pending and t.forge32.wall_bonus(10)==(18. if b else -18.),"forge settled once")
	require(t.mines.smith43==(not b) and not t.company.has(2) and game.wild.objs.passage42.mine_trace34.has_node("Sunset" if b else "West"),"smith's memory after departure")
