extends "wardrobe34.gd"
# NEST34_LONG=1 starts before the real coin split, carries both records,
# walks from the castle gates to the Dead Lands and back into the city.
var long37:=OS.get_environment("NEST34_LONG")=="1"
var frames37:=0
var outcomes37:=[]
var sight38:=[]

func see36(_tag:String,_side:int):pass

func photo37(tag:String,side:int):
	frames37+=1
	await take("memory-night-nest-"+tag+str(side))

func start37(side:int):
	if long37:
		await journey36(side)
		if not failed.is_empty():return
		await menu_action("guide_saga")
		await hit("begin")
		await venue("exit")
		return
	save="user://nest37_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for code in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(code)
	for n in 37:g.saga.answers.append(1-side if g.saga.scene(n)[0]=="vow" else -1)
	g.saga.paid=37
	g.saga.field.choice[36]=side
	g.saga.traces[36]=1-side
	g.saga._prepare()
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await press("world_open")
	if not g.muted:await press("sound")
	await menu_action("guide_saga")
	await press("saga_play")
	await hit("begin")
	await road(Vector2(56,21),"east")
	await road(w.center(28)+Vector2(9,0),"cats")

func dust37(side:int):
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_go")
	var origin:Vector2=l.saga_world_point()
	var group:String=w.packs._quest_key(origin)
	var total:int=g.saga.trace_needed()
	print("NEST34 patrol ",origin," ",group)
	var walking:=false
	var strikes37:=0
	for i in 1950:
		if not failed.is_empty():break
		if g.saga.ready() and not w.danger() and g.state=="idle":break
		var dist:=INF
		var axis:=Vector2.ZERO
		for foe in g.foes:
			if foe.dead or not foe.has("pack") or foe.pack.group!=group:continue
			var d:Vector2=g.xz(foe.node.position)-w.pos()
			if d.length()<dist:
				dist=d.length()
				axis=d
		if strikes37>0 and dist>=7.25 and dist<INF:
			if not walking:
				walking=true
				finger(true)
			steer(bearing(w.pos()+axis),true)
		elif walking and (dist<=6.2 or dist==INF):
			finger(false)
			walking=false
		if dist<8.4 and i%6==0 and g.state in ["idle","run"]:
			_attack(0,axis)
			strikes37+=1
		if dist<4.8 and g.powder_cd<=0:_attack(5,axis)
		if dist<7. and g.ghost==null and g.cooldown[3]<=0 and g.history.size()>2 and i%12==0:_attack(3,axis)
		recover()
		advance()
		if i%50==0:await process_frame
	if walking:finger(false)
	if not ok(g.saga.ready() and g.saga.tracing and g.saga.trace_count==total and strikes37>0 and not w.danger(),"actual patrol "+str([strikes37,total,g.saga.trace_count,w.pos(),origin])):return
	await menu_action("guide_saga")
	await press("saga_care" if side==0 else "saga_watch")
	if not ok(g.saga.decision==side and g.saga.field.nest.method==side,"trace and side road"):return
	await hit("resume")

func road37(side:int):
	await start37(side)
	if not failed.is_empty():return
	for p in [Vector2(192,1),Vector2(382,-149),Vector2(570,-250),Vector2(683,-287),w.center(19)+Vector2(-16,10)]:await road(p,"dust37")
	await mark(37,0)
	if not failed.is_empty():return
	await photo37("mother",side)
	await hit("song" if side==0 else "net")
	await hit("resume")
	await dust37(side)
	if not failed.is_empty():return
	await mark(37,side+1)
	if not failed.is_empty():return
	if not side:
		await hit("2")
		if not ok(g.saga.field.nest.value==1 and g.saga.field.note!="","trace rescues first note"):return
		await hit("1" if long37 else "0")
	else:
		await hit("lift")
		if not ok(not g.saga.field.nest.ready and g.saga.field.note!="","closed loops"):return
		await hit("cut")
		if not ok(g.saga.field.nest.cut and g.saga.field.nest.value==(0 if long37 else 2),"cut one loop"):return
	await photo37("work",side)
	await carry36()
	await mark(37,side+1)
	if not failed.is_empty():return
	if not side:await hit("2")
	else:
		if not long37:
			for k in ["2","0","1"]:await hit(k)
		await hit("lift")
	if not ok(g.saga.field.nest.ready and g.saga.field.next(g.saga)==3,"true direction"):return
	await hit("resume")
	await mark(37,3)
	await hit("west")
	if not ok(not g.saga.receipt and g.saga.field.note!="","still looking"):return
	await photo37("tower",side)
	await carry36()
	await mark(37,3)
	var silver37:int=g.town.data.silver
	await hit("north")
	if not ok(g.saga.receipt and g.saga.field.choice.get(37)==side and g.saga.traces.get(37)==side,"trace and nest"):return
	await press("saga_next")
	await press("saga_close")
	await carry36()
	if not failed.is_empty():return
	if not ok(g.saga.current()==38 and g.saga.field.choice.get(37)==side and g.muted,"silence and load"):return
	sight38.append(g.saga.echo(38))
	await road(w.center(19)+l.DOOR,"gate","door19")
	if not failed.is_empty():return
	if not ok(l.sites.landmark.title==g.saga.field.Nest.TITLES[side],"visible answer"):return
	outcomes37.append(l.sites.landmark.say)
	await venue("landmark")
	if not ok(g.saga.paid==38 and g.town.data.silver==silver37+g.saga.silver(37),"nest paid once after visit"):return
	await photo37("city",side)
	print("NEST34 aftermath ",side," ",l._pos()," ",sight38.back())

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("FROMGATE34_SHOTS")
	for side in 2:
		await road37(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(sight38[0]!=sight38[1] and outcomes37[0]!=outcomes37[1] and frames37==8,"separate echoes and visible city")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==8,"all frames")
	print("NEST34 ",count," checks ",length_m," m ",taps," taps ",proofs+transfers36," transfers ",frames37," views ",snapshots," images ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
