extends "fromgate34.gd"
# Each offshore start is a fixture, not a continuous voyage. From there,
# use the joystick, touch actions and real title reloads. No artificial
# kills, equipment changes, journal flags or immunity.
var water_steps:=0
var dry_steps:=0
var rider_steps:=0
var entries:=0
var launches:=0
var foaming:=0
var tri:=0
var sites:={}
var album:=[]
var lamps:=[]
var landed:=[]
var fights:=0

func advance():
	var afloat:bool=w.sail()
	var p:Vector2=w.pos()
	g.step(DELTA)
	g.update_camera(DELTA)
	frames+=1
	var distance:float=p.distance_to(w.pos())
	length_m+=distance
	worst=maxf(worst,distance)
	if w.sail()!=afloat:
		if afloat:entries+=1
		else:launches+=1
	if w.sail():
		water_steps+=1
		if w.sea.wake.visible and w.sea.vessel.force>.4:foaming+=1
		ok(w.sea.boat.visible!=g.stable.transfer.show_saddle() and not g.stable.is_mounted(),"boat or departing mount at sea")
	else:
		dry_steps+=1
		if g.stable.is_mounted():rider_steps+=1
	ok(g.hp>0. and w.active and g.page=="" and distance<.55,"uninterrupted walk")
	ok(w.sail()!=w.data.land(w.pos()) and w.travel_target==null,"on correct surface")

func _leg(to:Vector2,r:=.89):
	if not failed.is_empty():return
	var aim:=to
	var base:Vector2=w.pos()
	finger(true)
	for i in 990:
		if not failed.is_empty() or w.pos().distance_to(to)<r:break
		if i%11==0 or w.pos().distance_to(aim)<.51:
			aim=to if w.clear(w.pos(),to,.481) else bearing(to)
		steer(aim,w.pos().distance_to(to)<2.7)
		advance()
		if i%48==0:await process_frame
	finger(false)
	if not failed.is_empty():return
	for j in 11:advance()
	ok(w.pos().distance_to(to)<r+.46,"arrival from "+str(base)+" toward "+str(to)+" got "+str(w.pos()))

func _reopen():
	if not failed.is_empty():return
	var p:Vector2=w.pos()
	var afloat:bool=w.sail()
	var known:int=t.voyage.soundings
	var mask:int=t.voyage.lit_mask
	var journal:int=t.voyage.recent
	await press("pause")
	await press("title")
	await retire()
	await launch()
	await press("continue")
	if not failed.is_empty():return
	ok(w.active and w.pos().distance_to(p)<.15 and afloat==w.sail(),"position after resume")
	ok(known==t.voyage.soundings and mask==t.voyage.lit_mask and journal==t.voyage.recent,"journal after resume")
	restored+=1

func _start_at(at:Vector2):
	if not failed.is_empty():return
	w.enter(at)
	await process_frame
	await process_frame
	for j in 6:advance()
	ok(w.sail() and w.pos().distance_to(at)<.5,"offshore start "+str(at))

func _picture(label:String):
	if not failed.is_empty():return
	await take(label)
	album.append(label)

func _budget(layer:MeshInstance3D):
	var n:int=layer.mesh.surface_get_array_index_len(0)/3
	tri=maxi(tri,n)
	ok(layer.mesh.get_surface_count()==1 and n<7600 and not layer.cast_shadow and layer.is_visible_in_tree(),"mobile surface "+layer.name+" "+str(n))

