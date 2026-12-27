extends "wander28.gd"

# All movement uses the same touch-down/drag/release events as the lamp route.
# Reloading the game is the only time the world root is allowed to change.
var outside:Node3D
var on_bank:=false
var wet_steps:=0
var terrain=preload("res://wander28/tracks.gd").new()

func tick(n:int):
	super(n)
	if on_bank:
		verify(w.active and outside==w.root and not w.sail() and not g.stable.is_mounted(),"continuous walk across the shallows")
		verify(not w.danger() and w.travel_target==null,"no battle or automatic route at the ford")
		if terrain._ground(w,w.pos())==terrain.Ground.WATER:wet_steps+=1

func site(scene:int):
	w.refresh()
	await process_frame
	for tag in ["site:grotto28_bowls","site:grotto28_cache"]:
		verify(not g.hud.zones.has(tag),"no floating marker "+tag)
	verify(w.focus==("grotto28_bowls" if scene==6 else "grotto28_cache"),"nearby action at "+str(w.pos())+" got "+w.focus)
	await press("world_use")
	verify(g.page=="wander28" and a.scene==scene,"open scene "+str(scene))

func wait_at_camp():
	await press("world_map")
	await press("wander28_open")
	await press("wander28_fire")
	verify(a.scene==3,"rest on the dry approach "+a.note)
	if a.scene==3:await press("wander28_wait")
	await press("wander28_back")

func lamp_walk(lamp:int):
	steer(Vector2(-16,8))
	if lamp==0:return
	await press("world_use")
	await press("wander28_back")
	steer(Vector2(-25.2,2.34))
	await press("world_use")
	await press("wander28_back")
	await wait_at_camp()
	steer(Vector2(-43.2,1.1))
	await press("world_use")
	await press("wander28_inn" if lamp==1 else "wander28_road")
	await press("wander28_back")
	steer(Vector2(-25.2,2.34))
	steer(Vector2(-18.5,2.))
	verify(a.result==lamp and g.watch.night(),"prior lamp choice on foot")

func approach_bowls():
	steer(Vector2(-19,0))
	steer(a.grotto.point(1.4,2.2))
	verify(wet_steps>0,"cross an actual shallow channel before reaching the bowls")
	await site(6)

func try_closed_passage():
	var c=a.grotto
	steer(c.point(0.,1.65))
	var before:Vector2=w.pos()
	verify(not w.clear(before,c.point(0.,-2.2),.36),"shut spillway blocks routing")
	var base:=Vector2(159,g.hud.size.y-157)
	var contact:=InputEventScreenTouch.new()
	contact.index=3
	contact.position=base
	contact.pressed=true
	g.hud._input(contact)
	var drag:=InputEventScreenDrag.new()
	drag.index=3
	for i in 48:
		var aim:Vector2=g.camera.unproject_position(g.floor_pos(c.point(0.,-2.2)))-g.camera.unproject_position(g.hero.position)
		drag.position=base+aim.normalized()*88.
		g.hud._input(drag)
		tick(1)
	contact.position=drag.position
	contact.pressed=false
	g.hud._input(contact)
	tick(4)
	w.refresh()
	verify(w.focus!="grotto28_cache" and not c.opened and c.local(w.pos()).y>-.5 and before.distance_to(w.pos())>.35,"water blocks walking in")
	steer(c.point(0.,1.65))
	steer(Vector2(-19,0))
	steer(Vector2(-16,8))

func test_rear_wall():
	# At the back of the rock the cache is within the normal interaction
	# radius. Even after solving the puzzle it cannot be looted from there.
	var c=a.grotto
	steer(c.point(5.56,2.2))
	steer(c.point(5.56,-5.88))
	steer(c.point(0.,-5.50))
	w.refresh()
	verify(not w.clear(w.pos(),c.point(0.,-3.1),.1),"rear is solid")
	verify(w.pos().distance_to(c.point(0.,-3.1))<w.DIST,"in range behind wall")
	verify(w.focus!="grotto28_cache" and not c.reaches(w,7),"no interaction through the back wall")
	w.use("grotto28_cache")
	verify(g.page=="","cannot force use through stone")
	steer(c.point(5.56,-5.88))
	steer(c.point(5.56,2.2))

