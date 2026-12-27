extends SceneTree
# Same source script, same seed and poses in both checkouts. Time of day,
# focus and exposure are recorded for pairwise checks after download.
var g
var output:=OS.get_environment("SHOT_OUTPUT")
var count:=0
var bad:=0
var mode:=3

func _initialize():
	OS.set_environment("ECHO_QA","1")
	run.call_deferred()

func take(id:String,center:Vector3,offset:Vector3,ui:=false):
	if not ui:
		g.watch.elapsed=528. if g.stage==1 and not g.wild.active else fposmod(240.-192.-g.wild.travel_time,480.)
		if "bridge28" in g and g.stage==1 and not g.wild.active:g.bridge28._forecast(0.,true)
		g.watch.tick(.001)
		if g.wild.active:g.wild.climate._forecast(0.,true)
		g.camera.position=center+offset
		g.camera.look_at(center)
		g.tune_rendering()
	for i in 3:
		await process_frame
		if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
	var env=g.camera.environment if g.camera.environment else g.get_world_3d().environment
	if output!="":
		var frame:=root.get_texture().get_image()
		if frame.save_webp(output+"/"+id+".webp",false,.94)!=OK:bad+=1
	print("PAIR28 ",id," ",JSON.stringify([str(g.camera.transform),g.camera.fov,g.sun.light_energy,str(g.sun.rotation),env.tonemap_exposure,env.tonemap_white,g.detail_quality(),g.display16.shadow_mode]))
	print("COST28 ",id," ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," ",OS.get_static_memory_usage())
	count+=1


# Only the preview branch has these interactions. Arrange the starting clock
# and location, then use the game's own lamp, dialogue, knot and rest code.
func return_shots(choice:int):
	var w=g.wild
	var a=w.wander
	a.fresh()
	w.travel_time=0.
	g.watch.elapsed=188.
	w.enter(a.POINTS[1]+Vector2(1.7,.3))
	w.use()
	g.command("wander28_back")
	w.enter(a.POINTS[2]+Vector2(1.65,.3))
	w.use()
	g.command("wander28_inn" if choice==1 else "wander28_road")
	g.command("wander28_back")
	g.watch.elapsed+=340.
	var id:=2-choice
	w.enter(a.POINTS[id]+Vector2(1.7,.3))
	w.use()
	if not a.reunion.audience(a):
		push_error("Missing reunion %d"%choice)
		bad+=1
		return
	for i in 18:await process_frame
	await take("ferrymen" if choice==1 else "hikers",Vector3.ZERO,Vector3.ZERO,true)
	for j in 3+a.reunion.party.size():g.command("wander28_next")
	g.command("wander28_arrow" if choice==1 else "wander28_secret")
	g.command("wander28_back")
	w.enter(a.POINTS[1-id]+Vector2(1.7,.3))
	w.use()
	for i in 3:
		if i==1 and choice==2:await take("knot",Vector3.ZERO,Vector3.ZERO,true)
		g.command("wander28_left" if a.reunion.pattern(choice)[i]=="Л" else "wander28_right")
	if not a.reunion.tied:
		push_error("Incomplete knot")
		bad+=1
	g.command("wander28_back")
	if choice==1:
		g.hud.get_parent().hide()
		g.hero.hide()
		await take("arrow",g.floor_pos(a.POINTS[0])+Vector3(-.2,1.05,0),Vector3(1.22,1.1,4.52))
		g.hero.show()
		g.hud.get_parent().show()
	else:
		g.hud.get_parent().hide()
		g.hero.hide()
		await take("blue",g.floor_pos(a.POINTS[1])+Vector3(.32,1.08,-.14),Vector3(2.42,1.53,5.29))
		g.hero.show()
		g.hud.get_parent().show()

func weather_shots():
	var w=g.wild
	g.hud.get_parent().hide()
	for zone in [9,11]:
		w.travel_time=0.
		w.enter(w.center(zone)+w.START)
		g.aim(g.hero,Vector2(.08,1.))
		for i in 45:g.hero.pose(1./60.,"idle",0.)
		var climate:Vector3=g.hero.cape28.exposure
		if (climate.z if zone==9 else climate.y)<.2:
			push_error("Missing cape weather")
			bad+=1
		await take("rain" if zone==9 else "snow",g.hero.position+Vector3.UP*1.1,Vector3(-1.68,.74,-3.69))

	for zone in [7,11,9]:
		w.travel_time=0.
		w.enter(w.center(zone)+Vector2(-37.,-5.))
		g.move_dir=Vector2.RIGHT*.52
		for i in 120:g.step(1./60.)
		g.move_dir=Vector2.ZERO
		if not w.climate.tracks or w.climate.tracks.stamps<4:
			push_error("Missing footfalls %d"%zone)
			bad+=1
		var point:Vector3=g.floor_pos(w.pos()-Vector2(1.7,0.),.60)
		await take({7:"sand",11:"frost",9:"mud"}[zone],point,Vector3(-1.32,3.8,3.45))

func river_pair():
	var w=g.wild
	var origin:=Vector2(-23.,-8.2)
	var spin:=Basis(Vector3.UP,-.41)
	w.travel_time=0.
	g.watch.elapsed=48.
	w.enter(origin+Vector2(1.4,2.2).rotated(.41))
	g.hero.hide()
	if "wander" in w:w.wander.grotto.update(w,0.)
	await take("river",g.floor_pos(origin)+spin*Vector3(0,2.41,-.75),spin*Vector3(2.31,2.4,13.7))
	g.hero.show()

func water_story(route:int):
	var w=g.wild
	var a=w.wander
	var src=a.grotto
	a.fresh()
	w.travel_time=0.
	for i in range(10,190):
		if w.climate._weather(i,0).x>.6:
			w.travel_time=float(i)
			break
	g.watch.elapsed=fposmod(48.-w.travel_time,480.)
	w.enter(src.point(1.4,2.2))
	g.hud.get_parent().show()
	w.use()
	if a.scene!=6 or not src.runs(a):
		push_error("Missing bowls")
		bad+=1
		return
	for cmd in ["fill","pour","fill","pour","drain","pour","fill","pour"]:
		g.command("wander28_"+cmd)
		if route==1 and cmd=="drain":
			await take("bowls",Vector3.ZERO,Vector3.ZERO,true)
	if not src.opened:
		push_error("Spillway blocked")
		bad+=1
		return
	src.update(w,1.)
	g.command("wander28_back")
	w.travel_time=0.
	g.watch.elapsed=48.
	w.enter(src.point(0.,-2.2))
	if route==1:
		g.hud.get_parent().hide()
		g.hero.hide()
		src.update(w,0.)
		var spin:=Basis(Vector3.UP,src.ANGLE)
		await take("diverted",g.floor_pos(src.ORIGIN)+spin*Vector3(0.,1.43,-.74),spin*Vector3(.88,1.1,10.95))
		g.hero.show()
		g.hud.get_parent().show()
		g.aim(g.hero,Vector2(.44,-.92))
		src.update(w,.02)
		g.update_camera(1.)
		await take("inside",Vector3.ZERO,Vector3.ZERO,true)
	w.use()
	g.command("wander28_read")
	if route==1:await take("linen",Vector3.ZERO,Vector3.ZERO,true)
	g.command("wander28_give" if route==1 else "wander28_keep")
	if src.choice!=route:
		push_error("Missing decision")
		bad+=1
		return
	src.update(w,1.)
	g.command("wander28_back")
	w.enter(a.POINTS[2-route]+Vector2(1.72,.35))
	w.use()
	g.command("wander28_source")
	if a.scene!=8:
		push_error("Missing Domna")
		bad+=1
		return
	for i in 12:await process_frame
	if route==1:
		await take("domna",Vector3.ZERO,Vector3.ZERO,true)
	else:
		g.hud.get_parent().hide()
		var crop:Node3D=src.channel_at(a)
		await take("flax",crop.global_position+Vector3(.12,.95,.02),Vector3(-1.69,1.19,4.87))
		g.hud.get_parent().show()
	g.command("wander28_back")

func log_pair():
	var w=g.wild
	w.travel_time=0.
	g.watch.elapsed=48.
	w.enter(Vector2(-48,-31.6))
	g.hero.hide()
	if "wander" in w:w.wander.village.update(w,0.)
	# Absolute targets, including height, also work in the old empty clearing.
	await take("village",Vector3(-47.7,3.06,-36.2),Vector3(7.46,2.52,12.42))
	await take("yard",Vector3(-38.,2.05,-37.5),Vector3(3.21,3.22,9.73))
	g.hero.show()

func copper_story(route:int):
	var w=g.wild
	var a=w.wander
	var v=a.village
	var home:=Vector2(-48,-37)
	a.fresh()
	w.travel_time=0.
	g.watch.elapsed=48.
	a.grotto.opened=true
	a.grotto.large=4
	a.grotto.choice=route
	g.hud.get_parent().show()
	w.enter(home)
	v.update(w,.02)
	g.update_camera(1.)
	if route==1:await take("room",Vector3.ZERO,Vector3.ZERO,true)
	w.enter(home+Vector2(-1.3,-.74))
	w.use()
	for hole in ["eye0","eye2","eye1","eye2"]:
		g.command("wander28_"+hole)
		if route==1 and hole=="eye1":await take("seam",Vector3.ZERO,Vector3.ZERO,true)
	g.command("wander28_back")
	w.enter(home+Vector2(1.28,-1.15))
	w.use()
	if route==1:await take("mould",Vector3.ZERO,Vector3.ZERO,true)
	g.command("wander28_reverse")
	g.command("wander28_back")
	w.enter(home+Vector2(2.42,4.51))
	w.use()
	g.command("wander28_brake")
	if route==1:await take("bell",Vector3.ZERO,Vector3.ZERO,true)
	g.command("wander28_sail" if route==1 else "wander28_cart")
	if v.ending!=route:
		push_error("Missing workshop signal")
		bad+=1
		return
	g.command("wander28_back")
	g.hud.get_parent().hide()
	g.hero.hide()
	v.update(w,.02)
	await take("sail" if route==1 else "fish",v._root.global_position+Vector3(.34,4.42,.84),Vector3(3.07,1.66,10.06))
	g.hero.show()
	g.hud.get_parent().show()
	g.watch.elapsed+=480.
	w.enter(a.POINTS[2-route]+Vector2(1.55,.65))
	w.use()
	g.command("wander28_family")
	g.command("wander28_kin_next")
	if route==2:
		g.command("wander28_join")
		g.command("wander28_kin_next")
	for i in 12:await process_frame
	if a.scene!=12 or not v.reunited(a) or v.beat!=(1 if route==1 else 3):
		push_error("Family not reunited")
		bad+=1
		return
	await take("together" if route==1 else "journey",Vector3.ZERO,Vector3.ZERO,true)
	g.command("wander28_back")

func pier_pair():
	var w=g.wild
	w.travel_time=0.
	g.watch.elapsed=48.
	w.enter(Vector2(-239.4,11.1))
	g.hero.hide()
	w.places.set_focus(Vector2(10000.,10000.))
	await take("landing",Vector3(-245.94,2.34,16.1),Vector3(4.6,3.7,10.5))
	await take("huts",Vector3(-234,2.67,4),Vector3(1.7,4.73,14.6))
	g.hero.show()

func fishing_story(route:int):
	var w=g.wild
	var a=w.wander
	a.fresh()
	w.travel_time=0.
	g.watch.elapsed=48.
	g.hud.get_parent().show()
	if route<3:
		a.village.evidence=3
		a.village.ending=route
		a.village.day=1
	var shore=a.pier
	w.enter(Vector2(-241.25,15.5))
	w.use()
	var buttons:Array=[[],["cloth","port","port","port","starboard","starboard","starboard","port"],
		["iron","pin0","pin2"],["rope","ahead","west","ahead","east","ahead"]][route]
	for i in buttons.size():
		g.command("wander28_pier_"+buttons[i])
		if i==1:
			await take(["","sheet","clamps","float"][route],Vector3.ZERO,Vector3.ZERO,true)
	if a.scene!=13 or shore.repair!=route:
		bad+=1
		push_error("Repair "+str(route))
		return
	g.command("wander28_back")
	if route==3:return
	if route==1:
		g.hud.get_parent().hide()
		g.hero.hide()
		w.places.set_focus(Vector2(10000.,10000.))
		await take("wings",Vector3(-246,2.34,16.2),Vector3(-5.4,3.15,10.5))
		g.hero.show()
		g.hud.get_parent().show()
	w.enter(Vector2(-232.22,9.2))
	w.use()
	for i in 27:shore.update(w,1./60.)
	if route==1:await take("lenka",Vector3.ZERO,Vector3.ZERO,true)
	g.command("wander28_pier_count")
	g.command("wander28_back")
	w.enter(Vector2(-238,9.65))
	w.use()
	g.command("wander28_pier_feather")
	if route==1:await take("letter",Vector3.ZERO,Vector3.ZERO,true)
	g.command("wander28_back")
	w.enter(Vector2(-232.22,9.2))
	w.use()
	g.command("wander28_pier_"+("flag" if route==1 else "pair"))
	if shore.answer!=route:
		bad+=1
		push_error("Letter "+str(route))
		return
	g.command("wander28_back")
	g.watch.elapsed+=480.
	shore.update(w,.02)
	w.use()
	for i in 46:shore.update(w,1./60.)
	if not shore.boy.nina or not shore.boy.nina.visible:
		bad+=1
		push_error("Sister "+str(route))
		return
	if route==1:
		g.hud.get_parent().hide()
		await take("sleeves",Vector3(-246,2.84,16.2),Vector3(4.3,1.34,9.32))
		g.hud.get_parent().show()
	else:await take("siblings",Vector3.ZERO,Vector3.ZERO,true)
	g.command("wander28_back")

# Use a uniform heading profile in both checkouts. Only the inputs are
# prescribed. The actual helmsman, ship, water and effects run at 60 Hz.
func sea_clock(origin:Vector2,rain:bool)->float:
	var w=g.wild
	var zone:int=w.biome(w.region(origin))
	for t in range(2,480):
		var wet:float=w.climate._weather(t,zone).x
		if (wet>.74 if rain else wet<.001):return float(t)
	push_error("No weather window at "+str(origin))
	bad+=1
	return 0.

func frame_at(id:String,center:Vector3,offset:Vector3):
	g.camera.position=center+offset
	g.camera.look_at(center)
	g.tune_rendering()
	await take(id,center,offset,true)

func crossing():
	for t in [528.,248.,1008.]:
		if t!=528. and not "bridge28" in g:continue
		g.watch.elapsed=t-g.wild.travel_time
		g.watch.tick(.001)
		if "bridge28" in g:
			g.bridge28._forecast(0.,true)
			g.bridge28._follow()
		var id:String={528.:"bank",248.:"banknight",1008.:"bankrain"}[t]
		await frame_at(id,Vector3(3.46,.44,2.3),Vector3(3.25,2.34,4.6))
	g.watch.elapsed=48.

func voyage(id:String,kind:int,night:=false,rain:=false):
	var w=g.wild
	var start:=Vector2(-278.,21.2)
	var pos:=start
	var dt:=1./60.
	g.stable.levels[3+kind]=0
	g.stable.ship=kind
	var age:=92.*dt
	w.travel_time=sea_clock(start,rain)-age
	g.watch.elapsed=fposmod((248. if night else 48.)-w.travel_time-age+.001,480.)
	w.enter(start)
	w.places.set_focus(Vector2(10000.,10000.))
	var heading:=Vector2.UP
	for i in 92:
		w.travel_time+=dt
		heading=Vector2.UP.rotated(maxf(i-60,0.)*.044)
		pos+=heading*.12
		g.hero.position=Vector3(pos.x,0.,pos.y)
		g.aim(g.hero,heading)
		g.state="run"
		w.sea.update(g,pos,true,dt)
		if w.data.land(pos):
			push_error("Capture crossed land")
			bad+=1
			return
	w.climate._forecast(0.,true)
	w.climate._follow()
	print("SEA28 ",id," ",pos," ",g.watch.clock()," rain ",w.climate._rain)
	if rain!=(w.climate._rain>.74) or night!=g.watch.night():
		bad+=1
		push_error("Wrong weather "+id)
	var center:Vector3=g.hero.position+Vector3(-.98,.44+kind*.22,1.22)
	var offset:=Vector3(-2.5,6.54,-6.98)*(1.+kind*.096)
	await frame_at(id,center,offset)
	if id!="helm" or not "wander" in w:return
	g.state="idle"
	for i in 102:
		w.travel_time+=dt
		w.sea.update(g,pos,true,dt)
		if i==23:await frame_at("coast",center,offset)
	if w.sea.wake.visible or w.sea.spray.multimesh.visible_instance_count!=0:
		push_error("Wake while drifting")
		bad+=1
	await frame_at("still",center,offset)

func sea_views():
	var w=g.wild
	g.hud.get_parent().hide()
	await voyage("helm",0)
	await voyage("moon",0,true)
	await voyage("squall",0,false,true)
	if "wander" in w:
		await voyage("cutter",1)
		await voyage("dragon",2)
		g.quality=0
		g.tune_rendering()
		await voyage("simple",0)
		g.quality=mode
		g.tune_rendering()
		g.stable.ship=0
		g.hero.hide()
		var base:=Vector2(-239.4,11.1)
		for n in 3:
			w.travel_time=sea_clock(base,n==2)
			g.watch.elapsed=fposmod((248. if n==1 else 48.)-w.travel_time,480.)
			w.enter(base)
			g.hero.hide()
			w.places.set_focus(Vector2(10000.,10000.))
			w.climate._forecast(0.,true)
			w.climate._follow()
			var key:String=["piles","midnight","drizzle"][n]
			print("SEA28 ",key," ",g.watch.clock()," rain ",w.climate._rain)
			await frame_at(key,Vector3(-245.65,.29,17.17),Vector3(-2.55,2.98,5.7))
		g.hero.show()
	g.stable.ship=0
	w.travel_time=0.
	g.watch.elapsed=48.
	w.enter(Vector2(-239.4,11.1))

func run():
	seed(878)
	g=load("res://world.tscn").instantiate()
	g.save_path="user://gallery28_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.job=0
	g.draft.preset()
	g.draft.race=0
	g.draft.dye=0
	g.command("enter")
	g.hud.get_parent().hide()
	g.display16.adaptive=false
	g.display16.shadow_mode=2
	g.quality=mode
	g.display16.reset()
	g.tune_rendering()
	g.quest_taken=true
	g.watch.elapsed=528.
	g.spawn_stage(1)
	g.hero.position=Vector3(0,0,6.65)
	g.aim(g.hero,Vector2(.08,1.))
	for k in 6:g.hero.pose(.016,"idle",0.)
	var center:Vector3=g.hero.position+Vector3.UP*1.1
	await take("hero",center,Vector3(1.33,.32,4.32))
	await take("cape",center,Vector3(-1.88,.52,-4.13))
	await crossing()
	g.spawn_stage(0)
	for id in [0,2]:
		var f=g.foes[id].node
		g.aim(f,Vector2(.05,1.))
		f.pose(.016,"idle",0.)
		await take("scout" if id==0 else "archer",f.position+Vector3.UP*1.05,Vector3(1.18,.5,4.27))
	g.spawn_stage(3)
	var b=g.foes[0].node
	g.aim(b,Vector2(.05,1.))
	b.pose(.016,"idle",0.)
	await take("boss",b.position+Vector3.UP*1.45,Vector3(2.,.65,5.75))
	g.town.last_position=Vector2(16.,1.)
	g.spawn_stage(0,true)
	await take("gate",Vector3(16,1.25,-2.65),Vector3(3.,4.7,9.3))
	seed(117)
	g.wild.enter(g.wild.center(4)+Vector2(-48,0))
	await take("forest",g.hero.position+Vector3(0,1.,-2.),Vector3(4.,4.1,7.3))
	await take("meadow",g.hero.position+Vector3(.2,.8,-1.23),Vector3(1.58,1.45,4.21))
	await river_pair()
	await log_pair()
	await pier_pair()
	await sea_views()
	if "wander" in g.wild:
		g.wild.enter(Vector2(-25.5,2.))
		g.hud.get_parent().show()
		g.command("world_map")
		await take("chart",Vector3.ZERO,Vector3.ZERO,true)
		g.command("wander28_open")
		await take("walk",Vector3.ZERO,Vector3.ZERO,true)
		g.command("wander28_fire")
		await take("camp",Vector3.ZERO,Vector3.ZERO,true)
		g.command("wander28_wait")
		await take("night",Vector3.ZERO,Vector3.ZERO,true)
		g.command("wander28_back")
		for choice in [1,2]:await return_shots(choice)
		await weather_shots()
		for route in [1,2]:await water_story(route)
		for route in [1,2]:await copper_story(route)
		for route in [1,2,3]:await fishing_story(route)
	g.queue_free()
	await process_frame
	await process_frame
	print("VIEWS28 ",count," errors ",bad)
	quit(int(bad>0))
