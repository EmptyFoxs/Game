extends "roar34.gd"

# Fixture or the complete interactive 000–014. From the moment the field
# route is selected all gathering, walking, encounters and decisions use HUD.
var goldsmiths:=0
var messengers:=0
var harvests:=0
var alternate:=OS.get_environment("CLASP34_REVERSE")=="1"

func photo(label:String,side:int):
	if label.begins_with("clasp"):await take("memory-"+label+str(side))

func prepare_gem(side:int):
	if full:
		await get_ready(side)
		await beaters(side)
		await in_town(side)
		await levers(side)
		await name_bear(side)
		await menu_action("guide_saga")
		await hit("begin")
		return
	save="user://clasp_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(key)
	for n in 15:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
	g.saga.paid=15
	g.saga.traces={14:side}
	g.saga.field.choice={14:side}
	g.saga._prepare()
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await press("quarter")
	await menu_action("guide_saga")
	await press("saga_play")
	await hit("begin")
	await venue("exit")
	await press("world_open")
	await road(Vector2(-88,45),"west")
	await road(w.center(4)+Vector2(9,3),"arrival4")

func inspect_gate(id:int):
	# Unlike doors and camps, a deposit may lie outside the town tile.
	if w.objs.has(w.focus) and w.objs[w.focus].has("slot"):
		var tile:Vector2i=w.cell(w.objs[w.focus].pos)
		ok(w.chunks.has(tile) and w.region(w.objs[w.focus].pos)==4,"forest resource streamed")
	else:super.inspect_gate(id)

func clear_deposit():
	# Approaching the same resource from a different path may bring a patrol
	# into range. A blow interrupts the harvest. Defend, then start again.
	await process_frame
	for i in 1100:
		if not failed.is_empty():return
		if not w.danger() and g.state=="idle" and i>=34:break
		var gap:=INF
		var axis:=Vector2.ZERO
		for guard in g.foes:
			if guard.dead or not guard.active:continue
			var d:Vector2=g.xz(guard.node.position)-w.pos()
			if d.length()<gap:
				gap=d.length()
				axis=d
		if gap<9. and g.state in ["idle","run"] and i%6==0:_attack(0,axis)
		if gap<4.8 and g.powder_cd<=0.:_attack(5,axis)
		if gap<7. and g.ghost==null and g.cooldown[3]<=0. and g.history.size()>2 and i%12==0:_attack(3,axis)
		recover()
		advance()
		if i%42==0:await process_frame
	ok(not w.danger() and g.state=="idle","deposit reachable after a blow")

func collect(side:int):
	if not failed.is_empty():return
	if not ok(g.saga.current()==15 and g.saga.field.playing(g.saga) and l.saga_site()=="forest34","015 active"):return
	await mark(15,0)
	if not failed.is_empty():return
	var place:Dictionary=w.objs[w.focus]
	if not ok(place.node.has_node("Cast_Таали") and place.node.get_node("Feathers").mesh.get_surface_count()==1,"Taali and bow"):return
	if full:
		var actor=w.objs[g.saga.field.id(12,2)].node.get_node("Cast_Таали")
		if not ok(not actor.is_visible_in_tree(),"only one Taali"):return
	await hit("resume")
	await photo("clasp-arrows",side)
	await press("world_use")
	await hit("lift")
	if not ok(g.page=="" and g.saga.field.clasp.lifted and not place.node.has_node("Cast_Таали") and l.saga_site()=="gather","carried stone"):return
	await relaunch()
	if not failed.is_empty():return
	for i in 12:advance()
	var p:Vector2=l.saga_world_point()
	var key:=""
	for match_site in w.nearby():
		if match_site.has("slot") and match_site.pos==p and w.region(p)==4:key=match_site.key
	if not ok(not key.is_empty() and g.saga.field.clasp.scrap<0,"guide to harvest in forest "+str(p)):return
	var before:Vector2=w.pos()
	await menu_action("guide_saga")
	await hit("map")
	if not ok(g.page=="atlas" and w.atlas._point==p and w.pos()==before and w.travel_target==null,"map preview without movement"):return
	await press("chart_back")
	if not ok(g.page=="" and w.pos()==before and w.travel_target==null,"stay on shore"):return
	await road(p,"jig",key)
	if not failed.is_empty():return
	var work=w.harvest
	if not ok(work.active() and work.key==key and work.live(),"live deposit"):return
	var item:int=work.item
	var amount:int=g.gear.materials[item]
	var photographed:=false
	for attempt in 3:
		for n in 530:
			if not failed.is_empty() or not work.active():break
			if not work.final and work.recovery<=0. and absf(work.cursor()-work.center)<.035:
				if not photographed:
					await photo("clasp-gather",side)
					photographed=true
				await press("harvest_hit")
			advance()
		if g.saga.field.clasp.scrap==item or not failed.is_empty():break
		print("CLASP34 interrupted ",key," stage ",work.stage," of ",work.rounds," notice ",g.notice," danger ",w.danger()," hp ",g.hp)
		if not ok(work.stage<work.rounds and g.saga.field.clasp.scrap<0 and not g.saga.receipt,"no progress for interruption"):return
		await clear_deposit()
		if not failed.is_empty():return
		if w.pos().distance_to(p)>1.15:await road(p,"jig-return",key)
		else:await press("world_use")
		if not ok(work.active() and work.key==key and work.live(),"resume real harvest"):return
	if not ok(work.stage==work.rounds and work.failed==0 and g.gear.materials[item]>amount and g.saga.field.clasp.scrap==item,"one successful harvest"):return
	await relaunch()
	if not failed.is_empty():return
	if not ok(g.saga.field.clasp.scrap==item and l.saga_site()=="door" and l.saga_world_point()==w.center(4)+l.DOOR,"saved offcuts"):return
	await road(w.center(4)+l.DOOR,"town","door4")
	if not ok(l.kind=="city" and l.saga_site()=="forge","forge marked"):return
	harvests+=1

