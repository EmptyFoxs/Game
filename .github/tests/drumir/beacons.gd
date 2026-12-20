extends SceneTree

# The game itself owns the scenes, saves, controls, rewards and combat callbacks.
# Long crossings are covered by routes.gd. Here we jump between islands and
# walk from the real lily to the spring on the game's own navigation grid.
var g
var w
var t
var scene
var save=""
var checks:=0
var failed:=[]
var capture:=OS.get_environment("CAPTURE")

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("go")

func check(ok:bool,what:String)->bool:
	checks+=1
	if not ok:
		if what not in failed:printerr("FAIL ",what)
		failed.append(what)
	return ok

func finish():
	print("BEACONS | pass=",failed.is_empty()," checks=",checks," errors=",failed)
	quit(0 if failed.is_empty() else 1)

func load_world(resume:=false):
	if resume:
		g.queue_free()
		await process_frame
	g=scene.instantiate()
	g.save_path=save
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	if resume:g.command("continue")
	else:
		g.command("enter")
		g.command("world_open")
	await process_frame
	w=g.wild
	t=w.tales
	check(w.active and g.page=="","open world loaded")

func step(n:int):
	for j in n:
		if g.page!="":return
		g.step(1./30.)

func snap(name:String):
	if capture.is_empty():return
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(capture+"/"+name+".png")

func tap(cmd:String):
	await process_frame
	await process_frame
	var hud=g.hud
	if not check(hud.zones.has(cmd),"visible "+cmd):return
	var box:Rect2=hud.zones[cmd]
	check(Rect2(Vector2.ZERO,hud.size).encloses(box),"on screen "+cmd)
	hud.press(1,box.get_center())
	hud.lift(1)

func choose(action:String):
	var keys=[]
	for item in t.book.options(t):keys.append(item[0])
	if check(g.page=="tale" and action in keys,"choice "+action+" at "+t.here+" in "+str(keys)):
		g.command("tale_"+action)

func visit(key:String,action:=""):
	if not check(g.page=="","free before "+key):return
	var p:Vector2=t.point(key)
	w.enter(p)
	await process_frame
	step(2)
	w.refresh()
	check(w.data.land(p) and w.region(p)==t.zones[key],"island "+key)
	check(w.pos().distance_to(p)<w.DIST,"reachable "+key)
	if not check(w.focus=="t_"+key,"focus "+key+" got "+w.focus):return
	g.command("world_use")
	check(g.page=="tale" and t.here==key,"dialogue "+key)
	if not action.is_empty():choose(action)

func guardian(i:int):
	w.enter(w.packs.lair(i))
	await process_frame
	step(16)
	for f in g.foes:
		if not f.dead and f.pack.key=="b%d/0"%i:
			g.damage_foe(f,100000.,Vector2.ZERO,true)
			break
	check(w.packs.guardian_defeated(i),"guardian defeated "+str(i))

