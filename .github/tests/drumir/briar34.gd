extends "kirill34.gd"

# Only history 000–002 is prepared. All movement, decisions and restarts
# from the first guide click onward are via HUD inputs on the main scene.
func photo(name:String,side:int):
	await super.take("memory-"+name+str(side))

func hit(key:String):
	if not failed.is_empty():return
	await process_frame
	var id:="saga_field_"+key
	if not ok(g.hud.zones.has(id),"missing "+id+" in "+str(g.hud.zones.keys())):return
	var rect:Rect2=g.hud.zones[id]
	ok(rect.size.y>=60.,"tap height")
	for other in g.hud.zones:
		if other!=id:ok(not g.hud.zones[other].intersects(rect),"overlap "+id+" with "+other)
	await press(id)

func at(i:int,j:int):
	if not failed.is_empty():return
	var id:String=g.saga.field.id(i,j)
	if not ok(w.objs.has(id),"no site "+id):return
	if not ok(g.saga.field.target(g.saga)==w.objs[id].pos,"journal points to "+id):return
	await mark(i,j)
	if not failed.is_empty():return
	var entry:Dictionary=g.tracker.info(g.tracker.Pin.SAGA)
	if not ok(entry.goal==g.saga.field.hint(g.saga) and entry.detail.contains("Зелёный лес") and entry.detail.contains(entry.goal),"accurate tracker "+id):return
	var work=w.objs[id].node.get_node_or_null("ForestWork")
	ok(work is MeshInstance3D and work.visible and work.mesh.get_surface_count()==1,"batched work "+id)

func return_here():
	if not failed.is_empty():return
	var k:String=w.focus
	var cfg:=ConfigFile.new()
	g.saga.field.briar.write(cfg)
	if g.page=="saga":await hit("resume")
	await relaunch()
	if not failed.is_empty():return
	var again:=ConfigFile.new()
	g.saga.field.briar.write(again)
	if not ok(cfg.get_value("saga","briar34")==again.get_value("saga","briar34"),"saved work"):return
	for n in 10:advance()
	if not ok(w.focus==k and w.objs[k].node.visible,"same forest site "+k):return
	await press("world_use")

func opening(side:int):
	save="user://briar_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:
		await press(key)
	g.saga.answers.assign([side,side,-1])
	g.saga.paid=3
	g.saga.traces={0:side,1:side,2:side}
	g.saga._prepare()
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await press("quarter")
	await press("guide_open")
	for page in 4:
		if g.hud.zones.has("guide_saga") or not g.hud.zones.has("guide_next"):break
		await press("guide_next")
	await press("guide_saga")
	await press("saga_play")

func straps(side:int):
	await opening(side)
	if not failed.is_empty():return
	var spawn:Vector2=w.pos()
	await hit("begin")
	if not ok(g.page=="" and l.active and w.pos()==spawn and g.saga.field.playing(g.saga),"leave home"):return
	await venue("exit")
	await press("world_open")
	await road(Vector2(-88,45),"west")
	await road(w.center(4)+Vector2(1,13),"arrival4")
	if not failed.is_empty():return
	await at(3,0)
	await hit("trim")
	if not ok(g.saga.field.briar.strips==0 and g.saga.field.note!="","no torn straps"):return
	await hit("right")
	await photo("cut",side)
	await return_here()
	await hit("right")
	await hit("trim")
	if not ok(g.page=="" and g.saga.field.briar.strips==1,"canvas"):return
	await mark(3,2)
	if not ok(not g.hud.zones.has("saga_field_give"),"no early buckle"):return
	var where:Vector2=w.pos()
	var target:Vector2=w.objs[g.saga.field.id(3,1)].pos
	await hit("map")
	if not ok(g.page=="atlas" and w.atlas._point==target and w.pos()==where and w.travel_target==null,"map preview without movement"):return
	await photo("map",side)
	if side==0:
		await press("chart_back")
		if not ok(g.page=="" and w.pos()==where and w.travel_target==null,"stay at chest after map"):return
		await at(3,1)
	else:
		await press("chart_walk")
		if not ok(g.page=="" and w.travel_target==target,"walk on explicit tap"):return
		for n in 400:
			if w.travel_target==null or not failed.is_empty():break
			advance()
		for n in 12:advance()
		if not ok(w.focus==g.saga.field.id(3,1) and g.saga.field.briar.strips==1,"walking does not cut leather"):return
		await press("world_use")
	await hit("right")
	await hit("trim")
	if not ok(g.saga.field.briar.strips==3,"leather"):return
	await at(3,2)
	await hit("score" if side==1 else "give")
	if not ok(g.saga.field.briar.clasp==side and not g.saga.receipt,"second lead separate"):return
	await photo("letter",side)
	await return_here()
	if not failed.is_empty():return
	var pos:Vector2=w.pos()
	var cash:int=g.town.data.silver
	var pile:int=g.gear.materials[1-side]
	await hit("needles" if side==1 else "neighbour")
	if not ok(g.saga.receipt and g.saga.traces.get(3)==side and g.saga.deeds.get(3)==side and g.saga.field.choice.get(3)==side,"buckle and letter"):return
	await press("saga_next")
	await hit("begin")
	if not ok(w.pos()==pos and g.saga.current()==4 and g.saga.field.playing(g.saga),"stay at chest"):return
	await return_here()
	if not failed.is_empty():return
	if not ok(g.page=="" and g.saga.deeds.get(3)==side and g.gear.materials[1-side]==pile+1 and g.town.data.silver==cash+g.saga.silver(3),"chest paid once"):return
	await photo("chest",side)