func solve(lamp:int):
	var c=a.grotto
	verify(not c.opened and c.choice==0,"unsolved on first eligible visit")
	await press("wander28_pour")
	verify(not a.note.is_empty() and c.small==0 and c.large==0,"empty jug can be retried")
	for action in ["fill","pour","fill","pour","drain","pour","fill","pour"]:
		if lamp==1 and action=="drain":
			await press("wander28_back")
			await transfer_back()
			outside=w.root
			c=a.grotto
			verify(not c.opened and c.small==1 and c.large==5,"recover exact partial solution")
			await site(6)
		verify(not c.opened,"four measures not yet reached")
		await press("wander28_"+action)
	verify(c.opened and c.large==4 and c.choice==0,"exactly four measures open the passage")
	await press("wander28_back")

func save_return(lamp:int,choice:int):
	var at:Vector2=w.pos()
	# This is an ordinary quit/continue, independent of the old save version.
	# Choice and reward should already be on disk before the player leaves.
	if choice==0:g.save_game()
	await finish()
	await start()
	g.command("continue")
	verify(w.active,"resume wilderness from disk")
	outside=w.root
	verify(w.pos().distance_to(at)<.12,"continue at the same place inside the cave")
	verify(a.result==lamp and a.grotto.opened and a.grotto.choice==choice,"retain lamp and spring separately")
	verify(g.hero.visible and w.clear(w.pos(),a.grotto.point(0.,1.65),.37),"clear walk out after reload")
	for i in 2:
		var prop=w.objs["ferry28_"+str(i)].node.get_node_or_null("Spring28")
		verify((prop!=null and prop.is_visible_in_tree())==(choice==2-i),"correct landmark for this choice "+str(i))
		if prop:
			var bell=w.objs["ferry28_2"].node.get_child(0)
			verify(prop.mesh.get_surface_count()>0 and prop.mesh!=bell.mesh,"spring prop distinct from lit bell")

func cache(lamp:int,choice:int):
	var c=a.grotto
	steer(c.point(0.,1.65))
	verify(w.clear(w.pos(),c.point(0.,-2.2),.36),"sluice open on foot")
	var radius:float=g.body_radius(g.hero)
	verify(w.clear(c.point(-5.,1.3),c.point(5.,1.3),radius),"walk across the front of the bowls")
	for edge in [-.9,.9]:
		verify(w.clear(c.point(edge,1.6),c.point(edge,-3.),radius),"room to enter off centre")
	verify(not w.clear(c.point(0.,-2.2),c.point(6.,-2.2),.36) and not w.clear(c.point(0.,-2.2),c.point(-6.,-2.2),.36),"no entry through the rock walls")
	steer(c.point(0.,-2.2))
	if lamp==0:await save_return(lamp,0)
	var flax:int=g.gear.stock(3)
	var silver:int=g.town.data.silver
	await site(7)
	if not failures.is_empty():return
	g.command("wander28_keep")
	verify(a.grotto.choice==0,"read before acting")
	await press("wander28_read")
	verify(g.hud.zones.has("wander28_give") and g.hud.zones.has("wander28_keep"),"decision after reading")
	await press("wander28_give" if choice==1 else "wander28_keep")
	verify(a.grotto.choice==choice and g.gear.stock(3)==flax+1 and g.town.data.silver==silver+7,"one spring reward")
	await press("wander28_back")
	await save_return(lamp,choice)
	if not failures.is_empty():return
	await site(7)
	verify(not g.hud.zones.has("wander28_give") and not g.hud.zones.has("wander28_keep"),"choice remains final")
	g.command("wander28_keep" if choice==1 else "wander28_give")
	verify(a.grotto.choice==choice and g.gear.stock(3)==flax+1 and g.town.data.silver==silver+7,"revisit without duplicate loot")
	await press("wander28_back")
	steer(a.grotto.point(0.,1.65))
	steer(Vector2(-19,0))
	steer(Vector2(-16,8))
	w.refresh()
	verify(w.focus=="ferry28_0" and a.result==lamp,"back on the old road")
	steer(Vector2(-16,-9))
	verify(w.valid(w.pos()),"neighbouring road18 remains reachable")
	steer(Vector2(-16,8))

