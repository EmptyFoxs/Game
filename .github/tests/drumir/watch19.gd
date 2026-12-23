extends SceneTree
var g
var h
var w
var checks:=0
var failures:=0
func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")
func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func paint():
	h.queue_redraw()
	await process_frame
	await process_frame
func check_zone(id):
	check(h.zones.has(id),id+" missing "+str(h.size))
	if not h.zones.has(id):return
	var b:Rect2=h.zones[id]
	check(Rect2(Vector2.ZERO,h.size).encloses(b) and b.size.y>=48.,id+" bounds")
	for key in h.zones:
		if key!=id:check(not h.zones[key].intersects(b),key+" overlaps "+id)
func run():
	root.size=Vector2i(1280,720)
	g=load("res://world.tscn").instantiate()
	g.save_path="user://vigil_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	h=g.hud
	w=g.watch
	g.command("enter")
	g.update_camera(1.)
	w.tick(.1)
	check(g.in_city and w.day()==1 and not w.night(),"start in daylight")
	for size in [Vector2i(1280,720),Vector2i(1600,720),Vector2i(2400,1080)]:
		root.size=size
		await paint()
		check_zone("watch_open")
		g.command("watch_open")
		await paint()
		check(paused and g.page=="watch19","modal")
		for cmd in ["watch_back","watch_walk","watch_rest"]:check_zone(cmd)
		g.command("watch_back")
		await paint()
	root.size=Vector2i(1280,720)
	var then:float=w.time()
	var age:float=g.wild.travel_time
	g.command("watch_open")
	w.tick(9.)
	check(w.time()==then,"pause freezes daytime")
	g.command("watch_rest")
	check(w.night() and w.clock()=="18:00" and age==g.wild.travel_time,"rest without resource refresh")
	g.command("watch_goods")
	check(w.sale==-1,"no shopping at a distance")
	g.command("watch_walk")
	var before:Vector3=g.hero.position
	var power:float=g.sun.light_energy
	for frame in 700:
		g.step(1./60.)
		if w.at_shop():break
	check(g.hero.position.distance_to(before)>4. and w.at_shop(),"walk to trader")
	check(g.sun.light_energy<power and is_instance_valid(w.streets.marker),"night lighting and vendor")
	var worker=g.town.walkers[1]
	var guard=g.town.walkers[0]
	check(worker.station==0 and worker.pause>0. and guard.pace>guard.day_pace,"night shift")
	g.town.data.silver=70
	g.command("watch_open")
	await paint()
	check_zone("watch_goods")
	check_zone("watch_veil")
	g.command("watch_veil")
	var balance:int=g.town.data.silver
	check(balance==60 and w.veil>0.,"veil fee")
	g.command("watch_goods")
	check(balance==g.town.data.silver,"one purchase per shift")
	w.elapsed+=121.
	check(w.shift()==w.sale and w.night() and w.day()==2,"midnight is not restock")
	g.command("watch_rest")
	check(not w.night() and w.clock()=="06:00","sunrise")
	g.command("watch_rest")
	var m:int=g.gear.stock(5)
	g.command("watch_goods")
	check(g.gear.stock(5)==m+1 and g.town.data.silver==balance-15,"different goods next night")
	g.command("watch_back")
	g.politics.siege_result(0,false,true)
	w.tick(.1)
	check(g.politics.damage[0]>=60 and w.streets.root.get_child_count()>=10,"visible ruins after siege defeat")
	g.gear.materials[1]=0
	g.gear.materials[0]=0
	var last:int=g.politics.damage[0]
	w.order("repair")
	check(g.politics.damage[0]==last,"no free reconstruction")
	g.gear.materials[1]=18
	g.gear.materials[0]=12
	var rep:int=g.life.reputation[0]
	for k in 2:w.order("repair")
	check(g.politics.damage[0]==0 and w.defense(0)==10 and g.life.reputation[0]==rep+2,"first rebuild")
	w.loss(0)
	check(w.defense(0)==0,"lost beacon")
	for k in 2:w.order("repair")
	check(g.life.reputation[0]==rep+2 and g.gear.stock(1)==6 and g.gear.stock(0)==4,"costs and one-time reward")
	var voices:=[]
	for i in 4:
		g.trail.verdict=i
		check(w.defense(0)==10+g.trail.WALL_BONUS[i],"council carry "+str(i))
		var s:String=w.voice("guard")
		check(not voices.has(s) and not s.is_empty(),"distinct response")
		voices.append(s)
	g.trail.verdict=-1
	g.save_game()
	var cfg=g.profiles.transfer.decode(g.profiles.export_hero(0))
	check(cfg!=null,"transfer")
	var sale:int=w.sale
	w.fresh()
	w.read_save(cfg)
	check(w.restored==1 and w.lanterns==1 and w.veil>0. and w.sale==sale,"load and duplicate protection")
	g.command("world_open")
	await paint()
	w.tick(.1)
	check_zone("watch_open")
	check_zone("watch_sneak")
	check(w.streets.patrol.size()==2,"road patrol")
	if not w.streets.patrol.is_empty():
		var a=w.streets.patrol.front()
		var pos:Vector3=a.position
		g.wild.travel_time+=1.
		w.tick(.1)
		check(a.position.distance_to(pos)>.5 and g.wild.data.land(g.xz(a.position)),"patrol moves over land")
	var p:Vector2=g.wild.pos()
	var f=g.spawn_enemy("knight",p.x,p.y+3.)
	f.road19=true
	g.aim(f.node,Vector2.DOWN)
	g.command("watch_sneak")
	w.veil=0.
	check(w.sneaking and not w.sees(f,.1) and w.suspicion==0.,"rear blind spot")
	g.aim(f.node,Vector2.UP)
	check(not w.sees(f,.1) and w.suspicion>0.,"gradual suspicion")
	await paint()
	var rising:float=w.suspicion
	w.tick(.36)
	check(w.suspicion<rising,"alarm decays")
	for k in 150:
		w.tick(1./30.)
		if w.sees(f,1./30.):break
	check(f.active and not w.sneaking,"detection")
	w.set_sneak(true)
	check(not w.sneaking,"combat lock")
	f.active=false
	f.node.position=g.hero.position+Vector3(.1,0.,.5)
	w.set_sneak(true)
	check(w.sees(f,.03) and not w.sneaking,"close contact")
	f.active=false
	f.node.position=g.hero.position+Vector3(0,0,9.)
	w.set_sneak(true)
	g.action(0)
	check(not w.sneaking,"attacking reveals hero")
	f.hunt={"color":Color.WHITE}
	f.level=2
	var speed:float=f.speed
	w.night_hunter(f,2)
	check(f.speed>speed and f.dusk19,"hunter")
	var health:int=f.hp
	w.night_hunter(f,1)
	check(f.hp>health and "огней" in f.title,"second hunter")
	g.foes.erase(f)
	f.node.queue_free()
	for i in 36:
		g.locals.enter(i,"city")
		w.tick(.03)
		check(w.local() and w.merchant().is_finite(),"market "+str(i))
		if i==0:
			await paint()
			check_zone("watch_open")
		g.hero.position=g.floor_pos(w.merchant())
		check(w.at_shop(),"trade reachable "+str(i))
		await process_frame
	g.queue_free()
	await process_frame
	await process_frame
	print("WATCH19 ",checks," checks, ",failures," failures")
	quit(int(failures>0))
