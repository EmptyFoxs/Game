extends "dome34.gd"

var travelled:=0.
var attacked:=0

# Only the preceding book history is prepared. Two fresh mages travel the
# same coastline, operate the actual grate, take the fortress and return.
func inspect_gate(id:int):
	if w.focus==g.saga.field.id(33,0) or w.objs.get(w.focus,{}).has("slot"):
		ok(w.chunks.has(w.cell(w.pos())),"streamed coast or deposit")
	else:super.inspect_gate(id)

func photo(label:String,side:int):
	await take("memory-"+label+str(side))

func start33(side:int):
	save="user://drop34_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(key)
	for n in 33:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
	g.saga.paid=33
	g.saga.traces[32]=side
	g.saga._prepare()
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await press("world_open")
	await menu_action("guide_saga")
	await press("saga_play")
	await coast33(side)

func coast33(side:int):
	await hit("begin")
	if not ok(l.saga_world_point()==Vector2(-245,10) and l.saga_site()=="forest34","guide to western bank"):return
	var origin:Vector2=w.pos()
	await menu_action("guide_saga")
	await hit("map")
	if not ok(g.page=="atlas" and w.atlas._point==Vector2(-245,10) and w.pos()==origin and w.travel_target==null and g.saga.where()==w.hub_name(4),"chart preview only"):return
	await press("chart_back")
	await road(Vector2(-86,20),"west")
	await road(Vector2(-191,20),"forest")
	await road(Vector2(-228,17),"bank")
	await road(Vector2(-245,10),"salt",g.saga.field.id(33,0))
	if not failed.is_empty():return
	if not ok(not w.data.land(Vector2(-248,10)) and g.page=="saga","interact beside water"):return
	await hit("cast")
	await hit("tie")
	if not ok(not g.saga.field.drop.marked and g.saga.field.note!="","short line rejected"):return
	await hit("resume")
	await relaunch()
	if not ok(g.saga.field.drop.knot==0 and g.saga.traces.get(32)==side,"saved knot"):return
	await photo("drop-tide",side)
	await press("world_use")
	for n in (1 if side==0 else 3):await hit("cast")
	await hit("tie")
	var c:Vector2=w.center(28)
	if not ok(g.saga.field.drop.marked and l.saga_world_point()==c+l.DEPTH,"correct dungeon after measuring"):return
	await road(Vector2(-150,24),"back")
	await road(Vector2(-6,20),"home")
	await road(Vector2(56,21),"fork")
	await road(c+Vector2(-6,12),"field")
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	for i in 13:advance()
	for j in 2:
		if g.saga.ready():break
		var d:=INF
		var key:=""
		for site in w.objs.values():
			if not site.has("slot") or w.region(site.pos)!=28 or not site.node.visible:continue
			var dist:float=w.pos().distance_to(site.pos)
			if d>dist:
				d=dist
				key=site.key
		if not ok(key!="","available trace gathering site"):return
		await road(w.objs[key].pos,"sample",key)
		if not failed.is_empty():return
		var work=w.harvest
		if not ok(work.active() and work.live(),"gather pulp"):return
		for n in 630:
			if not work.active():break
			if not work.final and work.recovery<=0. and absf(work.cursor()-work.center)<.035:await press("harvest_hit")
			advance()
		if not ok(work.stage==work.rounds and not work.failed,"collected sample"):return
	if not ok(g.saga.ready() and g.saga.tracing,"gather lead"):return
	await menu_action("guide_saga")
	await press("saga_care" if side==0 else "saga_watch")
	await press("saga_close")
	await road(c+l.DEPTH,"depth","depth28")

func floor33(side:int):
	if not failed.is_empty():return
	if not ok(l.kind=="dungeon" and l.region==28 and l.saga_site()=="secret" and not l.sites.has("fit34_work"),"authentic floor"):return
	await crossing_inside("secret")
	var key:="drop34_plate"
	if not ok(l.saga_site()==key and l.sites.has(key) and not g.saga.ready(),"grate only exposes slab"):return
	await inside_walk(key)
	await hit("chalk")
	if not ok(not g.saga.ready() and g.saga.field.note!="","off by one"):return
	await hit("east")
	await reload_local()
	if not ok(g.saga.field.drop.dot==Vector2i.RIGHT and g.saga.decision==side,"saved stone"):return
	await inside_walk(key)
	if g.saga.answers[32]==0:
		await hit("east")
		await hit("east")
	for n in (1 if side==0 else 3):await hit("south")
	await photo("drop-stone",side)
	await hit("chalk" if side==0 else "strip")
	if not ok(g.saga.ready() and not g.saga.receipt and g.saga.field.choice.get(33)==side,"the actual landing is still ahead"):return
	await reload_local()
	if not ok(g.saga.ready() and g.saga.field.choice.get(33)==side and l.sites[key].title==g.saga.field.result(33)[0],"pending marker"):return
	await menu_action("guide_saga")
	for n in [3,2,0,1]:await press("saga_pick"+str(n))
	if not ok(g.saga.receipt and g.saga.paid==34 and g.saga.traces.get(33)==side,"landing order and trace"):return
	await press("saga_next")
	await press("saga_oath")
	if not ok(g.saga.oath and g.saga.path(34)[0]==("cellar" if side==0 else "castle") and not g.hud.zones.has("saga_field_begin"),"alternative oath intact"):return
	await press("saga_fight")
	await hit("begin")
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await revisit("drop34_plate")
	await crossing_inside("chest")
	await inside_walk("fit34_work")
	for k in ["wind","wind","try"]:await press("saga_fit_"+k)
	if not ok(g.saga.tracing and g.saga.ready(),"lift trace"):return
	await press("saga_care" if side==0 else "saga_watch")
	await press("saga_close")
	await inside_walk("exit")
	await road(w.center(28)+l.DOOR,"walls","door28")

