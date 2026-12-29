extends "silver34.gd"

# Optional VALLEY34_LONG takes the two preceding chapters through the sea.
# The short path writes only the preceding diary before entering the world.
var leads40:=OS.get_environment("VALLEY34_TRACES")=="1"
var long40:=OS.get_environment("VALLEY34_LONG")=="1"
var valley_frames:=0
var sights:=[]
var barriers:=[]
var dispatches:=[]
var words41:=[]

func shot(_label:String,_side:int):pass

func record40(label:String,side:int):
	if not failed.is_empty():return
	valley_frames+=1
	await take("memory-valley-"+label+str(side))

func inspect_gate(id:int):
	if w.objs.get(w.focus,{}).has("slot"):
		ok(w.region(w.pos())==6,"deposit near pass")
	else:super.inspect_gate(id)

func ready40(side:int):
	if long40:
		await start38(side)
		await frame38(side)
		await frame39(side)
		await after40(side)
		await menu_action("guide_saga")
		if g.hud.zones.has("saga_play"):await press("saga_play")
	else:
		save="user://pass34_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class"+OS.get_environment("VALLEY_CLASS") if OS.get_environment("VALLEY_CLASS") in ["0","2"] else "class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for j in 40:g.saga.answers.append(1-side if g.saga.scene(j)[0]=="vow" else -1)
		g.saga.paid=40
		g.saga.field.choice[39]=side
		g.saga._prepare()
		await press("world_open")
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await menu_action("guide_saga")
		await press("saga_play")
	var start:Vector2=w.pos()
	await hit("begin")
	if not ok(g.saga.current()==40 and w.pos()==start and g.saga.field.playing(g.saga) and l.saga_site()=="forest34","head for valley"):return
	if not long40:
		await road(Vector2(-24,24),"edge")
		await road(Vector2(-24,-130),"turn")
		await road(Vector2(58,-146),"east")
		await road(w.center(6)+Vector2(10,15),"end")
	if not failed.is_empty():return
	for i in [40,41]:
		for j in 3:
			var id:String=g.saga.field.id(i,j)
			if not ok(w.objs.has(id) and w.valid(w.objs[id].pos,.55),"valley target "+id):return
			print("VALLEY34 ",id," ",w.objs[id].pos-w.center(6))

func resume40():
	if not failed.is_empty():return
	var before:=ConfigFile.new()
	g.saga.field.valley.write(before)
	await relaunch()
	if not failed.is_empty():return
	var after:=ConfigFile.new()
	g.saga.field.valley.write(after)
	ok(before.encode_to_text()==after.encode_to_text(),"valley state retained")

func step40(point:Vector2):
	if not failed.is_empty():return
	finger(true)
	for j in 130:
		if not failed.is_empty() or w.pos().distance_to(point)<.19:break
		steer(point,true)
		advance()
	finger(false)
	for j in 6:advance()
	ok(w.pos().distance_to(point)<.65,"follow rope at "+str(point))
	await process_frame

func shape40(i:int,j:int)->int:
	var site:Dictionary=w.objs[g.saga.field.id(i,j)]
	var mesh:Mesh=site.node.get_node("Pass").mesh
	ok(mesh.get_surface_count()==1 and site.node.visible and site.title==g.saga.field.result(i)[0],"permanent site")
	return hash(mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])

func trace40(side:int):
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
			if not site.has("slot") or w.region(site.pos)!=6 or not site.node.visible:continue
			var dist:float=w.pos().distance_to(site.pos)
			if d>dist:
				d=dist
				key=site.key
		if not ok(key!="","available trace gathering site"):return
		await road(w.objs[key].pos,"sample",key)
		if not failed.is_empty():return
		var work=w.harvest
		if not ok(work.active() and work.live(),"collect sap"):return
		for n in 630:
			if not work.active():break
			if not work.final and work.recovery<=0. and absf(work.cursor()-work.center)<.035:await press("harvest_hit")
			advance()
		if not ok(work.stage==work.rounds and not work.failed,"collected sample"):return
	if not ok(g.saga.ready() and g.saga.tracing,"gather lead"):return
	await menu_action("guide_saga")
	await press("saga_care" if side==0 else "saga_watch")
	await press("saga_close")
	if not failed.is_empty():return
	ok(g.saga.decision==side and g.saga.field.valley.fixed!=0 and not g.saga.receipt,"red sap did not consume the second sight")
	await record40("sap",side)

func trace41(side:int):
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await road(w.center(6)+l.DEPTH,"depth","depth6")
	if not failed.is_empty():return
	if not ok(g.saga.tracing and l.active and l.region==6 and l.level==0 and l.saga_site()=="chest","list leads to first floor"):return
	await crossing_inside("chest")
	if not failed.is_empty():return
	await inside_walk("fit34_work")
	await press("saga_fit_a")
	if not ok(not g.saga.ready() and g.saga.fittings.notice!="","sample alone is not proof"):return
	await press("saga_fit_soot")
	await press("saga_fit_lamp")
	await record40("copy",side)
	await press("saga_fit_"+["a","b","c"][g.saga.fittings.starts(g.saga)])
	if not ok(g.saga.tracing and g.saga.ready(),"identified the ambusher"):return
	await press("saga_watch" if side==0 else "saga_care")
	await press("saga_close")
	await inside_walk("exit")
	if not failed.is_empty():return
	ok(g.saga.decision==1-side and g.saga.field.playing(g.saga),"ambush survived return")

