extends "fromgate34.gd"
# Prior chapters are fixtures, created before the trip. No write to position,
# route state, target or credit after choosing the new alternative in the UI.
var runs:=0
func take(label:String):
	if label.begins_with("rope") or label.begins_with("memory") or label.begins_with("moss"):
		await super.take(label)
	else:await process_frame

func relaunch():
	var was:Vector2=w.pos()
	var s=g.saga
	var flags:int=s.field.bits
	var stage:int=s.field.step
	var previous:Dictionary=s.field.choice.duplicate()
	await press("pause")
	await press("title")
	await retire()
	await launch()
	await press("continue")
	if not ok(w.active and w.pos().distance_to(was)<.5,"resume in field"):return
	ok(flags==g.saga.field.bits and stage==g.saga.field.step and g.saga.field.choice==previous,"saved evidence")
	restored+=1

func mark(i:int,j:int):
	if not failed.is_empty():return
	var key:String=g.saga.field.id(i,j)
	if not ok(w.objs.has(key),"missing "+key):return
	await road(w.objs[key].pos,key,key)
	if not failed.is_empty():return
	if not ok(g.page=="saga" and g.saga.field.bits&(1<<j)!=0,"read "+key):return
	for id in g.hud.zones:
		if not id.begins_with("saga_field_"):continue
		var rect:Rect2=g.hud.zones[id]
		for other in g.hud.zones:
			if id!=other:ok(not rect.intersects(g.hud.zones[other]),"tap overlap "+id+" "+other)

func run_path(i:int,side:int):
	save="user://path_%d_%d_%d.cfg"%[i,side,Time.get_ticks_usec()]
	await launch()
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:
		await press(key)
	var s=g.saga
	for n in i:s.answers.append(0 if s.scene(n)[0]=="vow" else -1)
	s.paid=i
	s._prepare()
	await press("quarter")
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await press("guide_open")
	for page in 4:
		if g.hud.zones.has("guide_saga") or not g.hud.zones.has("guide_next"):break
		await press("guide_next")
	await press("guide_saga")
	await press("saga_play")
	var p:Vector2=w.pos()
	await press("saga_field_begin")
	if not ok(g.page=="" and l.active and w.pos()==p and s.field.playing(s),"start at gate"):return
	await venue("exit")
	await press("world_open")
	if i==7:
		await road(Vector2(-88,45),"west")
		await road(w.center(4)+Vector2(1,13),"arrival4")
	else:
		await road(Vector2(145,-9),"north")
		await road(w.center(1)+Vector2(-13,-1),"arrival1")
	if not failed.is_empty():return
	var route:Array=([0,1,0] if side==0 else [1,0]) if i==7 else ([1,0,2] if side==0 else [2,0,1,2])
	for n in route.size():
		await mark(i,route[n])
		if not failed.is_empty():return
		if n<route.size()-1:
			await press("saga_field_resume")
			if n==0:await relaunch()
	if not failed.is_empty():return
	s=g.saga
	p=w.pos()
	var before:int=g.town.data.silver
	var reward:int=s.silver(i)
	if i==7:
		await press("saga_field_rope")
		ok(not s.receipt and s.field.note!="","no slack")
		for n in 1+side:await press("saga_field_pull")
		await take("rope"+str(side))
		await press("saga_field_rope")
	else:
		await press("saga_field_wheel")
		ok(not s.receipt and s.field.note!="","old wheel")
		await take("moss"+str(side))
		await press("saga_field_bait" if side else "saga_field_bear")
	if not ok(s.receipt and s.answers.size()==i+1 and s.field.choice.get(i)==side and g.town.data.silver==before+reward,"resolution"):return
	await press("saga_next")
	await press("saga_close")
	if not ok(w.active and p==w.pos(),"no relocation"):return
	await relaunch()
	if not failed.is_empty():return
	for n in 12:advance()
	var close:String=g.saga.field.id(i,route.back())
	if not ok(w.focus==close and w.objs[close].title==g.saga.field.result(i)[0],"physical outcome"):return
	await press("world_use")
	ok(g.page=="" and g.town.data.silver==before+reward and g.saga.current()==i+1,"not paid twice")
	await take("memory%d-%d"%[i,side])
	await retire()
	runs+=1
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save))

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for i in [7,10]:
		for side in 2:
			if failed.is_empty():await run_path(i,side)
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==8,"saved views")
	ok(runs==4 and restored==8 and worst<.45,"four journeys")
	print("KIRILL34 ",runs," journeys ",restored," reloads ",length_m," m ",taps," taps ",snapshots," frames, failures ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
