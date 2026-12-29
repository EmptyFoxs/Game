extends "clasp34.gd"

var attacked:=0
var released:=0
var travelled:=0.
var shelved_chest:=OS.get_environment("WATCH16_SHELF")=="1"
var begin_at:=OS.get_environment("WATCH16_OPENING")=="1"

func photo(label:String,side:int):
	if label.begins_with("watch16"):await take("memory-"+label+str(side))

func before_walls(side:int):
	if full or begin_at:
		await prepare_gem(side)
		await collect(side)
		await smith(side)
		await guardroom(side)
		await bracelets(side)
		await menu_action("guide_saga")
		await hit("begin")
		return
	save="user://watch16_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(key)
	for n in 17:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
	g.saga.paid=17
	g.saga.traces={16:side}
	g.saga.field.choice={16:side}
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
	await road(Vector2(1,77),"south")
	await road(w.center(1)+l.DOOR,"gate","door1")

func breach(side:int):
	if not failed.is_empty():return
	if not ok(l.kind=="city" and l.region==1 and l.saga_site()=="companion" and l.visitor=="Клоп","briefing available"):return
	await venue("companion")
	if not ok(l.siege_briefing(),"at the scout"):return
	await press("guide_siege")
	var battle=g.siege
	if not ok(battle.active and battle.region==1 and not battle.defending and battle.support.speaker=="Клоп","Klop joined assault"):return
	if side==0:
		await press("siege_support")
		if not ok(battle.support.used and battle.gate_hp<battle.gate_max*.5,"Klop lowered the bar"):return
	var phases:={}
	var ram:=false
	for i in 4700:
		if not failed.is_empty() or g.resolving or g.hp<=0:break
		if not phases.has(battle.phase):
			phases[battle.phase]=true
			print("WATCH16 phase ",battle.phase," gate ",battle.gate_hp," position ",l._pos()," hp ",g.hp," t ",i)
			await photo("watch16-siege-"+str(battle.phase),side)
		var d:=INF
		var aim:=Vector2.ZERO
		for f in g.foes:
			if f.dead or not f.active:continue
			var axis:Vector2=g.xz(f.node.position)-l._pos()
			if axis.length()<d and l.clear_path(l._pos(),l._pos()+axis,.05):
				d=axis.length()
				aim=axis
		if i%30==0:
			if battle.phase==0 and battle.ram_wait<=0.:await press("siege_ram")
			elif (battle.phase==1 and d>5.) or (battle.phase==2 and not l.near("flag")):await press("siege_focus")
		if d<6.5 and g.state in ["idle","run"] and i%6==0:_attack(0,aim)
		if d<4.7 and g.powder_cd<=0.:_attack(5,aim)
		if d<7. and g.ghost==null and g.cooldown[3]<=0 and g.history.size()>2 and i%23==0:_attack(3,aim)
		recover()
		var prev:Vector2=l._pos()
		frame_inside()
		travelled+=l._pos().distance_to(prev)
		ram=ram or battle.ram_wait>0.
	if not ok(battle.won and g.hp>0. and phases.size()==3 and battle.kills>0 and battle.progress>=1. and ram,"live siege "+str([phases,battle.won,battle.kills,battle.progress,g.hp,l._pos(),g.page])):return
	attacked+=1
	await process_frame
	await process_frame
	print("WATCH16 end siege ",attacked," kills ",battle.kills," position ",l._pos()," hp ",g.hp)
	if not ok(l.kind=="city" and l.saga_site()=="castle" and not g.saga.receipt and g.saga.field.watch.captured and g.saga.field.watch.helped==(side==0),"siege is only the first part"):return
	await reload_local()
	if not ok(l.saga_site()=="castle" and g.saga.field.watch.captured and g.saga.field.watch.helped==(side==0),"remembered victory"):return
	await venue("castle")

func under_arch(side:int):
	if not failed.is_empty():return
	var coffer:="watch16_coffer"
	if not ok(l.saga_site()==coffer and not l.near(coffer) and l.root.has_node("Cast_Клоп") and l.root.get_node(coffer).mesh.get_surface_count()==1,"coffer and Klop"):return
	await photo("watch16-arch",side)
	await venue(coffer)
	await hit("release")
	if not ok(not g.saga.field.watch.open and g.saga.field.note!="","resist crooked chain"):return
	await hit("right")
	var tilted:Array=g.saga.field.watch.vents.duplicate()
	await pause_saga()
	if not ok(tilted==g.saga.field.watch.vents and tilted==[0,1,3],"chain after shelving"):return
	await venue(coffer)
	var left:=1 if g.saga.field.choice[16]==0 else 2
	for i in left:await hit("left")
	await photo("watch16-chain",side)
	if side==1:await hit("right")
	await hit("release")
	if not ok(g.saga.field.watch.open and not g.saga.receipt,"opened on marks"):return
	await reload_local()
	if not ok(g.saga.field.watch.open and l.saga_site()==coffer,"saved open"):return
	await venue(coffer)
	var coins:int=g.town.data.silver
	var before:Vector2=l._pos()
	await hit("give" if side==0 else "wax")
	if not ok(g.saga.receipt and g.saga.paid==18 and g.saga.traces.get(17)==side and g.saga.field.choice.get(17)==side and g.saga.answers[17]==-1 and not l.root.has_node("Cast_Клоп"),"017 signed"):return
	await press("saga_next")
	if not ok(g.saga.current()==18 and g.saga.echo(18)!="" and before==l._pos() and g.town.data.silver==coins+g.saga.silver(17),"018 begins in place"):return
	await hit("begin")
	await reload_local()
	if not ok(l.sites[coffer].title==g.saga.field.result(17)[0] and g.saga.paid==18 and g.saga.field.choice.get(17)==side,"persistent coffer"):return
	await revisit(coffer)
	await venue("exit")