func _islet(i:int):
	var s=w.sea.shoals
	var spot:Vector2=s.signs[i]
	var d:Vector2=s.axis(i)
	var water:Vector2=s.margins[i]+12.*d
	await _start_at(water)
	if not failed.is_empty():return
	print("NARROWS34 islet ",i," from ",w.pos()," to ",spot)
	var old:int=t.voyage.islets()
	ok(w.valid(spot,1.1),"walkable inlay "+str(i))
	var goal:Vector2=s.margins[i]+d*5.3
	await _leg(goal,.62)
	if not failed.is_empty():return
	ok(w.sail() and not t.voyage.found(i),"survey starts on land")
	var key:="Islet34_"+str(i)
	var mark=w.chunks[w.cell(spot)].root.get_node(key)
	_budget(mark)
	_budget(mark.get_node("Tide34"))
	await _picture("islet-%02d-afloat"%i)
	await _leg(spot,1.37)
	if not failed.is_empty():return
	ok(not w.sail() and t.voyage.found(i) and t.voyage.islets()==old+1 and mark.get_meta("noted"),"rose on land "+str(i))
	ok(not w.sea.boat.visible and absf(g.hero.position.y-w.scenery.elevation(w.pos()))<.041,"ground at rose")
	await _picture("islet-%02d-ashore"%i)
	if i==0:
		for profile in [0,1,2,3]:
			g.quality=profile
			g.display16.shadow_mode=0 if profile<3 else 2
			g.tune_rendering()
			advance()
			ok(mark.visible and mark.get_node("Tide34").visible==(profile>0) and g.sun.shadow_enabled==(profile==3),"stamp on all tiers")
	if i==0 or i==9:await _reopen()
	if not failed.is_empty():return
	await _leg(water)
	if not failed.is_empty():return
	ok(w.sail() and t.voyage.islets()==old+1,"boat relaunched once")
	if i==5:
		await _reopen()
		if not failed.is_empty():return
		for cmd in ["stable_open","stable_land","stable_use","stable_back"]:await press(cmd)
		if not failed.is_empty():return
		ok(g.stable.saddle==1,"horse bought with Naya's pay")
	if i==9:ok(rider_steps>0,"mounted landing")
	landed.append(i)

func _talk(key:String,actions:Array):
	await _leg(t.point(key),.83)
	if not failed.is_empty():return
	if not ok(w.focus=="t_"+key and not w.sail(),"talk "+key+" at "+str(w.pos())):return
	await press("world_use")
	if not ok(g.page=="tale" and t.here==key,"live page "+key):return
	for action in actions:
		await tap(action)
		if not failed.is_empty():return
	if g.page=="tale":await tap("close")
	for i in 10:advance()

func _attack(index:int,axis:Vector2):
	var from:Vector2=g.hud.action_center(index)
	var base:Vector2=g.camera.unproject_position(g.hero.position)
	var travel:Vector2=g.camera.unproject_position(g.hero.position+Vector3(axis.x,0,axis.y))-base
	for down in [true,false]:
		var touch=InputEventScreenTouch.new()
		touch.pressed=down
		touch.index=1
		touch.position=from if down else from+travel.normalized()*54.
		g.hud._input(touch)
		if down:ok(g.hud.held.get(1,-1)==index,"skill "+str(index))
	taps+=1

func _guardian(id:int):
	var den:Vector2=w.packs.lair(id)
	await _leg(den,6.5)
	if not failed.is_empty():return
	for i in 1600:
		if w.packs.guardian_defeated(id) or not failed.is_empty():break
		var nearest:=INF
		var delta:=Vector2.ZERO
		for f in g.foes:
			if f.dead or not f.has("pack") or f.pack.group!="b"+str(id):continue
			var d:Vector2=g.xz(f.node.position)-w.pos()
			if d.length()<nearest:
				nearest=d.length()
				delta=d
		if nearest<9. and i%6==0 and g.state in ["idle","run"]:
			_attack(0,delta)
			fights+=1
		if nearest<4.8 and g.powder_cd<=0:_attack(5,delta)
		if g.ghost==null and g.cooldown[3]<=0 and g.history.size()>2 and i%12==0:_attack(3,delta)
		recover()
		advance()
	ok(w.packs.guardian_defeated(id),"guardian "+str(id))

