extends "promise34.gd"

# Two new profiles with prior history through 047. From the first touch in
# the book the party navigates, works, enters combat and saves normally.
var photos48:=0
var echoes48:=[]
var gates48:=[]
var towers48:=[]
var silent48:=OS.get_environment("KEEP34_BARE")=="1"

func image47(_label:String,_side:int):pass

func picture48(what:String,side:int):
	if not failed.is_empty():return
	photos48+=1
	await take("memory-lun-keep-"+what+"-"+str(side))

func start48(side:int):
	if OS.get_environment("KEEP34_LONG")=="1":
		await road47(side)
		if not failed.is_empty():return
		await venue("exit")
		await venue("exit")
		await menu_action("guide_saga")
		await hit("begin")
		if not ok(w.active and g.saga.current()==48 and g.saga.field.choice.get(47)==side and g.saga.traces.get(47)==side and l.saga_site()=="forest34","return from grey bastion"):return
		# Follow the south road between the guild posts. The lane between the
		# eastern roofs and the stall can bias the short-range stick planner.
		await road(w.center(27),"bastion square")
		await road(w.center(27)+Vector2(0,21),"south road")
		await road(Vector2(79,-226),"eastward")
		await road(Vector2(256,-147),"east")
		await road(w.center(17)+Vector2(-12,11),"basin")
		return
	save="user://keep34_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
	for i in 48:g.saga.answers.append(1-side if g.saga.scene(i)[0]=="vow" else -1)
	g.saga.paid=48
	g.saga.deeds[44]=side
	if not silent48:
		g.saga.field.choice[47]=side
		g.saga.traces[47]=1-side
	g.saga._prepare()
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await press("world_open")
	if not g.muted:await press("sound")
	await menu_action("guide_saga")
	await press("saga_play")
	await press("saga_oath")
	if not ok(g.saga.oath and g.saga.goal()[0]==("meet" if side==0 else "room") and g.saga.path(48)[1]==("Поводырь" if side==0 else "Отблеск") and not g.hud.zones.has("saga_field_begin"),"044 promise retained"):return
	await press("saga_fight")
	var p:Vector2=w.pos()
	await hit("begin")
	if not ok(l.saga_site()=="forest34" and g.saga.goal()==["landmark",17] and p==w.pos(),"voluntary start on foot"):return
	await road(Vector2(79,-58),"turn")
	await road(Vector2(256,-147),"east")
	await road(w.center(17)+Vector2(-12,11),"basin")

func keeper48(side:int):
	if not failed.is_empty():return
	for i in 3:
		var id:String=g.saga.field.id(48,i)
		if not ok(w.objs.has(id) and w.valid(w.objs[id].pos,.58),"reachable "+id):return
	await mark(48,0)
	if not failed.is_empty():return
	var actor=w.objs["kirill48_0"].node.get_node_or_null("Spirit")
	if not ok(actor!=null and actor.who=="Бэрримор","speaking keep"):return
	await picture48("voice",side)
	await hit("wire" if side else "warm")
	if side:
		# Approach the coils from outside the wall, not between roofs.
		await road(w.center(17)+Vector2(-18,-18),"west parapet")
		await road(w.center(17)+Vector2(17,-18),"east parapet")
	await mark(48,1+side)
	if not failed.is_empty():return
	var k=g.saga.field.keep
	if not silent48 and not ok(k.side47(g.saga)==side,"grey Bastion clue"):return
	if side:
		await hit("drive")
		if not ok(not k.finished() and g.saga.field.note!="","independent coil lock"):return
		await hit("charge")
		await hit("resume")
	else:await hit("lower")
	await restore48()
	if not failed.is_empty():return
	if not side:
		k=g.saga.field.keep
		var p:Vector2=w.objs["kirill48_1"].pos
		var wrong:Vector2=p+k.PADS[k.plate(g.saga,2)]
		await step40(wrong)
		for frame in 22:advance()
		if not ok(k.armed and k.progress==0,"last plate cold"):return
		for n in 3:
			k=g.saga.field.keep
			var goal48:Vector2=p+k.PADS[k.plate(g.saga,n)]
			if not ok(k.target(g.saga).is_equal_approx(goal48),"active pad"):return
			await step40(goal48)
			for frame in 19:advance()
			if not ok(k.progress==n+1,"plate "+str(n)+" "+str([goal48,w.pos(),k.progress])):return
			if n==0:
				await picture48("heating",side)
				await restore48()
	else:
		await mark(48,2)
		k=g.saga.field.keep
		if not ok(k.inner==1 and k.outer==1,"turns restored"):return
		for j in posmod((k.mark_a(g.saga)+k.mark_b(g.saga))*3-1,5):await hit("charge")
		for j in posmod((k.mark_a(g.saga)-k.mark_b(g.saga))*3,5):await hit("split")
		await picture48("charge",side)
		await hit("drive")
	if not ok(g.saga.field.keep.finished() and not g.saga.ready() and l.saga_site()=="door" and g.saga.paid==48,"still need the plaza"):return
	await restore48()
	await picture48("engine",side)

