extends SceneTree
const Ledger=preload("res://wander28/survey.gd")
const Transfer=preload("res://profiles/transfer.gd")
var g
var w
var a
var checks:=0
var failures:=[]
var steps:=0
var path:=""
func _initialize():
	OS.set_environment("ECHO_QA","1")
	run.call_deferred()

func verify(ok:bool,what:String):
	checks+=1
	if not ok:
		failures.append(what)
		push_error(what)

func tick(n:int):
	for i in n:
		if g.page!="":break
		var p:Vector2=w.pos()
		g.step(1./60.)
		steps+=1
		verify(p.distance_to(w.pos())<.52,"walk without jumps")
	g.update_camera(1.)

func press(key:String):
	await process_frame
	await process_frame
	var h=g.hud
	if not h.zones.has(key):
		verify(false,"no button "+key+" "+g.page+" "+str(h.zones.keys()))
		return
	var z:Rect2=h.zones[key]
	verify(Rect2(Vector2.ZERO,h.size).encloses(z),"bounds "+key)
	if g.page in ["atlas","wander28"]:
		for other in h.zones:
			if key!=other:verify(not z.intersects(h.zones[other]),key+" overlaps "+other)
	for down in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.pressed=down
		e.position=z.get_center()
		e.index=1
		h._input(e)
	await process_frame

func start():
	g=load("res://world.tscn").instantiate()
	g.save_path=path
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	w=g.wild
	a=w.wander
	await process_frame

func finish():
	g.queue_free()
	await process_frame
	await process_frame

func walk(id:int):
	g.command("site:ferry28_"+str(id))
	tick(570)
	verify(g.page=="wander28" and a.scene==id and w.pos().distance_to(a.POINTS[id])<=w.DIST,"reach "+str(id)+" "+str(w.pos())+" "+str(g.hp))
	print("WEST28 ",id," ",w.pos()," ",g.page," ",g.watch.clock()," ",g.hp)

func route(choice:int):
	path="user://wander28_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.draft.preset()
	g.command("enter")
	await press("world_open")
	tick(5)
	var before=a.survey.tiles
	verify(before>0 and before<40,"fog")
	w.use("ferry28_2")
	verify(g.page=="","cannot use remote cache")
	await press("world_map")
	await press("wander28_open")
	await press("wander28_fire")
	verify(a.scene==4 and not a.note.is_empty(),"no camp in town")
	await press("wander28_mist")
	verify(not a.survey.enabled,"hide mist")
	await press("wander28_face")
	verify(a.scene==5 and g.camera.position.distance_to(g.hero.position)<3.5,"portrait")
	verify(w.back() and g.page=="atlas","portrait back")
	await press("wander28_open")
	await press("wander28_walk")
	tick(370)
	verify(w.pos().distance_to(Vector2(-12,6))<1.,"approach")
	await walk(0)
	if g.page!="wander28":return
	await press("wander28_back")
	await walk(1)
	verify(a.clues==3,"both clues")
	if g.page!="wander28":return
	await press("wander28_back")
	await press("world_map")
	await press("wander28_open")
	await press("wander28_fire")
	verify(a.scene==3 and is_instance_valid(a.fire),"camp")
	if a.scene!=3:return
	var clock:float=w.travel_time
	var wood:int=g.gear.stock(1)
	g.hp-=4
	await press("wander28_meal")
	verify(g.gear.stock(1)==wood-1 and g.hp==g.max_hp,"cook")
	g.hp-=6
	await press("wander28_meal")
	verify(g.gear.stock(1)==wood-1 and g.hp<g.max_hp,"meal once")
	await press("wander28_talk")
	if choice in [1,2]:
		verify(not a.lit(),"day lock")
		await press("wander28_wait")
		verify(g.watch.night() and w.travel_time==clock,"civil time only")
	await press("wander28_back")
	verify(a.fire==null and not paused,"put fire out")
	await walk(2)
	if g.page!="wander28":return
	var ink:int=a.survey.tiles
	var crystals:int=g.gear.stock(4)
	await press("wander28_inn" if choice==1 else "wander28_road")
	g.command("wander28_road")
	verify(a.result==choice and g.gear.stock(4)==crystals+1,"one reward")
	verify(a.survey.tiles>before and (a.survey.tiles>ink)==(choice==2),"reveal by walking and light")
	await press("wander28_back")
	g.save_game()
	var save:=ConfigFile.new()
	verify(save.load(path)==OK,"save")
	var tr=Transfer.new()
	var copy=tr.decode(tr.encode(save))
	verify(copy!=null,"transfer")
	if copy:
		verify(copy.get_value("explore","light28")==choice,"transfer result")
		copy.save(path)
	await finish()
	await start()
	g.command("continue")
	verify(w.active and a.result==choice and not a.survey.enabled,"reload")
	verify(w.objs["ferry28_"+str(2-choice)].node.get_child_count()==2,"lantern persists")
	g.command("site:ferry28_2")
	tick(50)
	g.command("wander28_inn")
	verify(a.result==choice and g.gear.stock(4)==crystals+1,"no second reward")
	if g.page=="wander28":w.back()
	if choice==1:
		await walk(1)
		verify(a.scene==1,"inn return")
		if g.page=="wander28":
			var health:float=g.hp
			await press("wander28_rest")
			verify(not a.note.is_empty() and g.hp==health and a.last_meal==g.watch.day(),"no second meal on same day")
			w.back()
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func approach(id:int):
	# A ground destination and the actual nearby action, no site ID or warp.
	w.navigate(a.POINTS[id]+(Vector2(1.9,.35) if id==1 else Vector2(.25,1.52)))
	for i in 345:
		if w.travel_target==null:break
		tick(1)
	w.refresh()
	verify(w.focus=="ferry28_"+str(id),"nearby action "+str(w.focus)+" at "+str(w.pos()))
	await press("world_use")
	verify(g.page=="wander28" and a.scene==id,"ground approach "+str(id))

