extends "heroes28.gd"
# Same script, world and controller for the reference and the candidate.
# Keep still cameras locked to the building. For the walk, measure the
# actual play camera and compare only the inputs, route, light and shutter.
const Site=preload("res://wander28/log_site.gd")
const LABELS:=["quiet","sail","copper"]
const STEPS:=240
var sample:=OS.get_environment("SAMPLE")
var movie:=OS.get_environment("PARTY_FILM")=="entry"
var w
var v
var hut
var base:Vector3
var stick:=Vector2.ZERO

func setup(mark:int):
	seed(117)
	g=load("res://world.tscn").instantiate()
	g.save_path="user://shutter28-%d-%d.cfg"%[OS.get_process_id(),Time.get_ticks_usec()]
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.draft.job=0
	g.draft.preset()
	g.command("enter")
	if not g.muted:g.command("sound")
	g.hud.get_parent().hide()
	g.display16.adaptive=false
	g.display16.shadow_mode=2
	g.quality=3
	g.display16.reset()
	g.zoom_to=.66
	g.lens=.66
	w=g.wild
	v=w.wander.village
	if mark:
		v.evidence=3
		v.stitches=4
		v.die=3
		v.ending=mark
		v.day=1
	g.watch.elapsed=540.
	w.travel_time=0.
	w.enter(Site.HOME+Vector2(0,5.56))
	g.face=Vector2.UP
	g.aim(g.hero,g.face)
	g.tune_rendering()
	hut=v.house
	base=v._root.global_position
	for k in 80:advance(Vector2.ZERO)
	if sample=="after":check(hut.craft==mark and hut._trade.is_visible_in_tree(),"trade")
	check(g.watch.day()==2 and v.ending==mark and v.reunited(w.wander)==(mark>0),"day after signal")
	await process_frame

func advance(axis:Vector2):
	stick=axis
	g.move_dir=axis
	g.step(DT)
	g.update_camera(DT)

func finish():
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.queue_free()
	hut=null
	v=null
	w=null
	g=null
	await process_frame
	await process_frame

# Project onto the target aspect without relying on display hardware.
func screen(p:Vector3)->Vector2:
	var d:Vector3=g.camera.to_local(base+p)
	if d.z>=0.:return Vector2.INF
	return Vector2(.5,.5)+Vector2(d.x*9./16.,-d.y)/(-2.*d.z*tan(deg_to_rad(.5*g.camera.fov)))

func visible(key:String,points:Array,margin:=.035):
	for point in points:
		var p:=screen(point)
		check(Rect2(Vector2.ZERO,Vector2.ONE).grow(-margin).has_point(p),"%s cropped %s at %s"%[key,point,p])

func opening()->float:
	return float(hut.get("opening")) if sample=="after" else float(not hut._hood.visible)

func record(key:String,view:String):
	for i in (1 if movie else 3):
		await process_frame
		if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
	var env=g.camera.environment if g.camera.environment else g.get_world_3d().environment
	var p:Vector2=w.pos()-Site.HOME
	var scene:=[LABELS[v.ending],view,v.ending,g.hero.is_visible_in_tree(),[p.x,p.y],str(g.face),g.watch.day(),g.watch.time(),str(stick)]
	print("PAIR28 ",key," ",JSON.stringify([str(g.hero.global_position),str(g.camera.global_transform),g.camera.fov,g.sun.light_energy,str(g.sun.rotation),env.tonemap_exposure,env.tonemap_white,scene,g.detail_quality(),g.display16.shadow_mode,w.sail()]))
	print("ROOF28 ",key," ",JSON.stringify([opening(),hut._hood.visible,hut._sign.visible,Site.inside(w.pos()),str(g.camera.position-base)]))
	check(g.detail_quality()==3 and g.display16.shadow_mode==2 and g.page=="" and g.muted,"settings "+key)
	check(w.active and not w.sail() and hut._room.is_visible_in_tree() and hut._room.global_position==base,"workshop "+key)
	if view in ["room","yard","entry"]:
		var feet:Vector3=g.hero.position-base
		visible(key,[feet,feet+Vector3.UP*2.10])
		check(g.hero.is_visible_in_tree(),"hero "+key)
	if not folder.is_empty() and DisplayServer.get_name()!="headless":
		var image:=root.get_texture().get_image()
		check(image.get_size()==(Vector2i(960,540) if movie else Vector2i(1152,648)),"size "+key)
		check(image.save_png(folder+"/"+key+".png")==OK,"write "+key)
	count+=1