func restore48():
	if not failed.is_empty():return
	var disk:=ConfigFile.new()
	if not ok(disk.load(save)==OK,"saved profile"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(disk)
	var copy=codec.decode(code)
	var old=disk.get_value("saga","keep34")
	if not ok(code.begins_with("DR34") and copy!=null and copy.get_value("saga","keep34")==old,"DR34 engine"):return
	await relaunch()
	if not failed.is_empty():return
	var after:=ConfigFile.new()
	g.saga.field.keep.write(after)
	ok(after.get_value("saga","keep34")==old,"retained circuit "+str(old)+" "+str(after.get_value("saga","keep34")))

func key48(side:int):
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await road(w.center(17)+l.DEPTH,"under","depth17")
	if not failed.is_empty():return
	if not ok(g.saga.tracing and l.sites.has("fit34_work") and l.level==0 and l.region==17,"key by the grate"):return
	if side:
		await inside_walk("fit34_pass")
		await press("saga_fit_left")
		await press("saga_fit_wedge")
		if not ok(not l.done("secret"),"true bypass"):return
	else:
		await crossing_inside("secret")
		if not ok(l.done("secret"),"real lever"):return
	if not ok(not g.saga.ready() and l.saga_site()=="fit34_work","evidence still needed"):return
	await inside_walk("fit34_work")
	await press("saga_fit_try")
	if not ok(not g.saga.ready() and g.saga.fittings.notice!="","key refused"):return
	await press("saga_fit_wind")
	await picture48("key",side)
	await reload_local()
	if not ok(g.saga.fittings.bundle(g.saga)[1]==1,"retained notch"):return
	await inside_walk("fit34_work")
	for n in g.saga.fittings.starts(g.saga):await press("saga_fit_wind")
	await press("saga_fit_try")
	if not ok(g.saga.ready() and g.saga.tracing,"black key"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	if not ok(g.saga.decision==side and g.saga.field.keep.finished() and not g.saga.ready(),"independent goals"):return
	await fight42("exit")

func seal48(side:int):
	if not failed.is_empty():return
	await road(w.center(17)+l.DOOR,"gates","door17")
	if not ok(l.saga_site()=="landmark" and l.root.has_node("Plaza34"),"north tower"):return
	await venue("landmark")
	await picture48("tower",side)
	await press("guide_saga")
	await press("saga_plaza_set")
	if not ok(not g.saga.ready() and g.saga.plaza.problem!="","seal refused"):return
	for n in g.saga.plaza.offset(48):await press("saga_plaza_turn")
	await press("saga_plaza_set")
	if not ok(g.saga.ready() and g.saga.field.choice.get(48)==side and g.saga.encounter()[0]=="ordeal" and g.saga.paid==48,"aura set before sentries"):return
	await picture48("sentries",side)
	var next_move:int=g.saga.trials.ordeal.hint(g.saga.encounter(),g.saga.state)
	await press("saga_pick"+str(next_move))
	var turn:int=g.saga.state
	await reload_local()
	if not ok(g.saga.field.choice.get(48)==side and g.saga.state==turn and g.saga.paid==48 and g.saga.decision==side,"sentries resumed"):return
	await menu_action("guide_saga")
	var balance:int=g.town.data.silver
	for j in 30:
		if g.saga.receipt or not failed.is_empty():break
		var board=g.saga.trials.ordeal
		next_move=board.hint(g.saga.encounter(),g.saga.state)
		await press("saga_pick"+str(next_move))
	if not ok(g.saga.receipt and g.saga.paid==49 and g.saga.traces.get(48)==side and g.saga.field.choice.get(48)==side and (OS.get_environment("KEEP34_LONG")=="1" or g.saga.deeds.get(44)==side) and g.town.data.silver==balance+g.saga.silver(48),"single reward"):return
	await press("saga_next")
	if not ok(g.saga.current()==49 and g.saga.scene(49)[0]=="vow","oath still undecided"):return
	echoes48.append(g.saga.echo(49))
	await picture48("makaria",side)
	await press("saga_close")
	await reload_local()
	if not ok(g.saga.current()==49 and g.saga.field.choice.get(48)==side and g.saga.traces.get(48)==side and g.saga.echo(49)==echoes48[-1] and l.sites.landmark.title==g.saga.field.result(48)[0],"keeper remembered"):return
	towers48.append(hash(l.root.get_node("Plaza34").mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await venue("exit")
	var mark48=w.objs["kirill48_0"]
	if not ok(mark48.node.visible and not mark48.node.has_node("Spirit") and mark48.title==g.saga.field.result(48)[0],"lasting change"):return
	await road(mark48.pos,"memory of nest")
	gates48.append(hash(mark48.node.get_node("Coils").mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await picture48("kept",side)

func road48(side:int):
	await start48(side)
	await keeper48(side)
	await key48(side)
	await seal48(side)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	capture_dir=OS.get_environment("KEEP34_SHOTS")
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		if not failed.is_empty():break
		await road48(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	if failed.is_empty():
		ok(photos48==16 and echoes48[0]!=echoes48[1],"different reports")
		ok(gates48[0]!=gates48[1] and towers48[0]!=towers48[1],"different props")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==16,"sixteen frames")
	print("KEEP34 ",count," checks ",indoor_loads+restored," restores ",length_m," m ",taps," taps ",underground," casts ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