func prepare_empty_chest():
	if not failed.is_empty():return
	await venue("dungeon")
	if not ok(l.kind=="dungeon" and g.saga.current()==17 and not g.saga.field.watch.captured and not l.sites.has("ruata34_door"),"no prisoners before assault"):return
	await crossing_inside("chest")
	if not ok(l.done("chest") and not g.saga.ready() and not g.saga.field.ruata.ring,"ordinary visit"):return
	await inside_walk("exit")

func take_chest(side:int):
	if not failed.is_empty():return
	if not ok(l.kind=="city" and l.saga_site()=="dungeon","stairs"):return
	if side:
		await venue("exit")
		var c:Vector2=w.center(1)
		if not ok(w.active and l.saga_world_point()==c+l.DEPTH and l.saga_site()=="depth","show underground entrance"):return
		await menu_action("guide_saga")
		var prior:Vector2=w.pos()
		await hit("map")
		if not ok(g.page=="atlas" and w.atlas._point==c+l.DEPTH and w.pos()==prior and w.travel_target==null,"preview stairs"):return
		await press("chart_back")
		await road(c+Vector2(7,10),"south hill")
		await road(c+Vector2(-7,10),"south stairs")
		await road(c+l.DEPTH,"under","depth1")
	else:await venue("dungeon")
	var drow:="ruata34_door"
	if not ok(l.kind=="dungeon" and l.saga_site()==drow and l.root.has_node("Cast_Инерион") and l.root.has_node("Cast_Руата") and l.root.get_node(drow).mesh.get_surface_count()==1 and not g.saga.receipt,"two cells and live prisoners"):return
	await photo("watch16-doors",side)
	await press("guide_open")
	for key in ["guide_walk:ruata34_door@","guide_walk:cup34_cell@"]:
		if not ok(g.hud.zones.has(key),"marker "+key):return
		for other in g.hud.zones:
			if key!=other and other.ends_with("@"):
				if not ok(not g.hud.zones[key].intersects(g.hud.zones[other]),"separate "+key+" "+other):return
	await press("guide_back")
	await inside_walk(drow)
	await photo("watch16-cloak",side)
	var wearer:=1-side if alternate else side
	await hit("runner" if wearer else "wounded")
	if not ok(g.saga.field.ruata.cloak==wearer and g.page=="" and not g.saga.field.ruata.ring,"pass to real visitor"):return
	await reload_local()
	if not ok(g.saga.field.ruata.cloak==wearer,"saved cloak"):return
	if shelved_chest and side and not full:
		await menu_action("guide_saga")
		for key in ["saga_shelf","saga_pause","saga_close"]:await press(key)
		if not ok(not g.saga.active and not l.done("chest"),"chest while book closed"):return
		await crossing_inside("chest")
		if not ok(l.done("chest") and not g.saga.field.ruata.ring,"no passive credit"):return
		await menu_action("guide_saga")
		await press("saga_play")
		await hit("resume")
	var coins:int=g.town.data.silver
	if l.done("chest"):
		if not ok(l.saga_site()=="ruata34_bottom" and not l.usable("chest"),"no duplicate loot"):return
		for k in 10:
			fight_inside()
			if not failed.is_empty():return
			await menu_action("guide_walk:ruata34_bottom")
			for j in 1200:
				if l.danger() or (l.trail.is_empty() and l.target==""):break
				frame_inside()
			if g.saga.field.ruata.ring:break
		if not ok(g.town.data.silver==coins and not l.sites.has("ruata34_bottom") and l.near("chest"),"under the boards without payout"):return
	else:
		if not ok(not side and l.saga_site()=="chest","new chest"):return
		await crossing_inside("chest")
		if not ok(g.town.data.silver>coins,"ordinary reward"):return
	await photo("watch16-keys",side)
	if not ok(g.saga.field.ruata.ring and l.done("chest") and not g.saga.receipt,"Tavor's ring"):return
	await reload_local()
	if not ok(g.saga.field.ruata.ring and l.done("chest") and not l.sites.has("ruata34_bottom") and l.saga_site()==("ruata34_door" if side else "cup34_cell"),"keys sent to correct door"):return