func storm34(side:int):
	if not failed.is_empty():return
	if not ok(l.kind=="city" and l.region==28 and l.saga_site()=="companion" and l.visitor=="Череп","briefing available"):return
	await venue("companion")
	if not ok(l.siege_briefing(),"at the scout"):return
	await press("guide_siege")
	var battle=g.siege
	if not ok(battle.active and battle.region==28 and not battle.defending and battle.support.speaker=="Череп","Skull joined assault"):return
	var phases:={}
	var ram:=false
	for i in 4700:
		if not failed.is_empty() or g.resolving or g.hp<=0:break
		if not phases.has(battle.phase):
			phases[battle.phase]=true
			print("DROP34 phase ",battle.phase," gate ",battle.gate_hp," position ",l._pos()," hp ",g.hp," t ",i)
			await photo("drop-siege-"+str(battle.phase),side)
		var d:=INF
		var aim:=Vector2.ZERO
		for f in g.foes:
			if f.dead or not f.active:continue
			var axis:Vector2=g.xz(f.node.position)-l._pos()
			if axis.length()<d and l.clear_path(l._pos(),l._pos()+axis,.05):
				d=axis.length()
				aim=axis
		if side==0 and battle.phase==1 and d<6. and not battle.support.used:await press("siege_support")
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
	print("DROP34 end siege ",attacked," kills ",battle.kills," position ",l._pos()," hp ",g.hp)
	if not ok(l.kind=="city" and l.saga_site()=="castle" and not g.saga.receipt and g.saga.field.drop.captured and g.saga.field.drop.helped==(side==0),"siege is only the first part"):return
	await reload_local()
	if not ok(l.saga_site()=="castle" and g.saga.field.drop.captured and g.saga.field.drop.helped==(side==0),"remembered victory"):return
	await venue("castle")


func control34(side:int):
	if not failed.is_empty():return
	var key:="drop34_car"
	if not ok(l.kind=="castle" and l.saga_site()==key and l.root.has_node(key),"real lift"):return
	await venue(key)
	await hit("brake" if side==0 else "decoy")
	await hit("wind" if side==0 else "iron")
	await hit("send")
	if not ok(not g.saga.ready() and g.saga.field.note!="","wrong load"):return
	await reload_local()
	if not ok(g.saga.field.drop.loadout==side and g.saga.field.drop.mass==3 and g.saga.decision==side,"loaded cable"):return
	await venue(key)
	if side==0:
		await hit("wind")
		await hit("slip")
	else:
		await hit("sack")
		await hit("sack")
	await photo("drop-car",side)
	await hit("send")
	if not ok(g.saga.ready() and g.saga.field.choice.get(34)==side,"lift choice"):return
	await reload_local()
	if not ok(g.saga.ready() and g.saga.field.choice.get(34)==side and l.sites[key].title==g.saga.field.result(34)[0],"pending lift"):return
	await menu_action("guide_saga")
	for i in 16:
		if g.saga.passed:break
		var n:int=g.saga.trials.hint(g.saga.encounter(),g.saga.state)
		await press("saga_pick"+str(n))
	if not ok(g.saga.passed and g.saga.encounter()[0]=="deed","guard defeated"):return
	await press("saga_pick"+str(1-side))
	if not ok(g.saga.receipt and g.saga.paid==35 and g.saga.deeds.get(34)==1-side and g.saga.traces.get(34)==side,"door independent of lift"):return
	await press("saga_next")
	await reload_local()
	if not ok(g.saga.current()==35 and g.saga.field.choice.get(33)==side and g.saga.field.choice.get(34)==side and g.saga.traces.get(33)==side and g.saga.traces.get(34)==side,"both outcomes preserved"):return
	await photo("drop-legacy",side)
	await revisit(key)
	await menu_action("guide_saga")
	await press("saga_shelf")
	await press("saga_history")
	if not ok(g.saga.diary==34 and g.saga.field.result(34)[1].length()>12,"castle history"):return
	await photo("drop-story",side)
	await press("saga_prev")
	if not ok(g.saga.diary==33 and g.saga.field.result(33)[1].length()>12,"landing history"):return
	await photo("drop-landing",side)
	await press("saga_close")

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("DROP34_SHOTS")
	for side in 2:
		if not failed.is_empty():break
		await start33(side)
		await floor33(side)
		await storm34(side)
		await control34(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==18,"eighteen frames")
	if failed.is_empty():ok(attacked==2 and travelled>20.,"both castle assaults")
	print("DROP34 ",count," checks ",restored+indoor_loads," restarts ",local_steps," steps ",length_m," m ",taps," taps ",snapshots," frames, ",attacked," assaults, failures ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