func pause_saga():
	if not failed.is_empty():return
	if g.page=="":await menu_action("guide_saga")
	for key in ["saga_shelf","saga_pause","saga_close"]:await press(key)
	if not ok(not g.saga.active and g.page=="","saga put down"):return
	await reload_local()
	if not ok(not g.saga.active,"saved inactive"):return
	await menu_action("guide_saga")
	await press("saga_play")
	if not ok(g.saga.active and g.saga.field.playing(g.saga),"saga picked up"):return
	await hit("resume")

func smith(side:int):
	if not failed.is_empty():return
	var key:="clasp34_seam"
	await venue("forge")
	if not ok(l.saga_site()==key and l.valid(l.sites[key].pos,.4) and l.root.has_node("Cast_Таали"),"Taali at the forge"):return
	await venue(key)
	await hit("heat")
	if not ok(g.saga.field.note!="" and not g.saga.field.clasp.hot,"protect stone"):return
	await hit("remove")
	await hit("bend")
	if not ok(g.saga.field.note!="" and not g.saga.field.clasp.hot,"no cold bend"):return
	await hit("heat")
	await hit("clasp" if side else "call")
	await hit("back")
	if not ok(g.saga.field.clasp.cut<0 and g.saga.field.clasp.hot,"change seam"):return
	await hit("call" if side else "clasp")
	await hit("join")
	if not ok(g.saga.field.note!="" and not g.saga.field.clasp.cooled,"no misaligned die"):return
	var arrow:="right" if g.saga.field.clasp.notch(g.saga)<=4 else "left"
	await hit(arrow)
	var first:int=g.saga.field.clasp.turn
	if side:await pause_saga()
	else:await reload_local()
	if not ok(g.saga.field.clasp.turn==first and first!=0 and g.saga.field.clasp.cut==side and g.saga.field.clasp.bare and g.saga.field.clasp.hot,"saved ring"):return
	await photo("clasp-forge",side)
	await venue(key)
	await photo("clasp-dial",side)
	for i in 4:
		if g.saga.field.clasp.turn==g.saga.field.clasp.notch(g.saga):break
		await hit(arrow)
	await hit("join")
	if not ok(g.saga.field.clasp.cooled and not g.saga.receipt,"cooled but not seated"):return
	await reload_local()
	await venue(key)
	var cash:int=g.town.data.silver
	var gain:int=g.saga.silver(15)
	var before:Vector2=l._pos()
	await hit("seat")
	if not ok(g.saga.receipt and g.saga.traces.get(15)==side and g.saga.field.choice.get(15)==side and not l.root.has_node("Cast_Таали"),"015 outcome"):return
	await press("saga_next")
	if not ok(g.saga.current()==16 and g.saga.echo(16)!="" and before==l._pos(),"016 remembers"):return
	await hit("begin")
	await reload_local()
	if not ok(g.town.data.silver==cash+gain and g.saga.paid==16 and l.sites[key].title==g.saga.field.result(15)[0],"receipt and permanent forge"):return
	await revisit(key)
	goldsmiths+=1

func inside_walk(key:String):
	if not failed.is_empty():return
	for n in 10:
		fight_inside()
		if not failed.is_empty():return
		await menu_action("guide_walk:"+key)
		if not failed.is_empty():return
		for i in 1500:
			if not l.active or l.kind!="dungeon" or l.danger() or g.page!="" or (l.trail.is_empty() and l.target==""):break
			frame_inside()
		if not l.active or l.kind!="dungeon" or g.page!="":break
	print("CLASP34 ",key," ",l._pos()," hp ",g.hp," casts ",underground)
	if key=="exit":ok(not l.active or l.kind=="city","actual stairs")
	else:ok(g.page=="saga" and l.near(key),"opened at "+key)

