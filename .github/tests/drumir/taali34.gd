extends "gunar34.gd"

# Optional history from character creation via GUNAR34_FULL=1. Otherwise
# only chapters 000–008 are prepared, before accepting Gunar's chapter.
var ends:=0
var underground:=0
var reverse:=OS.get_environment("TAALI34_REVERSE")=="1"

func photo(label:String,side:int):
	if label.begins_with("taali"):await take("memory-"+label+str(side))

func market(side:int):
	if full:
		await start_hill(side)
		await hunt_path(side)
		await back_to_market()
	else:
		save="user://taali_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(key)
		for n in 9:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=9
		g.saga.traces={8:side}
		g.saga.field.choice={8:side}
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("quarter")
		await menu_action("guide_saga")
		await press("saga_play")
		await hit("begin")
	await table(side)

func trail_hill(side:int):
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("exit")
	await venue("exit")
	if g.in_city:await press("world_open")
	await road(Vector2(145,-9),"north")
	await road(w.center(1)+Vector2(-13,-1),"arrival1")
	if not failed.is_empty():return
	if full:
		await road(w.center(1)+Vector2(-17,10),"around the hill")
		await road(w.center(1)+Vector2(-7,10),"south entrance")
	await road(w.center(1)+l.DEPTH,"den","depth1")
	if not failed.is_empty():return
	await crossing_inside("chest")
	if not ok(g.saga.tracing and g.saga.ready(),"010 scent from guarded chest"):return
	await menu_action("guide_saga")
	await press("saga_watch" if side else "saga_care")
	await hit("begin")
	await crossing_inside("exit")
	if not ok(w.active and g.saga.decision==side,"010 back on the hill"):return
	for j in [1,0,2]:
		await mark(10,j)
		if j!=2:await hit("resume")
	await hit("wheel")
	if not ok(not g.saga.receipt and g.saga.field.note!="","old wheel"):return
	await hit("bait" if side else "bear")
	if not ok(g.saga.receipt and g.saga.field.choice.get(10)==side and g.saga.traces.get(10)==side,"010 memory"):return
	await press("saga_next")
	await hit("begin")
	await mark(11,0)
	if not failed.is_empty():return
	for key in ["strap","rush","cord","spy" if side else "public"]:await hit(key)
	if not ok(g.page=="" and g.saga.field.erik.side==side,"011 escort"):return
	var route:Dictionary=w.objs[g.saga.field.id(11,0)]
	var escort=g.saga.field.erik
	if side:
		for n in 71:advance()
	finger(true)
	for n in 850:
		if not failed.is_empty() or escort.phase==escort.THERE:break
		var goal:Vector2=route.start+route.dir*clampf(escort.metres+(-4.53 if side else 2.59),0.,escort.ROUTE)
		if w.pos().distance_to(goal)>.36:steer(goal,true)
		else:
			drag.position=stick.position
			g.hud._input(drag)
		advance()
		if n%55==0:await process_frame
	finger(false)
	if not ok(escort.phase==escort.THERE,"011 reached post"):return
	await mark(11,1)
	await hit("report")
	if not ok(g.saga.receipt and g.saga.traces.get(11)==side and g.saga.field.choice.get(11)==side,"011 receipt"):return
	await press("saga_next")
	var stay:Vector2=w.pos()
	if not ok(g.saga.current()==12 and not g.saga.echo(12).is_empty(),"012 remembers"):return
	await hit("begin")
	if not ok(w.active and stay==w.pos() and g.saga.field.playing(g.saga),"012 accepted"):return
	await relaunch()
	await road(Vector2(145,-9),"east")
	await road(Vector2(8,1),"home")
	await road(Vector2(-88,45),"west")
	await road(w.center(4)+Vector2(1,13),"arrival4")
	await road(w.center(4)+l.DEPTH,"cache","depth4")

func frame_inside():
	var prior:Vector2=l._pos()
	var here:Node=l.root
	g.step(1./60.)
	g.update_camera(1./60.)
	local_steps+=1
	if l.active and l.root==here:ok(l._pos().distance_to(prior)<.49,"underground displacement")

func fight_inside():
	for i in 1800:
		if not l.danger() or not failed.is_empty():break
		var axis:=Vector2.ZERO
		var dist:=INF
		for f in g.foes:
			if f.dead or not f.active:continue
			var toward:Vector2=g.xz(f.node.position)-l._pos()
			if toward.length()<dist and l.clear_path(l._pos(),l._pos()+toward,.05):
				axis=toward
				dist=toward.length()
		if dist<9. and i%24==0:
			_attack(0,axis)
			underground+=1
		if dist<4.7 and g.powder_cd<=0:_attack(5,axis)
		if dist<7. and g.ghost==null and g.cooldown[3]<=0 and g.history.size()>2 and i%23==0:_attack(3,axis)
		recover()
		frame_inside()
		if not ok(g.hp>0 and g.page=="","actual dungeon combat"):return
	ok(not l.danger(),"no active guards")

