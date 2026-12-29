extends "satchel34.gd"
func photo63(_label:String,_side:int):pass
var backs64:=0
var views64:=0
var memories64:=[]
var marks64:=[]
var harvest64:=0

func photo64(what:String,side:int):
	if not failed.is_empty():return
	views64+=1
	await take("memory-lun-bridle-"+what+"-"+str(side))

func copy64():
	if not failed.is_empty():return
	var p:Vector2=w.pos()
	var s=g.saga
	var prior:=[s.field.bridle.way,s.field.bridle.pins,s.field.bridle.side,s.field.bridle.progress,s.field.bits,s.decision,s.tracing,s.trace_count,s.paid,s.field.choice.duplicate(),s.traces.duplicate(),g.town.data.silver]
	if g.page=="saga":await press("saga_close")
	await press("pause")
	await press("title")
	var disk:=ConfigFile.new()
	if not ok(disk.load(save)==OK,"saved"):return
	var code:String=g.profiles.transfer.encode(disk)
	var copy=g.profiles.transfer.decode(code)
	if not ok(code.begins_with("DR34") and copy!=null and copy.save(save)==OK,"transfer"):return
	await retire()
	await launch()
	await press("continue")
	s=g.saga
	if not ok(w.active and w.pos().distance_to(p)<.51 and g.muted,"same forest"):return
	if not ok(prior==[s.field.bridle.way,s.field.bridle.pins,s.field.bridle.side,s.field.bridle.progress,s.field.bits,s.decision,s.tracing,s.trace_count,s.paid,s.field.choice,s.traces,g.town.data.silver],"harness and traces "+str([prior,s.field.choice,s.traces,s.field.bridle.way,s.field.bridle.pins,s.field.bits])):return
	backs64+=1

func start64(side:int):
	if OS.get_environment("BRIDLE34_LONG")=="1":
		await route63(side)
		if not failed.is_empty():return
		await venue("exit")
		await venue("exit")
		if g.in_city:await press("world_open")
		await menu_action("guide_saga")
	else:
		save="user://bridle64_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 64:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=64
		g.saga.field.choice[63]=side
		g.saga.traces[63]=side
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		if not g.muted:await press("sound")
		await menu_action("guide_saga")
		await press("saga_play")
	var before:Vector2=w.pos()
	await hit("begin")
	if not ok(g.saga.field.playing(g.saga) and w.pos()==before and l.saga_site()=="forest34","no jump"):return
	await road(Vector2(-88,45),"west")
	await road(w.center(4)+Vector2(1,13),"arrival4")
	if not failed.is_empty():return
	for j in 3:
		var site:Dictionary=w.objs.get(g.saga.field.id(64,j),{})
		if not ok(site.has("pos") and w.region(site.pos)==4 and w.valid(site.pos,.58),"forest site "+str(j)):return
	await mark(64,0)
	if not failed.is_empty():return
	await photo64("bag",side)
	await hit("pull")
	await hit("again")
	await mark(64,0)
	await hit("pull" if side else "feed")
	if side:
		await hit("left")
		if not ok(g.saga.field.note!="" and g.saga.field.bridle.side<0,"do not tighten"):return
		await photo64("method",side)
		await hit("right")
	else:
		await mark(64,2)
		await hit("meat")
		if not ok(g.saga.field.note!="" and g.saga.field.bridle.pins==0,"dog food refused"):return
		await photo64("method",side)
		await hit("fish")
	await copy64()

func inspect_gate(id:int):
	if w.objs.has(w.focus) and w.objs[w.focus].has("slot"):
		ok(w.region(w.objs[w.focus].pos)==4 and w.chunks.has(w.cell(w.objs[w.focus].pos)),"actual Green Forest harvest")
	else:super.inspect_gate(id)

func mint64(side:int):
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	var need:int=g.saga.trace_needed()
	if not ok(g.saga.tracing and not w.objs["kirill64_0"].node.visible,"normal hunt"):return
	for n in need:
		var d:Dictionary=g.assist.gather_point(4)
		if not ok(not d.is_empty(),"gathering site"):return
		await road(d.pos,"wildmint",d.key)
		if not failed.is_empty():return
		var work=w.harvest
		if not ok(work.active() and work.key==d.key and work.live(),"actual harvest"):return
		if n==0:await photo64("herb",side)
		var stock:int=g.gear.materials[work.item]
		for step in 600:
			if not work.active():break
			if not work.final and work.recovery<=0. and absf(work.cursor()-work.center)<.037:await press("harvest_hit")
			advance()
		if not ok(stock<g.gear.materials[d.slot] and g.saga.trace_count==n+1,"harvest earned"):return
		harvest64+=1
	if not ok(g.saga.ready() and g.saga.tracing,"mint available"):return
	await menu_action("guide_saga")
	await press("saga_care" if side else "saga_watch")
	await press("saga_close")
	await copy64()

func lead64(side:int):
	if not failed.is_empty():return
	if side:
		for n in 2:
			var p:Vector2=l.saga_world_point()
			if not ok(p.distance_to(w.objs["kirill64_0"].pos)>1.2,"tug at distance"):return
			finger(true)
			for k in 1300:
				if g.saga.field.bridle.progress>n or not failed.is_empty():break
				steer(bearing(p),w.pos().distance_to(p)<2.8)
				recover()
				advance()
				if k%45==0:await process_frame
			finger(false)
			if not ok(g.saga.field.bridle.progress==n+1 and not g.saga.ready(),"walk the flank "+str(n)+" to "+str(p)+" from "+str(w.pos())):return
			if not n:await photo64("tension",side)
	else:
		await mark(64,1)
		await hit("meat")
		if not ok(g.saga.field.bridle.pins==3 and not g.saga.ready(),"both sites now baited"):return
		await photo64("tension",side)
	await copy64()
	await mark(64,0)
	if not failed.is_empty():return
	await photo64("ledger",side)
	var silver:int=g.town.data.silver
	await hit("take")
	if not ok(g.saga.receipt and g.saga.paid==65 and g.saga.field.choice.get(64)==side and g.saga.traces.get(64)==1-side,"separate report"):return
	await press("saga_next")
	await press("saga_close")
	await copy64()
	if not failed.is_empty():return
	var site:Dictionary=w.objs["kirill64_0"]
	await road(site.pos,"revisit",site.key)
	if not ok(g.saga.current()==65 and g.saga.paid==65 and g.town.data.silver==silver+g.saga.silver(64) and g.notice==g.saga.field.result(64)[1],"one reward and tracks"):return
	marks64.append(hash(site.node.get_node("Harness").mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	memories64.append(g.saga.echo(65))
	await photo64("after",side)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("BRIDLE34_SHOTS")
	for side in 2:
		await start64(side)
		await mint64(side)
		await lead64(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(marks64[0]!=marks64[1] and memories64[0]!=memories64[1] and backs64==8 and views64==12,"two gifts for Oksana")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==12,"all views")
	print("BRIDLE34 ",count," checks ",backs64," restores ",length_m," m ",taps," taps ",harvest64," harvests ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