func visitors(id:int):
	return w.objs["ferry28_"+str(id)].node.get_node_or_null("Visitors28")

func duty(choice:int):
	var id:=2-choice
	verify(visitors(id)!=null and visitors(1-id)==null and visitors(2)==null,"exclusive cast")
	if visitors(id):
		var cast=visitors(id)
		for person in (["Aksinya","Savel"] if choice==1 else ["Yarina","Gordey"]):
			verify(cast.has_node(person) and cast.get_node(person).is_visible_in_tree(),"visible "+person)
		verify(cast.get_parent().get_child_count()==(4 if a.reunion.tied else 3),"one pair only")

func transfer_back():
	g.save_game()
	var save:=ConfigFile.new()
	verify(save.load(path)==OK,"load current")
	var tr=Transfer.new()
	var copy=tr.decode(tr.encode(save))
	verify(copy!=null and copy.save(path)==OK,"copy profile")
	await finish()
	await start()
	g.command("continue")
	verify(w.active,"resume wilderness")
	g.muted=true

func return_trip(choice:int,sign:int):
	path="user://reunion28_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.draft.preset()
	g.command("enter")
	g.muted=true
	await press("world_open")
	tick(5)
	var original:int=g.gear.stock(4)
	await approach(0)
	await press("wander28_back")
	await approach(1)
	await press("wander28_back")
	await press("world_map")
	await press("wander28_open")
	await press("wander28_fire")
	await press("wander28_wait")
	await press("wander28_back")
	await approach(2)
	await press("wander28_inn" if choice==1 else "wander28_road")
	await press("wander28_back")
	if not failures.is_empty():return
	var id:=2-choice
	verify(a.reunion.lit_day==g.watch.day() and not visitors(id),"no visitors on the first night")
	await transfer_back()
	verify(not visitors(id),"no early visitors on load")
	await approach(id)
	verify(not a.reunion.audience(a),"no early scene")
	await press("wander28_back")
	await press("world_map")
	await press("wander28_open")
	await press("wander28_fire")
	verify(not w.danger(),"returned from the east without pursuit")
	if a.scene!=3:verify(false,"return camp");return
	var travel:float=w.travel_time
	await press("wander28_wait")
	verify(not g.watch.night() and w.travel_time==travel and a.reunion.ready(a),"next morning")
	duty(choice)
	await press("wander28_back")
	await approach(id)
	verify(not g.hero.visible and a.reunion.party.is_empty(),"closeup alone")
	var saved_camera:Transform3D=a._before
	g.command("wander28_arrow")
	verify(a.reunion.request==0,"cannot skip conversation")
	await press("wander28_next")
	verify(a.reunion.beat==1 and a.reunion.line(a)[0]==1,"second speaker")
	if choice==1:
		g.hp-=5
		await press("wander28_rest")
		verify(g.hp==g.max_hp and a.last_meal==g.watch.day(),"shelter recovered")
		g.hp-=5
		await press("wander28_rest")
		verify(g.hp<g.max_hp,"no duplicate recovery")
	await press("wander28_back")
	verify(g.hero.visible and g.camera.transform.is_equal_approx(saved_camera),"camera and hero restored")
	await press("world_map")
	await press("wander28_open")
	await press("wander28_fire")
	if choice==1:
		var wood:int=g.gear.stock(1)
		await press("wander28_meal")
		verify(g.hp<g.max_hp and g.gear.stock(1)==wood,"shared stew limit")
	await press("wander28_wait")
	await press("wander28_back")
	verify(g.watch.night(),"second night")
	var company:=[1,4] if sign==1 else ([0,3] if choice==1 else [2,0])
	g.trail.company.party=company.duplicate()
	await approach(id)
	duty(choice)
	var here:Vector2=w.pos()
	verify(a.reunion.party==company and a.reunion.beat==0,"reopen with two companions")
	for i in 6:
		var row:Array=a.reunion.line(a)
		verify(not row[1].is_empty() and not a.reunion.speaker(a,row[0]).is_empty(),"named subtitle")
		verify(row[0]==(i%2 if i<4 else company[i-4]+2),"party order")
		verify(g.trail.speech.queued.is_empty() and not g.trail.speech._speaking,"silent")
		if i<5:await press("wander28_next")
	await press("wander28_secret" if sign==2 else "wander28_arrow")
	verify(a.reunion.request==sign and not a.reunion.tied and w.pos()==here,"real walk required")
	g.command("wander28_arrow" if sign==2 else "wander28_secret")
	g.command("wander28_left")
	verify(a.reunion.request==sign and a.reunion.cord=="","no remote knot or reversal")
	await press("wander28_back")
	await transfer_back()
	duty(choice)
	verify(a.reunion.request==sign and not a.reunion.tied,"pending request survived")
	await approach(1-id)
	verify(not g.hud.zones.has("wander28_rest"),"unlit shelter grants nothing")
	var pattern:String=a.reunion.pattern(choice)
	await press("wander28_left" if pattern[0]=="П" else "wander28_right")
	verify(a.reunion.missed and a.reunion.cord.is_empty(),"retry possible")
	for ch in pattern:await press("wander28_left" if ch=="Л" else "wander28_right")
	verify(a.reunion.tied,"mark tied")
	await press("wander28_back")
	var pos:Vector2=w.pos()
	w.stream(w.center(4),true)
	verify(not w.objs.has("ferry28_0"),"evict site")
	w.stream(pos,true)
	duty(choice)
	await transfer_back()
	duty(choice)
	verify(a.reunion.request==sign and a.reunion.tied and a.result==choice,"commit transferred")
	var post=w.objs["ferry28_"+str(1-id)].node.get_node_or_null("Knot28")
	verify(post!=null,"sign remains")
	if post:
		verify(post.material_override!=w.places._material and post.material_override.get_shader_parameter("focus").length()>1000.,"marker exempt from wall cutaway")
	verify(w.objs["ferry28_"+str(id)].node.has_node("Aftermath28"),"second visible effect remains")
	await approach(id)
	verify(a.reunion.line(a)[1]==a.reunion.ENDING[choice-1][sign-1],"epilogue")
	verify(not g.hud.zones.has("wander28_arrow") and g.gear.stock(4)==original+1,"no new reward")
	await press("wander28_back")
	if choice==2:
		g.stable.saddle=1
		g.stable.levels[1]=0
		g.stable.tick(0.)
		verify(g.stable.is_mounted() and g.stable.steed.mount.visible,"saddle at oar")
		await press("world_use")
		verify(g.stable.is_mounted() and not g.stable.steed.mount.visible,"no horse in dialogue")
		await press("wander28_back")
		verify(g.stable.steed.mount.visible and g.hero.visible and g.hero._seated,"rider and horse restored")
	print("RETURN28 ",choice," ",sign," ",g.watch.clock()," ",a.hint())
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func weather_route():
	path="user://forecast28_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.draft.preset()
	g.command("enter")
	g.muted=true
	await press("world_open")
	await approach(1)
	await press("wander28_back")
	await approach(2)
	g.command("wander28_road")
	verify(a.result==0 and not a.lit() and not g.watch.night(),"sealed on a clear day")
	await press("wander28_back")
	for i in range(10,190):
		if w.climate._weather(i,0).x>.6:
			w.travel_time=float(i)
			break
	w.climate._forecast(0.,true)
	a.tick(w.pos())
	verify(w.climate._rain>.35 and not g.watch.night() and a.lit(),"rain in daylight")
	await transfer_back()
	verify(a.result==0 and a.clues==2 and a.lit(),"resumed before decision")
	await press("world_use")
	await press("wander28_inn")
	verify(a.result==1 and not a.reunion.ready(a),"rain unlocked lamp, not visitors")
	await press("wander28_back")
	g.save_game()
	var save:=ConfigFile.new()
	verify(save.load(path)==OK,"load rain save")
	for key in ["light_day28","sign28","tied28"]:save.erase_section_key("explore",key)
	save.save(path)
	await finish()
	await start()
	g.command("continue")
	verify(a.reunion.lit_day==0 and a.reunion.ready(a),"dev1 can meet the cast")
	duty(1)
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func steer(goal:Vector2):
	var base:=Vector2(159,g.hud.size.y-157)
	var contact:=InputEventScreenTouch.new()
	contact.index=3
	contact.position=base
	contact.pressed=true
	g.hud._input(contact)
	verify(g.hud.stick_id==3,"stick latched")
	var drag:=InputEventScreenDrag.new()
	drag.index=3
	for i in 380:
		var line:Vector2=goal-w.pos()
		if line.length()<.32:break
		var point:Vector3=g.hero.position+Vector3(line.x,0.,line.y)
		var aim:Vector2=g.camera.unproject_position(point)-g.camera.unproject_position(g.hero.position)
		drag.position=base+aim.normalized()*(88. if line.length()>1.4 else 52.)
		g.hud._input(drag)
		tick(1)
	contact.position=drag.position
	contact.pressed=false
	g.hud._input(contact)
	tick(4)
	verify(w.pos().distance_to(goal)<.7 and g.hud.stick_id==-20 and w.travel_target==null,"walk by touch to "+str(goal)+" got "+str(w.pos()))

