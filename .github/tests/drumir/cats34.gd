extends "cordon34.gd"

# Only 000–028 are prepared. The runner / sealed register is earned in 029.
# 030 reverses the final oath relative to the two wall solutions on purpose.
const CATS=preload("res://saga/cats34.gd")
var grille30:=OS.get_environment("CATS34_GRILLE")=="1"
var pictures30:=0
var gate30:=[]
var seats30:=[]
var exposure30:=0

func still29(_label:String,_side:int):pass

func photo30(label:String,side:int):
	if not failed.is_empty():return
	pictures30+=1
	await take("memory-cats-"+label+"-"+str(side))

func work30():
	return g.saga.field.cats

func cart30()->Dictionary:
	return w.objs[g.saga.field.id(30,0)]

func first30(side:int):
	await walk29(side)
	if not failed.is_empty():return
	await venue("exit")
	await venue("exit")
	await press("world_open")
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await menu_action("guide_saga")
	await press("saga_oath")
	if not ok(g.saga.path(30)[0]==("castle" if side else "inn") and g.saga.oath and not g.hud.zones.has("saga_field_begin"),"promise keeps separate venue"):return
	await press("saga_fight")
	await hit("begin")
	if not ok(g.saga.field.playing(g.saga) and l.saga_site()=="forest34","start approach"):return
	await road(Vector2(56,21),"fork")
	var c:Vector2=w.center(28)
	await road(c+Vector2(-15,3),"cats")
	if not failed.is_empty():return
	for i in 2:
		var pos:Vector2=work30().site(w,i)
		if not ok(w.valid(pos,.56) and pos.distance_to(c+CATS.STOPS[i])<.01 and w.region(pos)==28,"clear entry"):return
	if not ok(w.clear(c+CATS.STOPS[0],c+CATS.STOPS[1],.47),"clear lane"):return
	await photo30("approach",side)
	await mark(30,0)
	if not failed.is_empty():return
	await photo30("deal",side)
	await hit("trade" if side==0 else "lead")
	if not ok(work30().side==1-side,"open alternate tactic"):return
	if not side:
		await menu_action("guide_saga")
		await hit("again")
	else:
		if not ok(cart30().node.has_node("Watch0") and cart30().node.has_node("Watch1"),"both patrols without runner"):return
		await menu_action("guide_saga")
		await hit("again")
	await hit("trade" if side else "lead")
	if not ok(work30().side==side and g.page=="" and g.saga.paid==30 and g.saga.promise(30)==side,"previous decision stands"):return
	await photo30("step",side)

func load30():
	if not failed.is_empty():return
	if g.page=="saga":await press("saga_close")
	var cfg:=ConfigFile.new()
	work30().write(cfg)
	await relaunch()
	if not failed.is_empty():return
	var after:=ConfigFile.new()
	work30().write(after)
	var a:Array=cfg.get_value("saga","cats34")
	var b:Array=after.get_value("saga","cats34")
	ok(a[0]==b[0] and is_equal_approx(a[1],b[1]) and is_equal_approx(a[2],b[2]) and a[3]==b[3] and a[4]==b[4],"escort survives scene reload "+str([a,b]))

func walk30(point:Vector2):
	if not failed.is_empty():return
	finger(true)
	for n in 130:
		if w.pos().distance_to(point)<.21 or not failed.is_empty():break
		steer(point,true)
		advance()
		if n%30==29:await process_frame
	finger(false)
	for n in 5:advance()
	ok(w.pos().distance_to(point)<.46,"close to "+str(point))

func hide30():
	var origin:Vector2=cart30().pos
	var root30:Node3D=cart30().node
	if not ok(root30.has_node("Prisoner") and not root30.has_node("Watch0") and root30.has_node("Watch1"),"runner removes first patrol"):return
	var old:Vector3=root30.get_node("Watch1").global_position
	await walk30(origin+Vector2(2.42,0))
	if not ok(work30().distance>.0 and work30().distance<work30().span() and old.distance_to(root30.get_node("Watch1").global_position)>.23,"patrol and prisoner move"):return
	await load30()
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await press("saga_trace")
	if not ok(g.saga.tracing and l.saga_site()=="depth" and g.saga.goal()[0]=="secret" and g.saga.decision==-1,"independent trail"):return
	await press("saga_close")
	await load30()
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await press("saga_trace")
	await hit("resume")
	if not ok(work30().distance>0. and g.saga.field.playing(g.saga),"return without losing escort"):return
	await walk30(origin+Vector2(6.63,0))
	for n in 220:
		if work30().caught:break
		advance()
	if not ok(work30().caught,"patrol notices the hero"):return
	await photo30("halt",0)
	var stop:float=work30().distance
	for n in 6:
		advance()
		if not work30().caught:break
		exposure30+=1
		if not ok(work30().distance==stop,"frozen under watch"):return
	var guard=cart30().node.get_node("Watch1")
	if not ok(guard.global_position.distance_to(g.floor_pos(origin+work30().patrol(1)))<.05,"zone tied to living patrol"):return
	for n in 6:
		if work30().distance>=work30().span() or not failed.is_empty():break
		var goal:float=minf(work30().span()+.72,work30().distance+2.73)
		await walk30(origin+Vector2.RIGHT*goal)
		for j in 340:
			if work30().distance>=work30().span() or work30().distance>goal-.88:break
			advance()
			if j%60==59:await process_frame
	if not ok(work30().distance>=work30().span() and g.saga.paid==30 and not work30().through,"no silent reward"):return
	await mark(30,1)
	await photo30("stair",0)
	await hit("free")

