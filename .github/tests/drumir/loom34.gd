extends "throne34.gd"
const WINCH:="loom59_near"
const POST:="loom59_far"
var sheets59:=0
var copies59:=0
var memory60:=[]
var bodies59:=[]
var long59:=false
func shot58(_label:String,_side:int):pass

func still59(label:String,side:int):
	if not failed.is_empty():return
	sheets59+=1
	await take("memory-lun-loom-"+label+"-"+str(side))

func copy59():
	if not failed.is_empty():return
	var p:Vector2=l._pos()
	var before:=ConfigFile.new()
	var live:bool=g.saga.field.playing(g.saga)
	g.saga.field.loom.write(before)
	var record:Array=[g.saga.field.choice.duplicate(),g.saga.traces.duplicate(),g.saga.deeds.duplicate(),l.done("secret"),l.done("chest"),g.saga.paid,g.saga.passed]
	if g.page=="saga":await press("saga_close")
	await press("pause")
	await press("title")
	var disk:=ConfigFile.new()
	if not ok(disk.load(save)==OK,"save at the winch"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(disk)
	var copy=codec.decode(code)
	if not ok(code.begins_with("DR34") and copy!=null and copy.save(save)==OK,"DR34 copy"):return
	await retire()
	await launch()
	await press("continue")
	var after:=ConfigFile.new()
	g.saga.field.loom.write(after)
	if not ok(l.active and l.region==15 and l.kind=="dungeon" and l.level==0 and p.distance_to(l._pos())<.5 and g.muted,"same floor and hero"):return
	if not ok(before.get_value("saga","loom59")==after.get_value("saga","loom59") and live==g.saga.field.playing(g.saga),"DR34 live loom"):return
	if not ok(record==[g.saga.field.choice,g.saga.traces,g.saga.deeds,l.done("secret"),l.done("chest"),g.saga.paid,g.saga.passed],"DR34 lever history "+str(record)):return
	copies59+=1

func route59(side:int):
	if long59:
		await depart58(side)
		await road58(side)
		await menu_action("guide_saga")
		await hit("begin")
		await venue("dungeon")
	else:
		save="user://loom_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for i in 59:g.saga.answers.append(side if g.saga.scene(i)[0]=="vow" else -1)
		g.saga.paid=59
		g.saga.deeds[55]=1-side
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		if not g.muted:await press("sound")
		await menu_action("guide_saga")
		await press("saga_play")
		if g.saga.promise(59)>=0:
			await press("saga_oath")
			if not ok(g.saga.oath and not g.saga.field.playing(g.saga),"other promise survives"):return
			await press("saga_fight")
		await hit("begin")
		for p in [Vector2(-24,24),Vector2(-24,-130),Vector2(-130,-145),Vector2(-232,-225)]:await road(p,"grove")
		await road(w.center(15)+l.DEPTH,"grotto","depth15")
	if not failed.is_empty():return
	if not ok(l.kind=="dungeon" and l.region==15 and l.saga_site()==WINCH and not l.sites.has(POST),"find winch on first floor"):return
	await inside_walk(WINCH)
	await still59("start",side)
	await hit("all" if side else "relay")
	await hit("undo")
	await hit("relay" if side else "all")
	await hit("p2" if side else "lift")
	if not ok(not g.saga.ready() and g.saga.field.note!="" and l.saga_site()==WINCH,"no unsafe crossing"):return
	if not side:await hit("w2")
	await still59("options",side)
	await copy59()
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	if not ok(not l.sites.has(WINCH) and l.saga_site()=="secret","rope removed during trace"):return
	await crossing_inside("secret")
	await inside_walk("fit34_work")
	await press("saga_fit_2")
	if not ok(not g.saga.ready(),"thread refused"):return
	await still59("thread",side)
	for n in [0,2,1]:await press("saga_fit_"+str(n))
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	await copy59()
	if not failed.is_empty():return
	for n in (3 if side else 1):
		await inside_walk(WINCH)
		if side:await hit("p"+str([1,2,0][n]))
		else:
			await hit("w1")
			await hit("lift")
		if not ok(l.saga_site()==POST and not l.sites.has(WINCH) and g.saga.paid==59,"walk to far winch"):return
		if n==0:await copy59()
		if not failed.is_empty():return
		await inside_walk(POST)
		if n==0:await still59("basket",side)
		await hit("take")
	if not ok(g.saga.field.loom.safe==7 and g.saga.paid==59,"all arrived"):return
	await still59("offer",side)
	var cash:int=g.town.data.silver
	await hit("give")
	if not ok(g.saga.receipt and g.saga.paid==60 and g.saga.traces.get(59)==side and g.saga.field.choice.get(59)==side,"release and record"):return
	await press("saga_next")
	await press("saga_close")
	await copy59()
	await revisit(POST)
	if not ok(l.done("secret") and g.saga.current()==60 and g.saga.paid==60 and g.notice==g.saga.field.loom.LORE[side] and g.town.data.silver==cash+g.saga.silver(59),"one payment and mark"):return
	memory60.append(g.saga.echo(60))
	bodies59.append(hash(l.root.get_node(POST).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await still59("after",side)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("LOOM34_SHOTS")
	long59=OS.get_environment("LOOM34_LONG")=="1"
	for side in 2:
		await route59(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		print("LOOM34 marks ",bodies59," ",memory60)
		ok(sheets59==12 and copies59==8 and bodies59[0]!=bodies59[1] and memory60[0]!=memory60[1],"two family crossings")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==12,"twelve images")
	print("LOOM34 ",count," checks ",copies59," transfers ",length_m," m ",taps," taps ",snapshots," shots ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