func send_signals(side:int):
	var r=g.saga.field.ruata
	if side:
		for i in 3:
			if r.lit(g.saga)==1:break
			await hit("wait")
		await hit("step")
	else:await hit("call"+str((r.signal_at(g.saga,0)+1)%3))
	if not ok(g.saga.field.note!="" and r.pace==0,"wrong signal or detected"):return
	if side:await hit("step")
	else:await hit("call"+str(r.signal_at(g.saga,0)))
	if not ok(r.pace==1,"first movement"):return
	var here:String=l.saga_site()
	var turn:int=r.turn
	var reply:bool=r.sent
	await photo("watch16-response" if reply else "watch16-request",side)
	if reply:await pause_saga()
	else:await reload_local()
	r=g.saga.field.ruata
	if not ok(l.saga_site()==here and r.pace==1 and r.turn==turn and r.sent==reply and r.plan==side,"saved partial release"):return
	await inside_walk(here)
	if side:
		for i in 7:
			if g.saga.receipt or r.sent!=reply:break
			await hit("wait" if r.lit(g.saga)==r.pace+1 else "step")
	else:
		for i in [1,2]:await hit("call"+str(r.signal_at(g.saga,i)))

func two_doors(side:int):
	if not failed.is_empty():return
	var first:="ruata34_door" if side else "cup34_cell"
	var last:="cup34_cell" if side else "ruata34_door"
	await inside_walk(first)
	await hit("both" if side else "side")
	await hit("revise")
	await hit("side" if side else "both")
	await send_signals(side)
	if not ok(g.page=="" and not g.saga.receipt and g.saga.field.ruata.sent and l.saga_site()==last and l.near(first),"must cross to second door"):return
	await reload_local()
	await inside_walk(last)
	if not ok(l.near(last) and not l.near(first,1.34),"walked to the other side"):return
	var coins:int=g.town.data.silver
	await send_signals(side)
	if not ok(g.saga.receipt and g.saga.paid==19 and g.saga.answers[18]==side and g.saga.field.choice.get(18)==side and g.saga.traces.get(18)==(1-side if alternate else side),"separate vow and pass"):return
	if not ok(not l.root.has_node("Cast_Инерион") and not l.root.has_node("Cast_Руата") and not l.sites.has("ruata34_bottom") and g.town.data.silver==coins+g.saga.silver(18),"two empty cells"):return
	await photo("watch16-receipt",side)
	await reload_local()
	if not ok(g.saga.receipt and g.saga.paid==19 and g.saga.answers[18]==side and not l.root.has_node("Cast_Руата") and l.done("chest"),"receipt after restart"):return
	await revisit(first)
	await revisit(last)
	await photo("watch16-empty",side)
	await menu_action("guide_saga")
	await press("saga_next")
	if not ok(g.saga.current()==19 and not g.saga.receipt and not g.saga.ready() and g.saga.paid==19 and g.town.data.silver==coins+g.saga.silver(18),"019 just beginning"):return
	released+=1

func doors_checked():
	var nav=preload("res://journey/navigation.gd").new()
	const Floor=preload("res://delves/strata.gd")
	const Drow=preload("res://saga/ruata34.gd")
	const Reprise=preload("res://delves/reprise34.gd")
	for i in Floor.LAYOUTS+1:
		var plan=Floor.new(1,0,i)
		preload("res://delves/landmarks.gd").new().draw(plan)
		var data:Dictionary=plan.result
		nav.setup(data)
		nav.walls.append(data.gate)
		var at:=Drow.drow_pos(data)
		ok(nav.valid(at,.4) and nav.valid(at+Vector2(0,-.77),.33) and not nav.plan(data.start,at).is_empty(),"reachable "+str(i))
		ok(at.distance_to(Drow.Cup.cell_pos(data))>3.2,"two doors "+str(i))
		var width:=.68 if Drow.Cup.recess(data,1) else 1.
		ok(nav.clear(at+Vector2(-width,-.32),at+Vector2(width,-.32),.135),"door clear of pillars "+str(i))
		if i:ok(at.distance_to(Reprise.point(nav,data))>2.4,"tool clear "+str(i))
		for site in data.sites:ok(at.distance_to(site.pos)>1.9,"clear of "+site.key)
		for trap in data.traps:ok(at.distance_to(trap)>1.15,"clear of spikes")

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("WATCH16_SHOTS")
	doors_checked()
	for side in 2:
		if not failed.is_empty():break
		await before_walls(side)
		if side and not shelved_chest and not full:await prepare_empty_chest()
		await breach(side)
		await under_arch(side)
		await take_chest(side)
		await two_doors(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==24,"twenty-four frames")
	if failed.is_empty():ok(attacked==2 and released==2 and travelled>20.,"two sieges and two releases")
	print("WATCH16 ",count," checks ",restored+indoor_loads," restarts ",local_steps," steps ",taps," taps ",snapshots," frames, ",attacked," assaults, ",released," releases, failures ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
