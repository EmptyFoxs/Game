extends "jade143.gd"

const Yesterday=preload("res://saga/yesterday150.gd")
const LETTERS150:=["saga_plaza_rewind150","saga_plaza_meet150"]
var relics150:=[]

func restore150():
	if not failed.is_empty():return
	var point:Vector2=l._pos()
	var stamp:=Yesterday.stage(g.saga)
	var paid:int=g.saga.paid
	var record:Dictionary=g.saga.witness.history.duplicate(true)
	if g.page=="saga":await press("saga_close")
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"profile on disk"):return
	var codec=g.profiles.transfer
	var text:String=codec.encode(cfg)
	var copy=codec.decode(text)
	if not ok(text.begins_with("DR34.") and copy!=null,"decoded the city profile"):return
	await retire()
	if not ok(copy.save(save)==OK,"apply the decoded profile"):return
	await launch()
	await press("continue")
	reloads+=1
	if not ok(l.active and l.kind=="city" and l.region==20 and l._pos().distance_to(point)<.51,"same spot on the square"):return
	ok(Yesterday.stage(g.saga)==stamp and g.saga.paid==paid and g.saga.witness.history==record,"crossing direction and previous decisions")

func inscription150(side:int,valid:bool):
	await venue("landmark")
	await press("guide_saga")
	for frame in 3:await process_frame
	for pin in LETTERS150:
		if not ok(g.hud.zones.has(pin),"visible on the memorial "+pin):return
	if not ok(not g.hud.zones[LETTERS150[0]].intersects(g.hud.zones[LETTERS150[1]]),"independent touch targets"):return
	await press(LETTERS150[side])
	if valid:
		if not ok(g.saga.ready() and g.saga.witness.history.get(601)==[20,"city",side] and not g.saga.witness.progress.has(601),"addressed the chosen messenger"):return
		# One detour is never reported. The other report disagrees with
		# the inscription. Neither should change the object left behind.
		await press("saga_trace" if side else "saga_watch")
		if not ok(not g.saga.tracing and not g.saga.ready() and g.saga.decision==(-1 if side else 1),"keep the clock case open"):return
	else:
		if not ok(not g.saga.ready() and not g.saga.witness.history.has(601) and g.saga.plaza.problem!="","no credit for an incomplete or reversed trail"):return
	await press("saga_close")
	if g.page=="district":await press("guide_back")

func trace150(side:int):
	if not ok(l.kind=="city" and l.region==20 and l.sites.has_all(Yesterday.SITES),"city entrance does not solve the trail"):return
	var keys:=Yesterday.SITES
	var first:=side
	if not ok(l.saga_site()==keys[1-side],"choice in 149 suggests the opposite path"):return
	var prints:Array[Vector2]=[]
	for k in keys:
		var pos:Vector2=l.sites[k].pos
		if not ok(l.valid(pos,.42) and l.sites[k].node.is_visible_in_tree() and not l.nav.plan(l.data.start,pos).is_empty(),"reachable footprint"):return
		if not ok(pos.distance_to(l.sites.landmark.pos)>2.18,"separate from memorial"):return
		prints.append(pos)
	if not ok(prints[0].distance_to(prints[1])>2.18,"different stones"):return
	await inscription150(side,false)
	await revisit(keys[first])
	await revisit(keys[first])
	if not ok(Yesterday.stage(g.saga)==first+1 and l.saga_site()==keys[1-first],"double tap cannot advance"):return
	await restore150()
	if not ok(Yesterday.stage(g.saga)==first+1 and l.sites[keys[first]].pos.distance_to(prints[first])<.04,"restore first stone on the road"):return
	await revisit(keys[1-first])
	if not ok(Yesterday.stage(g.saga)==3+side and l.saga_site()=="landmark","time runs in the chosen direction"):return
	await inscription150(1-side,false)
	await revisit(keys[first])
	if not ok(Yesterday.stage(g.saga)==4-side,"reverse time by walking back"):return
	await restore150()
	await revisit(keys[1-first])
	await inscription150(side,true)
	if not failed.is_empty():return
	await venue("dungeon")
	if not ok(l.kind=="dungeon" and not g.saga.ready(),"no transfer or descent credit"):return
	await use130("chrono150_runner")
	await use130("chrono150_dial")
	if not ok(g.page=="saga","clock opens at the dial"):return
	if not ok(g.saga.witness.Chrono.lag(g.saga)==(3 if not side else 1),"waxless offsets"):return
	for i in g.saga.witness.Chrono.lag(g.saga):await press("saga_sign_back150")
	await press("saga_sign_stop150")
	await use130("chrono150_record" if not side else "chrono150_runner")
	if not ok(g.saga.ready() and g.saga.witness.history.get(600)==[20,"dungeon",1-side],"clock decision independent of yesterday"):return
	var due:int=g.town.data.silver+g.saga.silver(150)
	for cmd in ["saga_pick0","saga_next","saga_close"]:await press(cmd)
	if not ok(g.saga.paid==151 and g.saga.current()==151 and g.town.data.silver==due,"single grant"):return
	await inside_walk("exit")
	if not ok(l.active and l.kind=="city","return by same stairs"):return
	await restore150()
	var k:String=keys[1-side]
	if not ok(l.sites.has(k) and not l.sites.has(keys[side]) and l.sites[k].pos.distance_to(prints[1-side])<.04,"persistent prop on the chosen stone"):return
	if not ok(g.saga.witness.history.get(601)==[20,"city",side] and g.saga.traces.get(150,-1)==(-1 if side else 1),"record separate from testimony after loading"):return
	await revisit(k)
	if not ok(g.notice==Yesterday.AFTER[side] and g.town.data.silver==due and g.saga.paid==151,"inscription survives return without another reward"):return
	relics150.append(hash(l.sites[k].node.mesh.get_faces()))
	await venue("landmark")
	if not ok(g.page=="district" and l.sites.landmark.say==Yesterday.AFTER[side],"return to memorial even without journal testimony"):return
	await press("guide_back")
	ok(g.saga.paid==151 and g.town.data.silver==due,"the monument never pays twice")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://yesterday150_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 150:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.witness.history[596]=[33,"city",1-side]
		g.saga.paid=150
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(20)+Vector2(7,13))
		var start:Vector2=w.pos()
		await menu_action("guide_saga")
		for cmd in ["saga_play","saga_trace","saga_close"]:await press(cmd)
		if not ok(w.active and start==w.pos() and w.travel_target==null and l.saga_world_point()==w.center(20)+l.DOOR,"choose a lead without moving"):break
		await road(w.center(20)+l.DOOR,"Chronos gate","door20")
		await trace150(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():ok(relics150.size()==2 and relics150[0]!=relics150[1],"different physical outcomes")
	print("YESTERDAY150 ",count," checks ",length_m," m ",local_steps," steps ",reloads," DR34 ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
