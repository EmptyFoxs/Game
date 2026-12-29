extends "wheel34.gd"

# Recruit an actual witness before the expedition. This goes through the
# first rescue, then returns to the city by the pause menu. Never seed a party.
var ally:=0
var ready_party:=false

func enter_trail(stage:int):
	if not ready_party:await recruit()
	if failures.is_empty():await super.enter_trail(stage)

func sequence(keys:Array):
	for key in keys:
		if not failures.is_empty():return
		if key is int:tick(key)
		else:await press(key)

func recruit():
	await sequence(["trail_map","trail_begin",400,"trail_offer","trail_begin","trail_map","trail_begin",400,"buy_leave","track16_open","track16_go",1100])
	await sequence(["trail_rescue34",1100,"rescue34_rail","rescue34_pipe","rescue34_smith",1100,"rescue34_drain",1100])
	await sequence(["rescue34_beam" if ally==0 else "rescue34_collar",1100,"rescue34_circle",1100,"rescue34_seal","lock_skip","lock_confirm","trail_claim"])
	if not failures.is_empty():return
	verify(g.trail.choice(0)==ally and g.trail.company.unlocked(g.trail,ally),"recruited by rescue")
	await sequence(["pause","home","trail_map","company23","company23_view"+str(ally),"company23_add"+str(ally),"company23_back","trail_back"])
	ready_party=g.in_city and g.trail.company.party==[ally] and g.page==""
	verify(ready_party,"on duty")

func rescue():
	ready_party=false
	await begin(5+ally,0 if ally==0 else 2)
	if not failures.is_empty():return
	var initial:int=g.town.data.silver
	await hit("ask")
	verify(event.prep==2 and event.helper==ally,"asked chosen companion")
	await picture("helper"+str(ally))
	await hit("free")
	code_check()
	await finish()
	await start()
	await press("continue")
	event=g.wheel34
	verify(event.helper==ally and event.prep==2 and g.trail.company.party==[ally] and event.active(g),"restored agreement")
	if ally==0:
		await go("winch",Wheel.WINCH)
		await hit("crank")
		verify(event.turns==2 and not event.boat and not event.fire,"shield brace")
		await hit("crank")
	else:
		await go("fire",Wheel.FUSE)
		await hit("cut")
		verify(not event.nicked,"duelist cut")
	verify(event.paid and event.outcome==Wheel.BOTH and event.fire and event.boat,"both rescued")
	await picture("rescued"+str(ally))
	verify(g.town.data.silver==initial+29 and g.trail.choice(0)==ally,"one reward and original witness")
	await hit_if_forbidden()
	code_check()
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func run():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	views=OS.get_environment("ALLY34_SHOTS")
	for id in 2:
		ally=id
		await rescue()
		if not failures.is_empty():break
	if not views.is_empty() and DisplayServer.get_name()!="headless":verify(frames==6,"captures")
	print("ALLY34 ",checks," checks ",steps," steps ",frames," captures failures ",failures)
	quit(int(not failures.is_empty()))