func guardroom(side:int):
	if not failed.is_empty():return
	await venue("exit")
	await venue("exit")
	var c:Vector2=w.center(1)
	if not ok(l.saga_world_point()==c+l.DEPTH and l.saga_site()=="depth","hill descent"):return
	if side==0:
		await road(Vector2(1,77),"south")
		await road(c+l.DOOR,"hill","door1")
		if not failed.is_empty():return
		if not ok(l.saga_site()=="dungeon","cell via town"):return
		await venue("dungeon")
	else:
		await road(w.center(4)+Vector2(1,13),"south4")
		await road(Vector2(-88,45),"home")
		await road(Vector2(8,1),"yasny")
		await road(Vector2(145,-9),"north")
		await road(c+Vector2(-13,-1),"arrival1")
		await road(c+Vector2(-17,10),"around hill")
		await road(c+Vector2(-7,10),"south entrance")
		await road(c+l.DEPTH,"den","depth1")
	if not failed.is_empty():return
	var cell:="cup34_cell"
	var hook:="cup34_hook"
	if not ok(l.active and l.kind=="dungeon" and l.level==0 and l.region==1 and l.saga_site()==cell,"ordinary floor"):return
	if not ok(l.root.has_node("Cast_Инерион") and l.root.get_node(cell).material_override==l.hollows._material and not l.sites.has(hook) and not g.saga.receipt,"real prisoner"):return
	var cleared:bool=l.done("chest")
	await inside_walk(cell)
	await hit("promise")
	if not ok(g.page=="" and l.saga_site()==hook and l.sites.has(hook) and l.valid(l.sites[hook].pos,.4),"guardroom open"):return
	await reload_local()
	if not ok(g.saga.field.cup.spoken and l.saga_site()==hook,"remembered promise"):return
	await press("guide_open")
	for key in ["guide_walk:cup34_cell@","guide_walk:cup34_hook@"]:
		if not ok(g.hud.zones.has(key),"marker "+key):return
		for other in g.hud.zones:
			if key!=other and other.ends_with("@"):
				if not ok(not g.hud.zones[key].intersects(g.hud.zones[other]),"separate "+key+" "+other):return
	await press("guide_back")
	await photo("clasp-cell",side)
	await inside_walk(hook)
	if not failed.is_empty():return
	var ash:=side
	await hit("key0")
	if side:await reload_local()
	else:await pause_saga()
	if not ok(g.saga.field.cup.examined==1 and l.saga_site()==hook,"one trace"):return
	await inside_walk(hook)
	await hit("key1")
	await hit("key"+str(1-ash))
	if not ok(g.saga.field.note!="" and not g.saga.field.cup.unlocked,"wrong key"):return
	await photo("clasp-keys",side)
	await hit("key"+str(ash))
	if not ok(g.page=="" and g.saga.field.cup.unlocked and l.saga_site()=="exit" and l.done("chest")==cleared,"ash lock, normal chest unchanged"):return
	await reload_local()
	if not ok(g.saga.field.cup.unlocked and l.saga_site()=="exit" and l.done("chest")==cleared,"guardroom after save"):return
	await inside_walk("exit")
	if side:
		if not ok(w.active and l.saga_world_point()==c+l.DOOR,"temple via city gate"):return
		await road(c+Vector2(-7,10),"south stairs")
		await road(c+Vector2(7,10),"south hill")
		await road(c+l.DOOR,"hill","door1")
	if not ok(l.active and l.kind=="city" and l.saga_site()=="temple","temple marked"):return
	await venue("temple")

