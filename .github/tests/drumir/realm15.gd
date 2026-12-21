extends SceneTree

var g
var r
var w
var c
var checks:=0
var errors:=[]
var capture:=OS.get_environment("CAPTURE")

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,name_:String):
	checks+=1
	if not ok:
		errors.append(name_)
		push_error(name_)

func frames():
	await process_frame
	await process_frame

func snap(key:String):
	if capture.is_empty() or DisplayServer.get_name()=="headless":return
	if g.page=="":g.update_camera(1.)
	await frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(capture+"/realm_"+key+".png")

func tap(key:String):
	await frames()
	var h=g.hud
	var zone:String="realm15_"+key if not key.begins_with("#") else key.substr(1)
	check(h.zones.has(zone),"Button "+zone+" on "+g.page)
	if not h.zones.has(zone):return
	var rect:Rect2=h.zones[zone]
	check(Rect2(Vector2.ZERO,h.size).encloses(rect),"Fits "+zone)
	for other in h.zones:
		if other!=zone:check(not rect.intersects(h.zones[other]),"Overlap "+zone+" / "+other)
	for down in [true,false]:
		var ev:=InputEventScreenTouch.new()
		ev.pressed=down
		ev.index=0
		ev.position=rect.get_center()
		h._input(ev)
	await frames()

func panel():
	g.panel("atlas15")
	g.command("realm15")

func cfg_check():
	g.save_game()
	var cfg:=ConfigFile.new()
	check(cfg.load(g.save_path)==OK,"Save")
	var bridge=preload("res://profiles/transfer.gd").new()
	var data=bridge.decode(bridge.encode(cfg))
	check(data!=null and data.has_section("realm15"),"Hero code contains realm")
	if data==null:return
	var old:=[r.convoy.duplicate(true),r.ranks.duplicate(),r.officer,r.jobs.duplicate(),r.stores.duplicate(),r.agent,r.siege_intel,r.patrol,r.epoch,r.risk]
	r.read_save(data)
	check([r.convoy,r.ranks,r.officer,r.jobs,r.stores,r.agent,r.siege_intel,r.patrol,r.epoch,r.risk]==old,"Round trip")

func economy():
	var m=w.trade
	m._refresh()
	for i in w.count():
		for supply in range(-3,4):
			r.stores[i]=supply
			for n in 6:
				check(m._price(i,n,false)<m._price(i,n,true) and m._left(i,n,true)<=18,"Regional market spread")
		r.stores[i]=0
	var price:int=m._price(0,5,true)
	var lot:int=m._left(0,0,true)
	var cost:int=g.life.shop.price(g.life,0)
	r.blockade(0,true)
	check(m._price(0,5,true)>price and m._left(0,0,true)<lot and g.life.shop.price(g.life,0)>cost,"Blockade")
	r.deliver(0,3)
	check(m._price(0,5,true)<price and m._left(0,0,true)>lot,"Relief")
	r.stores.fill(0)
	var malformed:=ConfigFile.new()
	malformed.set_value("realm15","stores",[-100,8,"a",0])
	malformed.set_value("realm15","convoy",[1,0,Vector2.INF,2])
	malformed.set_value("realm15","ranks",[3,3,3,3,3,3])
	r.read_save(malformed)
	check(r.stores.max()==0 and r.stores.min()==0 and r.convoy.is_empty() and r.ranks.max()==0,"Reject invalid realm state")
	r.read_save(ConfigFile.new())
	check(r.stores.size()==w.count() and r.jobs.max()==-1 and r.officer<0,"Legacy profile")

func fortress():
	g.town.data.silver=4000
	g.gear.materials=[150,150,1,1,1,1]
	await tap("tab_1")
	c.damage[0]=75
	c.danger[0]=2
	await snap("lands")
	await tap("repair")
	check(c.damage[0]==40 and r.stores[0]==1,"Rebuilding")
	await tap("council")
	check(g.page=="politics" and c.area==0,"Council link")
	g.menu_back()
	check(g.page=="realm15" and r.tab==1,"Council return")
	await tap("tab_3")
	await tap("keep")
	g.command("adv_build")
	g.command("adv_build")
	check(g.domain.home==0,"Castle charter")
	panel()
	await tap("tab_3")
	for j in 6:
		await tap("wing_%d"%j)
		for i in 3:
			g.command("realm15_build")
			check(r.ranks[j]==i+1,"Upgrade")
		var purse:int=g.town.data.silver
		g.command("realm15_build")
		check(g.town.data.silver==purse,"No max-level fee")
	await snap("wings")
	await tap("tab_4")
	await tap("officer_2")
	await tap("appoint")
	await tap("scout")
	await tap("next")
	await tap("spy")
	check(r.officer==2 and r.agent==0 and r.siege_intel==1,"Commander / scout / infiltrator")
	await snap("orders")
	cfg_check()
	g.locals.enter(0,"estate")
	check(g.locals.streets.works.mesh.get_surface_count()==1,"Batched yard improvements")
	await snap("estate")
	check(g.locals.sites.has("keep_cellar"),"Hatch linked to built cellar")
	g.hero.position=g.floor_pos(g.locals.sites.keep_cellar.pos)
	g.update_camera(1.)
	check(g.locals.nearest()=="keep_cellar","Hatch selectable")
	await tap("#nearby")
	check(g.locals.vault and g.locals.region==0,"Use hatch in courtyard")
	g.locals.enter(0,"estate")
	panel()
	g.command("realm15_tab_3")
	g.command("realm15_wing_5")
	g.command("realm15_vault")
	check(g.locals.vault and g.locals.region==0,"Underground access")
	var coins:int=g.town.data.silver
	g.emit_event("chest",0,"chest")
	check(g.town.data.silver==coins+9,"Underground bonus")
	g.locals.enter(0,"siege",1)
	var s=g.siege
	check(s.gate_hp>200. and s.squad.size()>=3 and s.barrage_wait>14. and r.agent==-1,"Reinforcements and walls")
	g.hp-=60.
	var injury:float=g.hp
	r.siege_tick(s,12.5)
	check(not s.shots.is_empty() and s.shots.back().has("watchtower") and g.hp>injury,"Towers and alchemy")
	s._shots_tick(1.)
	g.locals.enter(1,"siege",0)
	check(is_equal_approx(s.gate_hp,.75*s.gate_max) and r.siege_intel==-1,"One sabotage")
	g.locals.enter(1,"siege",0)
	check(s.gate_hp==s.gate_max,"Consumed intelligence")
	g.locals.enter(0,"city")

