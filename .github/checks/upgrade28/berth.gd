extends "../../tests/drumir/shore28.gd"

const PROFILE="user://trail28.cfg"
const LADS=Vector2(-232.22,9.2)
const DOCK=Vector2(-241.25,15.5)

func _initialize():
	OS.unset_environment("ECHO_QA")
	run.call_deferred()

func run():
	var stage:=OS.get_environment("DRUMIR_QA_BERTH")
	var phase:=OS.get_cmdline_user_args()[0]
	var source:=OS.get_environment("DRUMIR_QA_FROM")
	var previous:=phase==source
	if stage.is_empty() or not OS.get_user_data_dir().begins_with(stage+"/"):
		quit(2)
		return
	if source not in ["dev5","dev6","dev7","dev8","dev9","dev10","dev11","dev12"] or phase not in [source,"stable","restart"]:
		quit(2)
		return
	var expected:="0.28.0-"+source if previous else "0.28.0"
	if ProjectSettings.get_setting("application/config/version")!=expected:
		quit(2)
		return
	var prior:=ConfigFile.new()
	if not previous and prior.load(PROFILE)!=OK:
		quit(3)
		return
	root.size=Vector2i(1280,720)
	g=load("res://world.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	w=g.wild
	a=w.wander
	await process_frame
	await process_frame
	verify(g.save_path==PROFILE and g.profiles.selected==0,"normal save slot")
	var port=a.pier
	var v=a.village
	# From dev9 the family reward and today's exchange have been used.
	# A dev11 or dev12 hero is carrying a folded shirt for the repaired landing.
	var parcel:=source in ["dev11","dev12"]
	var trade:=1 if source=="dev9" or parcel else (2 if source=="dev10" else 0)
	if previous:
		verify(not g.has_save and g.page=="create","empty roster at first launch")
		g.draft.preset()
		g.draft.hero_name="Грета"
		g.command("enter")
		g.muted=true
		g.trail.decisions[0]=0
		g.trail.decisions[5]=1
		g.trail.company.party=[1,0]
		g.trail.company.requests=[2,4,0,0,0]
		await press("world_open")
		# Stage a repaired pier and opened cache. Choose the brooches in
		# dialogue, return at dawn and claim the reward in the old build.
		w.enter(LADS)
		port.repair=3
		port.found=true
		port.story=2
		w.refresh()
		await press("world_use")
		await press("wander28_pier_pair")
		await press("wander28_back")
		g.watch.elapsed+=g.watch.DAY
		tick(6)
		await press("world_use")
		await press("wander28_pier_gift")
		await press("wander28_back")
		if trade:
			v.evidence=3
			v.stitches=4
			v.die=3
			v.ending=trade
			v.day=g.watch.day()-1
			v.told=true
			v.promised=3-trade
			v.paid=true
			v.workday=g.watch.day()
		if parcel:
			v.fourth.progress=4
			v.fourth.state=v.fourth.PACKED
		steer(WAY[-2])
	else:
		verify(g.has_save and g.page=="title","resume after installation")
		await press("continue")
		var at:Vector2=prior.get_value("explore","at")
		verify(w.active and w.sail() and w.pos().distance_to(at)<.005 and at.distance_to(WAY[-1])<.7,"same position at sea")
		verify(w.sea.boat.visible and w.sea.wake.track.is_empty(),"no stale wake")
		steer(WAY[-2])
		verify(not w.sail() and not w.sea.boat.visible and w.sea.wake.track.is_empty(),"land and clear foam")
	if trade:
		verify(v.evidence==3 and v.stitches==4 and v.die==3 and v.ending==trade,"workshop clues and signal")
		verify(v.reunited(a) and v.told and v.promised==3-trade and v.paid,"reunion and independent family decision")
		verify(v.workday==g.watch.day() and v.day==v.workday-1,"same day, no additional trade")
	if parcel:
		var delivered:=phase=="restart"
		var state:int=v.fourth.SENT if delivered else v.fourth.PACKED
		verify(v.fourth.state==state and v.fourth.progress==4,"shirt and location at first load")
		verify(port.keepsake.visible==delivered,"no parcel on the boards before delivery")
		if not previous:
			verify(prior.get_value("explore","fourth28",0)==state,"location persisted to disk")
			steer(DOCK)
			w.refresh()
			await press("world_use")
			verify(a.scene==port.DOCK and g.page=="wander28","landing view")
			if not delivered:await press("wander28_pier_deliver")
			await process_frame
			verify(v.fourth.state==v.fourth.SENT and port.keepsake.visible,"parcel on boards")
			verify(not g.hud.zones.has("wander28_pier_deliver"),"no repeat delivery")
			await press("wander28_back")
			steer(WAY[-2])
	elif not previous:
		verify(not v.fourth.state and not v.fourth.progress and v.fourth.fill==[0,0,0],"no invented work for early saves")
	verify(g.trail.company.party==[1,0] and g.trail.company.requests==[2,4,0,0,0],"same companions, order and favours")
	verify(g.build.hero_name=="Грета" and g.muted,"same hero and audio")
	verify(port.repair==3 and port.story==2 and port.found,"rope, story and letter")
	verify(port.answer==2 and port.paid and port.boy._paired and port.boy.nina.visible,"brooches and reward")
	journey_root=w.root
	steer(WAY[-1])
	verify(w.sail() and w.sea.boat.visible and switches==1,"launch again by touch")
	if not previous:verify(not w.sea.wake.track.is_empty(),"new foam after launch")
	g.save_game()
	journey_root=null
	await finish()
	print("BERTH_UPGRADE ",phase," ",checks," checks, ",steps," ticks, failures ",failures)
	quit(int(not failures.is_empty()))