func bracelets(side:int):
	if not failed.is_empty():return
	var cup:="cup34_bowl"
	if not ok(l.kind=="temple" and l.saga_site()==cup and l.root.get_node(cup).mesh.get_surface_count()==1,"red bowl"):return
	var route:=1-side if alternate else side
	await venue(cup)
	await hit("family" if route else "order")
	await hit("undo")
	await hit("order" if route else "family")
	var bands:=[1,2,0] if route==1 else [2,0,1]
	await hit("band"+str(bands[2]))
	if not ok(g.saga.field.note!="" and g.saga.field.cup.bands.is_empty(),"wrong sequence"):return
	await hit("band"+str(bands[0]))
	await reload_local()
	if not ok(g.saga.field.cup.bands==[bands[0]] and g.saga.field.cup.plan==route,"bracelets remembered"):return
	await venue(cup)
	await photo("clasp-bands",side)
	await hit("band"+str(bands[1]))
	await hit("band"+str(bands[2]))
	await hit("undo")
	await hit("band"+str(bands[2]))
	if not ok(g.saga.field.cup.bands==bands and not g.saga.receipt,"finished but not sent"):return
	var at_bowl:Vector2=l._pos()
	await hit("pack")
	if not ok(g.page=="" and g.saga.field.cup.packed and not g.saga.receipt and l._pos()==at_bowl and l.saga_site()=="exit","ordered bands ready to deliver"):return
	await venue("exit")
	if route==0:
		if not ok(l.saga_site()=="house","family meeting in house"):return
		await venue("house")
		if not ok(l.saga_site()=="cup34_hand" and l.root.has_node("CupApprentice"),"son waits at home"):return
	else:
		if not ok(l.saga_site()=="companion" and l.visitor=="Клоп","scout on the square"):return
	if route==1:await pause_saga()
	else:await reload_local()
	if not ok(g.saga.field.cup.packed and g.saga.field.cup.plan==route and g.saga.field.cup.bands==bands,"remember delivery route"):return
	await venue("cup34_hand" if route==0 else "companion")
	await hit("two" if route==0 else "moon")
	if not ok(g.saga.field.note!="" and not g.saga.receipt,"wrong testimony"):return
	await photo("clasp-delivery",side)
	var cash:int=g.town.data.silver
	var gain:int=g.saga.silver(16)
	var at_door:Vector2=l._pos()
	await hit("one" if route==0 else "fish")
	if not ok(g.saga.receipt and g.saga.traces.get(16)==route and g.saga.field.choice.get(16)==route,"016 outcome"):return
	await press("saga_next")
	if not ok(g.saga.current()==17 and g.saga.echo(17)!="" and l._pos()==at_door,"017 remembers"):return
	await press("saga_close")
	if route==0:
		await revisit("cup34_hand")
		await venue("exit")
	await venue("temple")
	await reload_local()
	if not ok(g.saga.current()==17 and g.saga.paid==17 and l.sites[cup].title==g.saga.field.result(16)[0] and g.town.data.silver==cash+gain,"record after load"):return
	await revisit(cup)
	await photo("clasp-ending",side)
	await venue("exit")
	if not ok(l.kind=="city" and l.saga_site()=="companion" and l.visitor=="Клоп","017 briefing"):return
	messengers+=1

func check_approaches():
	var nav=preload("res://journey/navigation.gd").new()
	const Floor=preload("res://delves/strata.gd")
	const Cup=preload("res://saga/cup34.gd")
	const Reprise=preload("res://delves/reprise34.gd")
	for layout in Floor.LAYOUTS+1:
		var model=Floor.new(1,0,layout)
		preload("res://delves/landmarks.gd").new().draw(model)
		var data:Dictionary=model.result
		nav.setup(data)
		nav.walls.append(data.gate)
		var cell:=Cup.cell_pos(data)
		var width:=.68 if Cup.recess(data,-1) else 1.
		ok(nav.clear(cell+Vector2(-width,-.32),cell+Vector2(width,-.32),.135) and nav.valid(cell+Vector2(0,-.77),.33),"prisoner clear of pillars "+str(layout))
		var hook:=Vector2.INF
		for site in data.sites:
			if site.key=="chest":hook=Cup.hook_pos(site.pos)
		if not ok(hook.is_finite(),"actual chest"):return
		for point in [cell,hook]:
			ok(nav.valid(point,.4) and not nav.plan(data.start,point).is_empty(),"replay layout "+str(layout))
			if layout!=0:ok(point.distance_to(Reprise.point(nav,data))>2.4,"clear of trial "+str(layout))
			for site in data.sites:ok(point.distance_to(site.pos)>1.9,"clear of "+site.key+" "+str(layout))
			for trap in data.traps:ok(point.distance_to(trap)>1.1,"clear of spikes "+str(layout))
	print("CLASP34 ",Floor.LAYOUTS+1," guardrooms checked")

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	check_approaches()
	if not failed.is_empty():
		quit(1)
		return
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("CLASP34_SHOTS")
	for side in 2:
		await prepare_gem(side)
		await collect(side)
		await smith(side)
		await guardroom(side)
		await bracelets(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==18,"eighteen frames")
	if failed.is_empty():ok(goldsmiths==2 and messengers==2 and harvests==2,"two journeys")
	print("CLASP34 ",harvests," harvests ",goldsmiths," seals ",messengers," lists ",count," checks ",restored+indoor_loads," reloads ",length_m," m ",taps," taps ",snapshots," frames, start ",0 if full else 15,", reverse ",alternate,", failures ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