func _tower(id:int):
	var center:Vector2=w.center(id)
	var water:=center+Vector2(-57.,-6.)
	await _start_at(water)
	if not failed.is_empty():return
	print("NARROWS34 port ",id," ",w.pos()," ",center)
	var key:="beacon"+str(id)
	await _leg(center+Vector2(-18.,.0),1.5)
	if id==26:await _leg(center+Vector2(-1.82,.0),1.3)
	await _leg(center+Vector2(.0,-5.14))
	if not failed.is_empty():return
	var holder=w.objs["t_"+key].node
	var lantern=holder.get_node("Signal34")
	var previous:Mesh=lantern.mesh
	_budget(lantern)
	ok(not holder.get_node("Burning").visible and not t.lit(id),"dormant")
	await _picture("tower-%d-dark"%id)
	match id:
		21:
			await _talk(key,["skiff"])
			await _talk("skiff",["pull"])
		22:await _talk(key,["gear_a","gear_a","gear_b"])
		23:
			await _talk("prism_w",["prism"])
			await _talk("prism_e",["prism"])
			await _talk(key,["green"])
		24:
			await _talk(key,["garden"])
			await _talk("bloom",["pluck"])
			await _talk("dew",["water"])
			await _talk(key,["flower"])
		25:
			await _guardian(id)
			await _leg(center+Vector2(18,0),1.35)
			await _leg(center+Vector2(1.1,0),1.44)
			await _talk(key,["fang"])
		26:
			await _talk(key,["fleet"])
	if not failed.is_empty():return
	await _leg(center+Vector2(.0,-5.14))
	if not failed.is_empty():return
	_budget(lantern)
	ok(t.lit(id) and holder.get_node("Burning").visible and previous!=lantern.mesh,"lit "+key)
	await _picture("tower-%d-lit"%id)
	if id in [21,26]:await _reopen()
	if id==21 and g.stable.saddle!=0:
		await press("assist_ride")
		ok(g.stable.saddle==0,"dismount")
	if not failed.is_empty():return
	if id==26:
		await _leg(center+Vector2(.0,17.),1.2)
		await _leg(center+Vector2(.0,42.),1.3)
	else:
		await _leg(center+Vector2(-18,0),1.5)
		await _leg(water,1.4)
	ok(w.sail(),"sail home "+str(id))
	lamps.append(id)

func _voyage():
	for cmd in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume","world_open"]:await press(cmd)
	if not failed.is_empty():return
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	for site in t.sites():
		ok(w.data.land(site.pos) and w.region(site.pos)==t.zones[site.key.substr(2)],"dry site "+site.key)
		sites[site.key]=site.pos
	ok(sites.size()==50,"anchors")
	await _talk("naya",["accept"])
	if not failed.is_empty():return
	w.gain(g.town.Growth.threshold(100)-g.town.data.xp,0,[])
	if OS.get_environment("NARROWS_PART")!="ports":
		for i in 10:
			await _islet(i)
			if not failed.is_empty():return
		ok(t.voyage.islets()==10,"survey")
	if OS.get_environment("NARROWS_PART")!="islets":
		for id in range(21,27):
			await _tower(id)
			if not failed.is_empty():return
		ok(t.voyage.count()==6 and t.voyage.outcome==1,"six lamps")
	ok(water_steps>0 and dry_steps>0 and entries>=lamps.size()+landed.size() and launches>=lamps.size()+landed.size() and foaming>0,"boat to shore")
	if OS.get_environment("NARROWS_PART").is_empty():ok(restored==5 and album.size()==32,"all captures and reloads")
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==album.size(),"captures")

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	capture_dir=OS.get_environment("WELLS34_SHOTS")
	save="user://narrows_%d.cfg"%Time.get_ticks_usec()
	scene=load("res://world.tscn")
	await launch()
	await _voyage()
	print("NARROWS34 ",count," checks, ",frames," steps, ",snappedf(length_m,.1),"m, ",water_steps," sea, ",dry_steps," land, ",fights," attacks, ",restored," reloads, ",snapshots," shots, peak ",tri," ",landed," ",lamps," failures ",failed)
	await retire()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	quit(int(not failed.is_empty()))
