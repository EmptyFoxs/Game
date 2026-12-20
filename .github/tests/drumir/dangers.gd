extends SceneTree

const Plan=preload("res://delves/strata.gd")
var g
var d
var w
var l
var checks:=0
var failures:=[]
var capture:=OS.get_environment("CAPTURE")

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,tag:String):
	checks+=1
	if not ok:
		failures.append(tag)
		push_error(tag)

func shot(label:String):
	if capture=="":return
	g.update_camera(1.)
	g.hud.queue_redraw()
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(capture+"/"+label+".png")

func connected(plan,locked:bool)->Dictionary:
	var seen:={}
	var todo:=[Vector2i(plan.result.start)]
	var grille:Rect2=plan.result.gate.grow(.35)
	while not todo.is_empty():
		var p:Vector2i=todo.pop_back()
		if seen.has(p) or not plan.open(p) or locked and grille.has_point(Vector2(p)):continue
		seen[p]=true
		for v in [Vector2i.RIGHT,Vector2i.UP,Vector2i.LEFT,Vector2i.DOWN]:todo.append(p+v)
	return seen

func maps():
	var unique:={}
	for region in 36:
		for floor_id in Plan.BOOK[region][1].split("|").size():
			for index in range(1,Plan.LAYOUTS+1):
				var plan=Plan.new(region,floor_id,index)
				var floor_data:Dictionary=plan.result
				var label:="%d/%d/%d"%[region,floor_id,index]
				var before:=connected(plan,true)
				var after:=connected(plan,false)
				var key:=hash(floor_data.walls)
				check(not unique.has(key),"duplicate layout "+label)
				unique[key]=true
				check(floor_data.traps.size()>=(4+floor_id if floor_data.mode==2 else 1),"trap placement "+label)
				for s in floor_data.sites:
					check(after.has(Vector2i(s.pos)) and before.has(Vector2i(s.pos))==(s.key!="relic"),"door access "+s.key+" "+label)
				for p in floor_data.enemies+floor_data.traps:
					check(before.has(Vector2i(p)),"obstructed encounter "+label)
	check(unique.size()==1020,"all alternate layouts")

func dungeon():
	l.enter(13,"dungeon")
	check(l.data.layout==0 and l.data.mode==0,"first run unchanged")
	var grid:int=hash(l.data.walls)
	for variant in range(1,4):
		g.command("guide_open")
		g.command("guide_replay")
		await shot("restart"+str(variant))
		g.command("guide_reset")
		check(l.data.layout==variant and l.data.mode==variant and hash(l.data.walls)!=grid,"new dungeon "+str(variant))
		grid=hash(l.data.walls)
		g.command("guide_open")
		await shot("map"+str(variant))
		g.command("guide_back")
		var before:int=g.gear.materials[4]
		if variant==1:check(g.foes[0].veteran,"elite guard")
		for f in g.foes:g.damage_foe(f,999999.,Vector2.ZERO,true)
		if variant==1:check(g.gear.materials[4]>=before+2,"extra crystals")
		var pearls:int=g.gear.pearls
		for key in ["secret","relic","chest"]:
			var silver:int=g.town.data.silver
			g.hero.position=g.floor_pos(l.sites[key].pos)
			l.use(key)
			if key=="chest" and variant==3:check(g.town.data.silver==silver+34,"clean floor bounty")
		check(g.gear.pearls==pearls+int(variant==2),"trap route reward")
		g.command("pause")
		g.command("title")
		g.load_profile()
		g.command("continue")
		check(l.active and l.data.layout==variant and hash(l.data.walls)==grid and g.foes.is_empty(),"saved plan "+str(variant))
		check(l.done("relic") and l.done("chest") and l.done("secret"),"saved loot "+str(variant))
		g.hero.position=g.floor_pos(l.sites.down.pos)
		l.use("down")
		check(l.level==1 and l.data.layout==variant,"lower floor seed")
		l._leave()
		check(l.level==0 and hash(l.data.walls)==grid and g.foes.is_empty(),"back up to same floor")
		await process_frame
	l.enter(0,"dungeon")
	check(l.data.layout==0,"fresh layout in another region")

func titan(i:int):
	for f in g.foes:
		if not f.dead and f.has("eclipse") and f.eclipse.id==i:return f
	return null