func oak(side:int):
	if not g.hud.zones.has("track16_open"):await press("track16_fold")
	await press("track16_open")
	if not ok(g.page=="tracker" and g.tracker.choice==g.tracker.Pin.SAGA,"forest journal"):return
	var sign:Vector2=w.objs[g.saga.field.id(4,0)].pos
	if side==0:
		await press("track16_map")
		if not ok(g.page=="atlas" and w.atlas._point==sign and w.travel_target==null,"open map from journal"):return
		await press("chart_back")
		await at(4,0)
	else:
		await press("track16_go")
		if not ok(g.page=="" and w.travel_target==sign and w.auto_interact=="","journal walk without acting"):return
		for n in 420:
			if w.travel_target==null or not failed.is_empty():break
			advance()
		for n in 12:advance()
		if not ok(w.focus==g.saga.field.id(4,0) and not g.saga.field.briar.located,"reached sign"):return
		await press("world_use")
	if not failed.is_empty():return
	await hit("rub")
	if not ok(not g.saga.field.briar.located and g.saga.field.note!="","bad alignment"):return
	var turn:="ccw" if side==1 else "cw"
	await hit(turn)
	await photo("seal",side)
	await return_here()
	await hit(turn)
	await hit("rub")
	if not ok(g.saga.field.briar.located and g.page=="","proof changes with letter"):return
	await at(4,1)
	await hit("lure" if side==1 else "block")
	if not ok(g.saga.field.briar.plan==side and not g.saga.receipt,"pupil trapped"):return
	await at(4,2 if side else 0)
	await hit("strike" if side else "prop")
	if not ok(g.saga.field.briar.tool and g.page=="","return to pupil"):return
	await photo("detour",side)
	await return_here()
	await hit("resume")
	await at(4,1)
	if not failed.is_empty():return
	if side==0:
		await hit("jack")
		if not ok(not g.saga.receipt and g.saga.field.note!="","bearing cannot be misplaced"):return
		await hit("hinge")
		await return_here()
		await hit("hinge")
	var pos:Vector2=w.pos()
	var cash:int=g.town.data.silver
	var pile:int=g.gear.materials[1-side]
	await hit("free" if side else "jack")
	if not ok(g.saga.receipt and g.saga.traces.get(4)==side and g.saga.field.choice.get(4)==side,"pupil free"):return
	await press("saga_next")
	if not ok(g.saga.current()==5 and g.saga.promise(5)==side and g.hud.zones.has("saga_oath"),"005 unlocked by 003"):return
	await press("saga_oath")
	if not ok(g.saga.oath and g.saga.detail()==("forge" if side else "house"),"follow the note"):return
	await press("saga_close")
	if not ok(w.pos()==pos and w.active,"stay at oak"):return
	await return_here()
	if not failed.is_empty():return
	if not ok(g.page=="" and g.gear.materials[1-side]==pile+1 and g.town.data.silver==cash+g.saga.silver(4),"one payment"):return
	ok(g.saga.deeds.get(3)==side and g.saga.oath and w.objs[w.focus].node.has_node("Witness"),"pupil and letter remain")
	ok(w.objs[g.saga.field.id(4,2)].node.has_node("Witness")==bool(side),"pursuit moved")
	await photo("oak",side)
	runs+=1

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("BRIAR34_SHOTS")
	for side in 2:
		await straps(side)
		if failed.is_empty():await oak(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==14,"saved views")
	if failed.is_empty():ok(runs==2 and restored==13 and worst<.45,"two journeys")
	print("BRIAR34 ",runs," journeys ",count," checks ",restored," reloads ",length_m," m ",taps," taps ",snapshots," frames, failures ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