func walk_to_falls(lamp:int,choice:int):
	path="user://grotto_%d_%d.cfg"%[lamp,Time.get_ticks_usec()]
	await start()
	var quality:int=(lamp*2+choice-1)%4
	g.quality=quality
	g.draft.job=lamp
	g.draft.race=lamp
	g.draft.hero_name=["Яр","Зим","Окт"][lamp]
	g.draft.preset()
	g.command("enter")
	g.muted=true
	await press("world_open")
	tick(6)
	for key in ["grotto28_bowls","grotto28_cache"]:
		g.command("site:"+key)
		verify(w.travel_target==null and g.page=="","no direct location shortcut "+key)
	await lamp_walk(lamp)
	if not failures.is_empty():return
	outside=w.root
	on_bank=true
	wet_steps=0
	if lamp==0:
		await approach_bowls()
		verify(not g.watch.night() and w.climate._rain<.35 and not g.hud.zones.has("wander28_fill"),"closed by day")
		g.command("wander28_fill")
		verify(not a.grotto.opened and a.grotto.large==0 and a.grotto.small==0,"daylight guard")
		await press("wander28_back")
		try_closed_passage()
		await wait_at_camp()
	elif lamp==2:
		await wait_at_camp()
		# Use the actual storm forecast in the first region. No simulated
		# input or hero coordinate is changed when choosing the weather.
		for i in range(10,190):
			if w.climate._weather(i,0).x>.6:
				w.travel_time=float(i)
				break
		w.climate._forecast(0.,true)
	if not failures.is_empty():return
	await approach_bowls()
	if lamp==2:verify(not g.watch.night() and w.climate._rain>.35,"daytime storm")
	else:verify(g.watch.night(),"evening")
	if not failures.is_empty():return
	await solve(lamp)
	if not failures.is_empty():return
	if lamp==1:test_rear_wall()
	if not failures.is_empty():return
	await cache(lamp,choice)
	verify(g.detail_quality()==quality,"preserve graphics mode through restart")
	print("GROTTO28 lamp=",lamp," choice=",a.grotto.choice," quality=",quality," clock=",g.watch.clock()," rain=",w.climate._rain," shallow samples=",wet_steps," returned to ",w.pos())

func run():
	var stored:=ConfigFile.new()
	stored.set_value("explore","spring28",2)
	stored.set_value("explore","jug28",4)
	stored.set_value("explore","cup28",-1)
	stored.set_value("explore","water_day28",4)
	var copy=preload("res://wander28/grotto.gd").new()
	copy.read_save(stored)
	verify(not copy.opened and copy.choice==0 and copy.claimed==-1 and copy.small==0 and copy.large==0,"ignore orphaned incomplete decisions")
	for lamp in 3:
		root.size=[Vector2i(1280,720),Vector2i(2400,1080),Vector2i(1600,900)][lamp]
		for choice in [1,2]:
			await walk_to_falls(lamp,choice)
			on_bank=false
			outside=null
			await finish()
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
			if not failures.is_empty():break
		if not failures.is_empty():break
	terrain.free()
	print("SPRING28 ",checks," checks, ",steps," ticks, failures ",failures)
	quit(int(not failures.is_empty()))