func stick_route():
	path="user://stick28_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.draft.preset()
	g.command("enter")
	await press("world_open")
	tick(6)
	for i in 3:
		var offset:Vector2=[Vector2(0,1.3),Vector2(1.8,.34),Vector2(1.8,.1)][i]
		steer(a.POINTS[i]+offset)
		w.refresh()
		verify(w.focus=="ferry28_"+str(i),"find nearby without markers "+str(i))
		await press("world_use")
		verify(g.page=="wander28" and a.scene==i,"stick approach")
		if not failures.is_empty():return
		if i==2:
			await press("wander28_road")
			verify(a.result==2,"lamp via stick")
		await press("wander28_back")
		if i==1:
			await press("world_map")
			await press("wander28_open")
			await press("wander28_fire")
			await press("wander28_wait")
			await press("wander28_back")
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func run():
	var r=preload("res://wander28/reunion.gd").new()
	var cfg:=ConfigFile.new()
	r.read_save(cfg,1)
	verify(r.lit_day==0 and r.request==0 and not r.tied,"dev1 default")
	cfg.set_value("explore","sign28",1)
	cfg.set_value("explore","tied28",true)
	r.read_save(cfg,0)
	verify(not r.tied and r.request==0,"no light no sign")
	var old:=Ledger.new()
	old.read_save(ConfigFile.new())
	verify(old.tiles==0 and old.enabled,"old profile")
	for i in [0,47,48,95]:
		old.reveal(Vector2(i*16,1000))
		verify(old.has_cell(i,62),"row boundary")
	for choice in [1,2]:
		root.size=Vector2i(1280,720) if choice==1 else Vector2i(2400,1080)
		await route(choice)
		if not failures.is_empty():break
		for sign in [1,2]:
			await return_trip(choice,sign)
			if not failures.is_empty():break
	if failures.is_empty():await weather_route()
	if failures.is_empty():await stick_route()
	print("WANDER28 ",checks," checks, ",steps," ticks, failures ",failures)
	quit(int(not failures.is_empty()))