func mission(raid:bool):
	panel()
	var old:int=g.life.reputation[0]
	if raid:
		await tap("raid")
		check(r.convoy.is_empty() and r.confirm=="raid","Confirm robbery")
		await tap("raid")
		check(g.domain.surcharge(0)>=20 and g.life.reputation[0]<old,"Warrant and reputation")
	else:await tap("rescue")
	check(not r.convoy.is_empty() and w.active,"Wagon dispatched")
	if r.convoy.is_empty():return
	var at:Vector2=r.convoy.site
	g.hero.position=g.floor_pos(at)
	r.step(.1)
	check(w.packs._ambushes.has(r.ROAD) and r.convoy.stage==1,"Caravan encounter")
	for i in 3:w.packs.tick(.3)
	await snap("ambush")
	var enemies:Array=g.foes.filter(func(f):return f.has("pack") and f.pack.group==r.ROAD)
	check(enemies.size()>=2,"Escorts loaded")
	if raid:
		r.step(20.)
		w.packs.tick(.3)
		check(r.risk==20. and w.packs._ambushes[r.ROAD].roles.size()==enemies.size()+1,"Horn summons one reinforcement")
		r.step(1.)
		check(w.packs._ambushes[r.ROAD].roles.size()==enemies.size()+1,"Horn fires once")
	else:
		r.step(5.)
		check(r.risk==0.,"Protect cargo by proximity")
		g.hero.position=g.floor_pos(at.move_toward(w.center(0),6.))
		r.step(9.)
		check(r.risk==9.,"Unprotected goods at risk")
		g.hero.position=g.floor_pos(at)
	cfg_check()
	for f in g.foes:
		if not f.dead:g.damage_foe(f,100000.,Vector2.RIGHT,true)
	check(r._collected(),"Killing blow persisted")
	cfg_check()
	r.step(.1)
	check(r._collected(),"Defeated wagon guards")
	g.update_camera(1.)
	await snap("collect")
	var payout:int=g.town.data.silver
	var old_supply:int=r.stores[0]
	await tap("collect")
	check(r.convoy.is_empty() and g.town.data.silver>payout,"Collect")
	check(old_supply>r.stores[0] if raid else old_supply<r.stores[0],"Supply effect")
	var after:int=g.town.data.silver
	g.command("realm15_collect")
	check(g.town.data.silver==after,"No duplicate")
	g.locals.enter(0,"city")
	panel()
	g.command("realm15_rescue")
	check(r.convoy.is_empty(),"One cart a turn")
	c.turn+=1
	g.panel("")

func migration():
	for i in 4:
		for k in 3:
			var site:Vector2=r.herd_point(i,k)
			check(w.region(site)==r.herd_region(i,k) and w.data.land(site),"Herd habitat %d/%d"%[i,k])
			w.travel_time=k*r.CYCLE
			var candidate:Dictionary=r.migrant(site)
			check(candidate.get("herd",-1)==i,"Herd slot")
	w.travel_time=0.
	panel()
	await tap("tab_2")
	await snap("herds")
	await tap("pack_0")
	await tap("track")
	check(w.active and w.waypoint==r.herd_point(0,0),"Herd route")
	cfg_check()
	w.travel_time=r.CYCLE
	r.step(.1)
	check(r.patrol==-1 and w.waypoint==null and w.travel_target==null,"Migrated group clears pin")
	var p:Vector2=r.herd_point(0,1)
	w.enter(p,true)
	w.packs.tick(.3)
	w.packs.tick(.3)
	var leaders:Array=g.foes.filter(func(f):return f.has("pack") and f.pack.has("herd") and f.pack.member==0)
	check(leaders.size()==1,"Migrant leader")
	if not leaders.is_empty():
		check(leaders[0].pack.has("velocity") and leaders[0].pack.habit==r.Ranges.PROWL,"Herd hunting behaviour")
		var rep:int=g.life.reputation[0]
		g.damage_foe(leaders[0],100000.,Vector2.RIGHT,true)
		check(g.life.reputation[0]==rep+1 and r.marks[0]==1 and r.migrant(p).is_empty(),"Migrant reward")
	g.locals.enter(0,"city")

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://realm_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	r=g.realm
	w=g.wild
	c=g.politics
	economy()
	await tap("#adventure_open")
	await tap("#atlas15_open")
	await tap("#realm15")
	check(g.page=="realm15" and paused,"Realm opened")
	await snap("roads")
	await tap("back")
	check(g.page=="atlas15","Back")
	await tap("#realm15")
	await fortress()
	r.stores.fill(0)
	await mission(false)
	await mission(true)
	g.domain.heat.fill(0.)
	await migration()
	panel()
	await tap("escort")
	check(w.active and g.life.is_escort() and w.travel_target==w.center(g.life.order.to),"Existing escort integration")
	cfg_check()
	g.queue_free()
	await frames()
	print("Realm 0.15 · checks ",checks," · failed ",errors.size())
	quit(0 if errors.is_empty() else 1)