func fixed_view(view:String,eye:Vector3,target:Vector3,fov:float,points:Array):
	var key:String=LABELS[v.ending]+"-"+view
	g.camera.global_position=base+eye
	g.camera.fov=fov
	g.camera.look_at(base+target)
	visible(key,points)
	check(hut._hood.visible==(view=="yard"),"roof "+key)
	check(hut._sign.visible==(view=="yard" and v.ending>0),"signal "+key)
	await record(key,view)

# Same stick vectors in each build, ignoring the projected position of the
# hero. Deliberate pauses let the camera settle before leaving the doorway.
func route(k:int):
	var goal:=Vector2.ZERO
	var power:=1.
	if k<9 or k>=208:power=0.
	elif k<73:goal=Vector2.ZERO
	elif k<110:
		goal=Vector2(-1.30,-.74)
		power=.84
	elif k<136:power=.86
	else:goal=Vector2(0.,5.56)
	var line:Vector2=Site.HOME+goal-w.pos()
	advance(line.normalized()*power if line.length()>.19 else Vector2.ZERO)

func portraits(mark:int):
	var yard:=[Vector3(-3.55,.25,3.14),Vector3(3.55,.25,3.14),Vector3(0,4.99,3.14),Vector3(3.,1.43,3.39)]
	if mark:yard.append(Vector3(0.,7.11,2.87))
	match mark:
		0:await fixed_view("yard",Vector3(-1.25,2.45,10.85),Vector3(.28,2.05,2.9),47.,yard)
		1:await fixed_view("yard",Vector3(-3.1,4.29,15.7),Vector3(0.,3.14,2.8),37.,yard)
		2:await fixed_view("yard",Vector3(8.4,4.68,11.92),Vector3(.48,3.18,2.70),40.,yard)
	for k in 110:route(k)
	check(v.reaches(w,Site.BENCH) and opening()>.99,"standing by the table")
	var room:=[Vector3(-3.,1.,-.75),Vector3(2.65,1.3,-1.75),Vector3(0.,2.42,-2.65)]
	var room_eye:Vector3=[Vector3(.16,3.52,4.68),Vector3(.94,3.58,4.66),Vector3(-.51,3.56,4.73)][mark]
	await fixed_view("room",room_eye,Vector3(0,1.06,-1.06),43.,room)
	# Use the inspection convention: the hero steps out of view. No
	# changes to the work surface, materials, illumination or exposure.
	w.wander.hide_rider()
	v.update(w,0.)
	var bench:=[Vector3(-2.36,.97,.19),Vector3(-2.70,.97,-1.78),Vector3(-3.19,2.24,-.74)]
	var forge:=[Vector3(2.63,.43,-1.24),Vector3(2.6,1.24,-1.48),Vector3(2.56,2.29,-2.35)]
	await fixed_view("bench",Vector3(1.10,2.05,1.43),Vector3(-2.98,1.47,-.84),34.,bench)
	await fixed_view("forge",Vector3(-1.3,2.3,1.6),Vector3(2.62,1.33,-1.46),34.,forge)

func walk():
	var inside:=false
	var turns:=0
	for k in STEPS:
		var old:Vector2=w.pos()
		route(k)
		check(old.distance_to(w.pos())<.11,"continuous movement "+str(k))
		if inside!=Site.inside(w.pos()):
			inside=not inside
			turns+=1
		if k==109:check(v.reaches(w,Site.BENCH) and opening()>.99,"table")
		await record("%04d"%k,"entry")
	check(turns==2 and not inside and w.pos().distance_to(Site.HOME+Vector2(0.,5.56))<.5,"through door and back")
	check(opening()<.01 and hut._sign.visible,"roof restored")

func run():
	if DisplayServer.get_name()=="headless":
		root.size=Vector2i(960,540) if movie else Vector2i(1152,648)
		await process_frame
	check(sample in ["before","after"],"SAMPLE")
	for mark in LABELS.size():
		if movie and mark!=1:continue
		await setup(mark)
		if movie:await walk()
		else:await portraits(mark)
		await finish()
	check(count==(STEPS if movie else 12),"count")
	print("SHUTTER28 ",count," errors ",errors)
	quit(int(errors>0))
