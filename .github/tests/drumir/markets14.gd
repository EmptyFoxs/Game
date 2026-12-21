extends SceneTree
var g
var w
var checks:=0
var failures:=[]
var profile:="user://tide-market-%d.cfg"%Time.get_ticks_usec()

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func expect(ok:bool,label:String):
	checks+=1
	if not ok and failures.size()<20:
		failures.append(label)
		push_error(label)

func tap(key:String):
	await process_frame
	await process_frame
	var zones:Dictionary=g.hud.zones
	expect(zones.has(key),"touch missing "+key)
	if not zones.has(key):return
	for name in zones:
		var r:Rect2=zones[name]
		expect(Rect2(Vector2.ZERO,g.hud.size).encloses(r),"bounds "+name)
		if name!=key:expect(not zones[key].intersects(r),"overlap "+name+" "+key)
	var at:Vector2=zones[key].get_center()
	for down in [true,false]:
		var event=InputEventScreenTouch.new()
		event.position=at
		event.index=0
		event.pressed=down
		g.hud._input(event)

func locate(slot:int)->String:
	for item in w.objs.values():
		if item.get("slot",-1)!=slot:continue
		g.hero.position=g.floor_pos(item.pos)
		w.refresh()
		if w.focus==item.key and not w.danger():return item.key
	return ""

func market():
	w.enter(w.START)
	for f in g.foes:f.active=false
	g.hero.position=g.floor_pos(w.objs.starter0.pos)
	w.refresh()
	g.command("vein_offer")
	expect(g.page=="","no trade tutorial")
	var p=g.politics
	for j in 2:
		var id:=locate(4+j)
		expect(id!="","streamed deposit")
		if id=="":continue
		g.hud.size=Vector2(1280+282*j,720)
		g.update_camera(1.)
		var site:Dictionary=w.objs[id]
		var area:int=w.region(site.pos)
		p.guard[area]=3
		p.danger[area]=1
		var stock:Array=g.gear.materials.duplicate()
		var before:int=g.town.data.silver
		await tap("vein_offer")
		expect(g.page=="vein14" and paused,"open auction")
		if g.page!="vein14":continue
		expect(g.markets14.bids[0].id!=g.markets14.bids[1].id,"rival bidders")
		var first= g.markets14.bids.duplicate(true)
		g.menu_back()
		expect(g.page=="" and w.available(site) and not paused,"leave without selling")
		g.command("vein_offer")
		expect(g.markets14.bids==first,"bids stable")
		await tap("vein_mine")
		expect(w.harvest.active() and w.available(site),"mine instead")
		g.command("harvest_back")
		g.command("vein_offer")
		w.depleted[id]=w.travel_time+20.
		g.command("vein_guard")
		expect(g.page=="" and g.town.data.silver==before,"stale auction")
		w.depleted.erase(id)
		w.refresh()
		g.command("vein_offer")
		var cmd:="vein_guard" if j==0 else "vein_raid"
		await tap(cmd)
		g.command(cmd)
		g.command("vein_offer")
		expect(g.page=="" and not paused,"close after sale")
		expect(g.town.data.silver==before+first[j].pay,"single payout")
		expect(g.gear.materials==stock and not site.node.visible and not w.available(site),"no gather credit")
		expect(p.guard[area]==(4 if j==0 else 2),"garrison")
		expect(p.danger[area]==(0 if j==0 else 2),"risk")
		var cfg:=ConfigFile.new()
		expect(cfg.load(profile)==OK and cfg.get_value("explore","empty",{}).has(id),"sale saved")
		expect(cfg.get_value("council","guard",[])[area]==p.guard[area],"saved garrison")
		var at:Vector2=site.pos
		w.unload()
		w.read_save(cfg)
		p.read_save(cfg)
		w.enter(at,true)
		for f in g.foes:f.active=false
		expect(not w.available(w.objs[id]),"no repeat on reload")
		w.travel_time+=w.RESPAWN[4+j]+.01
		w.refresh()
		expect(w.available(w.objs[id]),"vein returns")
	g.town.go_home()

func river(defend:bool):
	g.start_siege(10,defend)
	var s=g.siege
	var t=s.tide
	expect(s.active and s.defending==defend,"siege entry")
	if not s.active:return
	var nav=g.locals.nav
	var old=nav.walls.size()
	g.hud.size=Vector2(1562 if defend else 1280,720)
	await tap("siege_tide")
	expect(t.preview and not t.used and nav.walls.size()==old,"safe preview")
	var side:int=t.side
	await tap("siege_tide_alt")
	expect(t.side==-side and t.channel.visible,"flip")
	await tap("siege_tide_back")
	expect(not t.preview and not t.used and not t.channel.visible,"cancel")
	g.command("siege_tide_cast")
	expect(not t.used,"cannot skip preview")
	g.command("siege_tide")
	if t.side!=(1 if defend else -1):g.command("siege_tide_alt")
	# Force overlap with one ally and the hero to check dry-bank recovery.
	var mid:Vector2=t.lane.get_center()
	mid.y=-2.05 if defend else 2.33
	g.hero.position=g.floor_pos(mid)
	s.squad[0].node.position=g.floor_pos(mid+Vector2(0,.21))
	var selected:Dictionary=g.foes[1 if defend else 0]
	await tap("siege_tide_cast")
	expect(t.used and t.remain==10. and nav.walls.size()==old+1,"one flood obstacle")
	expect(nav.valid(s.hero_pos(),.345) and nav.valid(s._pos(s.squad[0]),.345),"allies stand on a bank")
	expect(not nav.valid(mid,.345),"blocked for all")
	expect(selected.dead if defend else selected.stun>0,"swept enemy")
	expect(not g.foes[0 if defend else 1].dead,"opposite lane unaffected")
	expect(not nav.plan(s.hero_pos(),s.fort.control).is_empty(),"alternate path")
	var p:=Vector2(.0,4.5)
	expect(not nav.clear(p,p+Vector2(t.side*5.,0),.345),"blocked path")
	expect(not t.lane.has_point(nav.slide(p,Vector2(t.side*5.,0),.345)),"roll cannot cut through")
	if defend:
		g.grace=.0
		for n in 280:g.step(1./30.)
		expect(s._reinforced and t.washed>=2,"reinforcing sapper swept")
	else:
		for n in 280:t.tick(s,1./30.)
	expect(t.remain>.0 and not nav.valid(mid,.345),"still active")
	for n in 21:t.tick(s,1./30.)
	expect(t.remain==.0 and nav.valid(mid,.345) and not t.channel.visible,"water recedes")
	expect(nav.clear(p,p+Vector2(t.side*5.,0),.345),"path restored")
	g.command("siege_tide")
	g.command("siege_tide_cast")
	expect(not t.preview and t.remain==.0,"once per siege")
	g.finish_siege(false)
	await process_frame
	await process_frame

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path=profile
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.command("new")
	g.draft.job=1
	g.draft.preset()
	g.command("enter")
	g.hud.touch=true
	w=g.wild
	g.hud.set_anchors_preset(Control.PRESET_TOP_LEFT)
	await market()
	await river(false)
	await river(true)
	g.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("MARKETS14 ",checks," checks, failures ",failures)
	quit(int(not failures.is_empty()))