func encounters():
	for epoch in 3:
		w.travel_time=epoch*d.PERIOD+1.
		for id in 4:
			var info:="%d/%d"%[epoch,id]
			var p:Vector2=d.spot(id,epoch)
			var region:int=d.area(id,epoch)
			check(w.data.land(p) and w.region(p)==region and p.distance_to(w.center(region))>w.packs.SAFE+10,"clear of town "+info)
			w.enter(p+Vector2.DOWN*3.8)
			await process_frame
			for j in 22:g.step(1./60.)
			var f=titan(id)
			check(f!=null,"spawn "+info)
			if f==null:continue
			check(f.active and f.eclipse.crown.visible and f.pack.home.distance_to(p)<.05,"unique rig and free arena "+info)
			check(f.hunt.color==d.COLORS[id] and f.level==d.rank(id,epoch),"boss identity "+info)
			check(g.foes.size()<=w.packs.MAX_LIVE,"spawn budget "+info)
			g.grace=0.
			g.invulnerable=0.
			f.cool=0.
			f.eclipse.next=0.
			f.hp=f.maximum*.45
			g.step(1./60.)
			check(f.style=="sigil" and f.wind>0. and f.hunt.targets.size()>=3,"telegraph "+info)
			var hp:float=g.hp
			for n in 28:g.step(1./60.)
			check(g.hp==hp,"windup before damage "+info)
			if epoch==0:await shot("titan"+str(id))
			if epoch==1:g.invulnerable=4.
			for n in 51:g.step(1./60.)
			check((g.hp==hp)==(epoch==1),"hit and dodge "+info)
			g.hp=g.max_hp
			g.invulnerable=4.
			for n in 48:g.step(1./60.)
			check(f.eclipse.cast==2,"second wave in rage "+info)
			var money:int=g.town.data.silver
			var pearls:int=g.gear.pearls
			g.damage_foe(f,999999.,Vector2.ZERO,true)
			w.packs.kill(f)
			check(g.town.data.silver==money+44+f.level and g.gear.pearls==pearls+(2 if epoch==0 else 1),"single reward "+info)
			check(not d.ready(id) and d.wins[id]==epoch+1 and not w.packs.boss_down(region),"independent ledger "+info)
			var cfg=ConfigFile.new()
			check(cfg.load(g.save_path)==OK,"file saved "+info)
			d.read_save(cfg)
			check(not d.ready(id) and d.candidate(p).is_empty(),"no duplicate on re-entry "+info)
			await process_frame

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://danger_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	d=g.dangers
	w=g.wild
	l=g.locals
	g.command("adventure_open")
	g.command("adv_boss")
	check(g.page=="dangers" and not d.brief().is_empty(),"poster")
	await shot("hunt")
	g.command("danger_pick_3")
	check(d.selected==3,"choose distant quarry")
	g.command("danger_back")
	check(g.page=="adventure","back")
	g.command("adv_boss")
	g.command("danger_pick_0")
	g.command("danger_walk")
	check(g.page=="" and w.active and w.waypoint==d.spot(0,0) and w.travel_target==w.waypoint,"route from plaza")
	for frame in 1200:
		g.step(1./60.)
		var f=titan(0)
		if f and f.active:break
	check(titan(0)!=null and titan(0).active and w.travel_target==null,"walk to arena")
	w.enter(w.START)
	g.command("world_map")
	g.command("chart_unset")
	await shot("camps")
	if capture!="":
		check(not w.atlas._camps.is_empty(),"map shows active bosses")
		for j in w.atlas._camps:
			w.atlas.tap(w.atlas._camps[j])
			check(d.index_at(w.atlas._point)==j,"crown selects boss "+str(j))
		await shot("selected")
	else:w.atlas._pin(d.spot(1,d.cycle()),w.atlas.Focus.PIN)
	g.command("chart_mark")
	check(d.target>=0 and w.waypoint==d.spot(d.target,d.cycle()),"boss waypoint from map")
	w.travel_time=d.PERIOD+.1
	g.step(.05)
	check(w.waypoint==null and d.target==-1,"expiry clears obsolete pin")
	await encounters()
	await dungeon()
	var transfer=preload("res://profiles/transfer.gd").new()
	var cfg=ConfigFile.new()
	check(cfg.load(g.save_path)==OK,"ready to transfer")
	var restored=transfer.decode(transfer.encode(cfg))
	check(restored!=null and restored.get_value("district","layouts")==l.layouts and restored.get_value("titans","wins2")==3,"save export and import")
	g.queue_free()
	await process_frame
	if capture=="":maps()
	print("DANGERS  ",checks," checks, ",failures.size()," failures  ",failures.slice(0,8))
	quit(int(not failures.is_empty()))