func go():
	scene=load("res://world.tscn")
	save="user://beacons_"+str(Time.get_ticks_usec())+".cfg"
	await load_world()
	check(t.target()==t.point("post") and not t.voyage.started,"city default")
	g.command("tale_log")
	await tap("tale_sea")
	check(t.target()==t.point("naya") and t.voyage.selected,"navigator before story")
	await snap("journal-sea")
	await tap("tale_close")
	g.command("site:t_naya")
	step(100)
	if not check(g.page=="tale" and t.here=="naya","walk to navigator"):
		finish()
		return
	await snap("navigator")
	await tap("tale_accept")
	check(t.voyage.started and t.target()==t.point("beacon21"),"accepted")
	g.command("world_map")
	g.command("tale_log")
	await tap("tale_city")
	await tap("tale_close")
	check(g.page=="atlas" and t.target()==t.point("post"),"journal returns to atlas")
	g.command("chart_back")
	await visit("post","vow")
	g.command("tale_log")
	await tap("tale_sea")
	await tap("tale_close")
	await load_world(true)
	check(t.act=="axle" and t.voyage.selected and t.target()==t.point("beacon21"),"parallel progress")
	await visit("beacon26")
	g.command("tale_fleet")
	check(t.voyage.outcome==0 and t.book.options(t).is_empty(),"finale locked")
	g.command("tale_close")
	# Preserve a real save for the alternate decision without replaying the city.
	var checkpoint:=ConfigFile.new()
	check(checkpoint.load(save)==OK,"save before rescue")
	await visit("beacon21","cargo")
	check(not t.active("t_skiff") and t.target()==t.point("cargo"),"only cargo available")
	await visit("cargo")
	var coins:int=g.town.data.silver
	choose("pull")
	check(t.lit(21) and g.town.data.silver==coins+95 and not t.active("t_cargo"),"cargo reward")
	check(checkpoint.save(save)==OK,"restore alternate branch")
	await load_world(true)
	await visit("beacon21","skiff")
	await load_world(true)
	check(t.voyage.rescue=="skiff" and t.target()==t.point("skiff") and not t.active("t_cargo"),"rope persists")
	await visit("skiff","pull")
	var pearls:int=g.gear.pearls
	g.command("tale_pull")
	check(t.lit(21) and g.gear.pearls==pearls and pearls==1 and not t.active("t_skiff"),"first lamp exactly once")
	await visit("beacon21")
	check(t.book.options(t).is_empty(),"lit lamp has no rewards")
	g.command("tale_close")
	g.command("tale_log")
	check(t.book.options(t).size()==4,"four open tasks")
	await snap("journal-routes")
	await tap("tale_port23")
	check(t.target()==t.point("prism_w"),"tracking glass out of order")
	await visit("prism_e","prism")
	await load_world(true)
	check(t.voyage.prisms==2 and t.target()==t.point("prism_w"),"eastern prism first")
	await visit("prism_w","prism")
	await visit("beacon23","purple")
	check(not t.lit(23) and not t.hint.is_empty(),"incorrect pigment")
	choose("green")
	check(t.lit(23) and t.target()==t.point("beacon22"),"next unfinished lamp")
	await visit("beacon22")
	await snap("dials")
	choose("gear_a")
	await load_world(true)
	check(t.voyage.wheels==Vector2i(3,5),"dials saved")
	await visit("beacon22","gear_a")
	choose("gear_b")
	check(t.lit(22) and t.voyage.count()==3,"mechanism solved")
	await visit("beacon24","garden")
	await visit("bloom","pluck")
	step(550)
	check(t.voyage.garden==1 and t.target()==t.point("bloom"),"failed run can retry")
	await visit("bloom","pluck")
	step(30)
	var left:float=t.voyage.expiry-w.travel_time
	g.save_game()
	await load_world(true)
	check(absf(t.voyage.expiry-w.travel_time-left)<.02 and t.target()==t.point("dew"),"countdown preserved")
	g.command("site:t_dew")
	step(510)
	if not check(t.here=="dew" and g.page=="tale","reachable in time"):
		finish()
		return
	choose("water")
	await visit("beacon24","flower")
	check(t.lit(24) and t.target()==w.packs.lair(25),"target guardian")
	await guardian(25)
	await load_world(true)
	check(t.target()==t.point("beacon25"),"defeat counts before visiting tower")
	await visit("beacon25","fang")
	check(t.voyage.count()==5 and t.target()==t.point("beacon26"),"sixth unlocked")
	await visit("beacon26")
	g.command("tale_both")
	check(t.voyage.outcome==0 and t.here=="beacon26","secret ending locked")
	choose("hunt")
	await load_world(true)
	check(t.target()==w.packs.lair(26),"optional hunt persists")
	await guardian(26)
	check(t.target()==t.point("beacon26"),"return to last lamp")
	await load_world(true)
	check(checkpoint.load(save)==OK,"save before final choice")
	for which in ["fleet","boats","both"]:
		if which!="fleet":
			check(checkpoint.save(save)==OK,"restore before "+which)
			await load_world(true)
		await visit("beacon26")
		if which=="both":await snap("signal-choice")
		pearls=g.gear.pearls
		choose(which)
		g.command("tale_"+which)
		check(t.lit(26) and t.voyage.outcome==["","fleet","boats","both"].find(which),"ending "+which)
		check(g.gear.pearls==pearls+3 and t.target()==null and t.here=="naya","single final reward")
		g.command("tale_close")
		await load_world(true)
		check(t.voyage.count()==6 and t.act=="axle" and t.target()==null,"city preserved after "+which)
		coins=g.town.data.silver
		pearls=g.gear.pearls
		await guardian(21)
		check(g.gear.pearls==pearls+2+int(which!="fleet"),"permanent pearl bonus "+which)
		check(g.town.data.silver>=coins+26+(24 if which!="boats" else 0),"guardian income "+which)
	g.command("tale_log")
	await snap("signals-end")
	await tap("tale_city")
	check(t.target()==t.point("axle"),"return to city story")
	finish()