func crossing_inside(key:String):
	if not failed.is_empty():return
	for n in 10:
		fight_inside()
		if not failed.is_empty():return
		if not l.active or l.done(key):break
		await menu_action("guide_walk:"+key)
		if not failed.is_empty():return
		for i in 1500:
			if not l.active or l.danger() or g.page!="" or (l.trail.is_empty() and l.target==""):break
			frame_inside()
		if not l.active or l.done(key):break
	print("TAALI34 ",key," ",l._pos()," hp ",g.hp," casts ",underground," seen ",g.notice)
	ok(not l.active or l.done(key),"inside destination "+key)

func forest(side:int):
	if not failed.is_empty():return
	if not ok(l.active and l.kind=="dungeon" and l.region==4 and l.saga_site()=="chest","ordinary first floor"):return
	await crossing_inside("chest")
	if not failed.is_empty():return
	await photo("taali-chest",side)
	await reload_local()
	if not ok(l.done("chest") and l.saga_site()=="exit","no chest reset after loading"):return
	await crossing_inside("exit")
	if not ok(w.active and g.saga.field.taali.string_taken,"string and street"):return
	for j in ([0,1] if side==0 else [1,0]):
		await mark(12,j)
		if not failed.is_empty():return
		var before:int=g.saga.field.taali.resin
		await hit("bowl" if j else "bark")
		if not ok(g.saga.field.note!="" and g.saga.field.taali.resin==before,"wrong resin"):return
		await hit("bark" if j else "bowl")
		if not ok(g.page=="" and g.saga.field.taali.resin==(before|(1<<j)),"resin"):return
		if not before:await relaunch()
	await mark(12,2)
	if not failed.is_empty():return
	if not ok(w.objs[w.focus].node.has_node("Cast_Таали"),"visible Taali"):return
	await hit("stamp" if side else "mend")
	if not ok(g.saga.field.taali.lead==side and not g.saga.receipt,"lead without vow"):return
	await photo("taali-vow",side)
	var vow:=1-side if reverse else side
	await hit("warn" if vow else "loose")
	if vow==1:
		if not ok(g.page=="" and g.saga.field.taali.goal()==0,"walk to first snare"):return
		for j in 2:
			await mark(12,j)
			await hit("flag")
			if not ok(g.page=="" and g.saga.field.taali.tied==[1,3][j],"white marker"):return
			if j==0:
				await relaunch()
				await photo("taali-action",side)
		await mark(12,2)
	else:
		await hit("left" if side else "right")
		await hit("ease")
		if not ok(g.saga.field.taali.tied==0 and g.saga.field.note!="","crossed string"):return
		await hit("right" if side else "left")
		await photo("taali-action",side)
		await hit("ease")
		await hit("resume")
		await relaunch()
		if not ok(g.saga.field.taali.tied==(1<<side),"saved first spring"):return
		for i in 8:advance()
		await press("world_use")
		await hit("left" if side else "right")
		await hit("ease")
	if not failed.is_empty():return
	var at:Vector2=w.pos()
	var cash:int=g.town.data.silver
	var pay:int=g.saga.silver(12)
	var ware:int=g.gear.materials[1-side]
	await hit("hand")
	if not ok(g.saga.receipt and g.saga.traces.get(12)==side and g.saga.answers[12]==vow and g.saga.promise(14)==vow,"012 vow and lead"):return
	await press("saga_next")
	if not ok(g.saga.current()==13 and g.saga.echo(13)!="" and w.pos()==at,"013 reaction"):return
	await press("saga_close")
	await relaunch()
	if not failed.is_empty():return
	for i in 10:advance()
	for i in range(0 if full else 9,13):
		if not ok(g.saga.traces.get(i)==side,"trace "+str(i)):return
	if not ok(w.focus==g.saga.field.id(12,2) and w.objs[w.focus].title==g.saga.field.result(12)[0],"permanent scene"):return
	if not ok(w.objs[w.focus].node.has_node("Hares")==bool(vow==0),"pair of hares"):return
	if vow==0:ok(w.objs[w.focus].node.get_node("Hares").mesh.get_surface_count()==1,"pair batched")
	await press("world_use")
	if not ok(g.page=="" and g.saga.paid==13 and g.town.data.silver==cash+pay and g.gear.materials[1-side]==ware+1,"single reward"):return
	await photo("taali-after",side)
	ends+=1

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TAALI34_SHOTS")
	for side in 2:
		await market(side)
		await trail_hill(side)
		await forest(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==8,"eight frames")
	if failed.is_empty():ok(ends==2 and closed==2 and underground>0 and worst<.45,"two journeys")
	print("TAALI34 ",ends," journeys ",underground," dungeon attacks ",count," checks ",restored+indoor_loads," reloads ",length_m," m ",taps," taps ",snapshots," frames, start ",0 if full else 9,", failures ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