func lenses(side:int):
	if not failed.is_empty():return
	await mark(40,2)
	await record40("sheet",side)
	await hit("sheet")
	if not ok(g.page=="" and g.saga.field.valley.sheet,"route sheet in hand"):return
	for j in ([0,1] if not side else [1,0]):
		await mark(40,j)
		if not failed.is_empty():return
		var v=g.saga.field.valley
		if v.needle==v.aim(g.saga,j):await hit("turn")
		var old:int=v.fixed
		await hit("fix")
		if not ok(v.fixed==old and g.page=="saga","wrong angle rejected"):return
		for n in 12:
			if v.needle==v.aim(g.saga,j):break
			await hit("turn")
		await record40("lens"+str(j),side)
		await hit("fix")
		if not ok(g.page=="" and v.fixed==(old|(1<<j)) and not g.saga.receipt,"individual sight captured"):return
		if v.fixed!=3:
			await resume40()
			if leads40:await trace40(side)
	await mark(40,2)
	await record40("ridge",side)
	var cash:int=g.town.data.silver
	await hit("water" if side==0 else "carry")
	if not ok(g.saga.receipt and g.saga.field.choice.get(40)==side and g.saga.paid==41 and g.town.data.silver==cash+g.saga.silver(40),"one receipt for two sightings"):return
	await press("saga_next")
	await press("saga_close")
	await resume40()
	if not failed.is_empty():return
	sights.append(shape40(40,2))
	words41.append(g.saga.echo(41))
	await record40("memory",side)
	cash=g.town.data.silver
	await press("world_use")
	ok(g.town.data.silver==cash and g.saga.current()==41 and g.saga.paid==41,"no repeated pay")

func knots(side:int):
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await hit("begin")
	await mark(41,0)
	await record40("signal",side)
	await hit("haul" if not side else "fall")
	await press("world_use")
	await hit("fall" if not side else "haul")
	if leads40:await trace41(side)
	await mark(41,side+1)
	await hit("grip")
	await resume40()
	if not failed.is_empty():return
	var v=g.saga.field.valley
	var origin:Vector2=w.objs[g.saga.field.id(41,side+1)].pos
	if not ok(v.armed and v.route==side and g.saga.paid==41,"only armed"):return
	await record40("ground",side)
	if side:
		await step40(origin+v.RUN[0])
		await step40(origin+v.RUN[1])
		if not ok(v.progress==2,"first and middle rings"):return
		await resume40()
		v=g.saga.field.valley
		await step40(origin+v.RUN[2])
	else:
		await step40(origin)
		_attack(0,-v.notch(g.saga))
		for n in 27:advance()
		if not ok(v.progress==0,"wrong post intact"):return
		for n in 3:
			if v.progress==3:break
			_attack(0,v.notch(g.saga))
			strikes+=1
			for frame in 30:advance()
	if not ok(v.progress==3 and not g.saga.receipt,"manual action "+str(v.progress)):return
	await resume40()
	await mark(41,0)
	await record40("check",side)
	var cash:int=g.town.data.silver
	await hit("check")
	if not ok(g.saga.field.choice.get(41)==side and g.saga.receipt and g.town.data.silver==cash+g.saga.silver(41),"two uses of the cord"):return
	await press("saga_next")
	await press("saga_close")
	await resume40()
	if not failed.is_empty():return
	if leads40:
		if not ok(g.saga.traces.get(40)==side and g.saga.traces.get(41)==1-side,"two independent leads"):return
	barriers.append(shape40(41,0))
	dispatches.append(g.saga.echo(42))
	await record40("logs",side)
	var paid41:int=g.town.data.silver
	await press("world_use")
	if not ok(g.saga.paid==42 and g.town.data.silver==paid41 and g.page=="","revisit the barrier after saving"):return
	await road(w.center(6)+l.DOOR,"gate","door6")
	if not failed.is_empty():return
	await reload_local()
	if not ok(l.active and l.region==6 and g.saga.current()==42 and g.saga.paid==42 and l.sites.landmark.title==g.saga.field.result(41)[0],"landmark changed with barrier"):return
	await record40("town",side)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	capture_dir=OS.get_environment("VALLEY34_SHOTS")
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		if not failed.is_empty():break
		await ready40(side)
		await lenses(side)
		await knots(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	if failed.is_empty():
		ok(sights[0]!=sights[1] and barriers[0]!=barriers[1] and dispatches[0]!=dispatches[1] and words41[0]!=words41[1],"both physical outcomes and follow-ups")
		ok(valley_frames==(24 if leads40 else 20) and strikes>0,"recorded both paths")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==valley_frames,"all expected images")
	print("VALLEY34 ",count," checks ",restored+indoor_loads," restores ",length_m," m ",taps," taps ",strikes," strikes ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