func bargain30():
	await mark(30,1)
	if not failed.is_empty():return
	await hit("top")
	await hit("pay")
	if not ok(not work30().through and g.saga.field.note!="" and g.saga.paid==30,"reject runner tooth without runner"):return
	await photo30("wrong",1)
	await load30()
	if not ok(work30().cut==0,"retained tooth"):return
	await press("world_use")
	await hit("base")
	await photo30("stamp",1)
	await hit("pay")

func side_trip30(side:int):
	# Leave the moving prisoner only once he's clear of both patrols.
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await road(w.center(28)+l.DEPTH,"cells","depth28")
	if not ok(l.active and l.region==28 and l.saga_site()=="secret","real grate below Cats"):return
	await crossing_inside("secret")
	if not failed.is_empty():return
	await inside_walk("fit34_work")
	await press("saga_fit_stop")
	if not ok(not g.saga.ready() and g.saga.fittings.notice!="","loose spring rejected"):return
	var teeth:int=g.saga.fittings.aim(g.saga)
	for n in (teeth+1)/2:await press("saga_fit_draw")
	if teeth%2:await press("saga_fit_slip")
	await photo30("grate",side)
	await press("saga_fit_stop")
	if not ok(g.saga.tracing and g.saga.ready() and l.done("secret"),"side trail grate"):return
	await press("saga_close")
	await reload_local()
	if not ok(l.done("secret") and g.saga.ready(),"grate stayed up"):return
	await menu_action("guide_saga")
	await press("saga_care" if not side else "saga_watch")
	await press("saga_close")
	await crossing_inside("exit")
	if not failed.is_empty():return
	await load30()
	await photo30("return",side)
	ok(g.saga.decision==side and work30().through and g.saga.paid==30,"wall before oath")

func route30(side:int):
	await first30(side)
	if not failed.is_empty():return
	if side==0:await hide30()
	else:await bargain30()
	if not failed.is_empty():return
	if not ok(work30().through and l.saga_site()=="door" and g.saga.paid==30,"stairs unlocked"):return
	await load30()
	if not failed.is_empty():return
	if grille30:await side_trip30(side)
	if not failed.is_empty():return
	await road(w.center(28)+l.DOOR,"north","door28")
	if not failed.is_empty():return
	var key:=CATS.GATE
	if not ok(l.saga_site()==key and not l.sites.has(ITEM) and l.kind=="city" and l.region==28 and l.valid(CATS.INSIDE,.45),"meeting at wall"):return
	if not ok(l.root.get_node(key).has_node("Mira") and l.root.get_node(key).has_node("Captain" if side else "Courier"),"correct host"):return
	seats30.append(l.sites[key].title)
	await photo30("gate",side)
	await venue(key)
	if not failed.is_empty():return
	await reload_local()
	if not ok(l.sites[key].title==seats30.back() and work30().through,"known host after save"):return
	await venue(key)
	if not failed.is_empty():return
	await photo30("vow",side)
	var silver:int=g.town.data.silver
	var here:Vector2=l._pos()
	await hit("mira" if side else "vets")
	if not ok(g.saga.receipt and g.saga.paid==31 and g.saga.answers[30]==1-side and g.saga.bond()==1-side and g.saga.field.choice[30]==side and g.saga.traces[29]==1-side and (g.saga.traces.get(30)==side if grille30 else not g.saga.traces.has(30)),"independent choice, bond and trail"):return
	if not ok(g.town.data.silver==silver+g.saga.silver(30) and l._pos()==here,"payment in place"):return
	await photo30("receipt",side)
	await press("saga_next")
	await press("saga_close")
	await reload_local()
	if not ok(g.saga.current()==31 and g.saga.active and l.sites[key].title==CATS.TITLES[side] and g.saga.bond()==1-side and not l.root.get_node(key).has_node("Mira"),"changed gate and surviving oath"):return
	gate30.append(hash(l.root.get_node(key).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await revisit(key)
	await photo30("after",side)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		await route30(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(gate30[0]!=gate30[1] and seats30[0]!=seats30[1] and exposure30>0 and restored==(7 if grille30 else 5) and pictures30==(22 if grille30 else 18) and length_m>300.,"two approaches")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==pictures30,"all frames")
	print("CATS34 ",count," checks ",restored," restarts ",indoor_loads," indoors ",length_m," m ",taps," taps ",exposure30," detection frames ",snapshots," shots ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
