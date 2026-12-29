extends "lena34.gd"
# Set HEART34_LONG=1 to carry Lena's actual nest, option, lead and family.
# Both journeys enter and revisit a live dungeon. Each DR34 roundtrip carries
# the old lever and chest flags, the field puzzle and the pending escort.
var sheets55:=0
var copies55:=0
var memory56:=[]
var long55:=false
var bodies55:=[]
const BARS:="heart55_grille"
const JARS:="heart55_well"
const HORN:="heart55_in"
const SPIKE:="heart55_out"

func page54(_label:String,_side:int):pass

func still55(label:String,side:int):
	if not failed.is_empty():return
	sheets55+=1
	await take("memory-lun-heart-"+label+"-"+str(side))

func copy55():
	if not failed.is_empty():return
	var p:Vector2=l._pos()
	var before:=ConfigFile.new()
	var live:bool=g.saga.field.playing(g.saga)
	g.saga.field.heart.write(before)
	var record:Array=[g.saga.field.choice.duplicate(),g.saga.traces.duplicate(),g.saga.deeds.duplicate(),l.done("secret"),l.done("chest"),g.saga.paid,g.saga.passed]
	if g.page=="saga":await press("saga_close")
	await press("pause")
	await press("title")
	var disk:=ConfigFile.new()
	if not ok(disk.load(save)==OK,"save in the menagerie"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(disk)
	var copy=codec.decode(code)
	if not ok(code.begins_with("DR34") and copy!=null and copy.save(save)==OK,"DR34 copy"):return
	await retire()
	await launch()
	await press("continue")
	var after:=ConfigFile.new()
	g.saga.field.heart.write(after)
	if not ok(l.active and l.region==19 and l.kind=="dungeon" and l.level==0 and p.distance_to(l._pos())<.5 and g.muted,"same floor and hero"):return
	if not ok(before.get_value("saga","heart55")==after.get_value("saga","heart55") and live==g.saga.field.playing(g.saga),"DR34 live heart"):return
	if not ok(record==[g.saga.field.choice,g.saga.traces,g.saga.deeds,l.done("secret"),l.done("chest"),g.saga.paid,g.saga.passed],"DR34 lever history "+str(record)):return
	copies55+=1

func start55(side:int):
	if long55:
		await route54(1-side)
		await menu_action("guide_saga")
		await hit("begin")
		await venue("exit")
		await road(Vector2(570,-250),"ridge")
	else:
		save="user://heart_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for i in 55:g.saga.answers.append(side if g.saga.scene(i)[0]=="vow" else -1)
		g.saga.paid=55
		g.saga.field.choice[54]=side
		g.saga.traces[54]=side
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
		if not ok(g.saga.goal()==["room",19,"market" if side else "temple"],"Makaria route preserved"):return
		await press("saga_fight")
		await hit("begin")
		for p in [Vector2(192,1),Vector2(382,-149),Vector2(570,-250)]:await road(p,"ridge")
	for p in [Vector2(683,-287),w.center(19)+Vector2(-16,10)]:await road(p,"dust")
	await road(w.center(19)+l.DEPTH,"pit","depth19")
	if not failed.is_empty():return
	if not ok(l.kind=="dungeon" and l.region==19 and not l.done("secret") and l.saga_site()=="secret","find the actual lever"):return
	await crossing_inside("secret")
	if not ok(l.done("secret") and l.sites.has(BARS) and not l.sites.has("fit34_work") and not g.saga.ready(),"lever reveals cage only"):return
	await inside_walk(BARS)
	await still55("ruata",side)
	await hit("copper" if not side else "salt")
	await inside_walk((HORN if long55 else SPIKE) if not side else JARS)
	await hit("return")
	if not ok(l.saga_site()==BARS and not l.sites.has(SPIKE) and not l.sites.has(JARS),"rethink without restarting"):return
	await inside_walk(BARS)
	await hit("salt" if not side else "copper")

func facet55(side:int):
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	if not ok(not l.sites.has(BARS) and l.saga_site()=="chest" and not l.done("chest"),"real chest to open"):return
	await crossing_inside("chest")
	await inside_walk("fit34_work")
	await press("saga_fit_focus")
	if not ok(not g.saga.ready() and g.saga.fittings.notice!="","two images"):return
	await press("saga_fit_rotate")
	await still55("facet",side)
	await copy55()
	await inside_walk("fit34_work")
	for j in 3:await press("saga_fit_rotate")
	await press("saga_fit_focus")
	if not ok(g.saga.ready() and g.saga.tracing and g.saga.paid==55,"single image"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	if not ok(g.saga.decision==side and g.saga.field.heart.way==side and l.sites.has(BARS) and g.saga.paid==55,"same rescue after tracing"):return

func ground55(side:int):
	if not failed.is_empty():return
	if not side:
		await inside_walk(JARS)
		await hit("dip")
		if not ok(g.saga.field.note!="" and not g.saga.ready(),"dry salt"):return
		await hit("fill")
		await hit("pour")
		if long55:
			await hit("drain")
			await hit("pour")
			await hit("fill")
			await hit("pour")
		await still55("brine",side)
		await copy55()
		if not ok(g.saga.field.heart.large==(4 if long55 else 2) and g.saga.field.heart.small==3,"both measures"):return
		await inside_walk(JARS)
		await hit("dip")
	else:
		await inside_walk(SPIKE if long55 else HORN)
		await hit("coil" if long55 else "grit")
		if not ok(g.saga.field.note!="" and g.saga.field.heart.earth==0,"clay under the horn"):return
		await still55("horn",side)
		await hit("grit" if long55 else "coil")
		await copy55()
		if not ok(g.saga.field.heart.earth==1 and l.saga_site()==(HORN if long55 else SPIKE),"first clamp grounded"):return
		await inside_walk(HORN if long55 else SPIKE)
		await hit("coil" if long55 else "grit")
	if not ok(g.saga.field.heart.charged and l.saga_site()==BARS and not g.saga.ready(),"can return to mother"):return
	await inside_walk(BARS)
	await still55("hand",side)
	var before:int=g.town.data.silver
	await hit("hand")
	if not ok(g.saga.encounter()[0]=="deed" and g.saga.passed and g.saga.field.choice.get(55)==side and g.saga.paid==55,"will need an escort"):return
	await copy55()
	await menu_action("guide_saga")
	await still55("bridle",side)
	await press("saga_pick"+str(1-side))
	if not ok(g.saga.receipt and g.saga.paid==56 and g.saga.deeds.get(55)==1-side and g.saga.promise(59)==1-side and g.saga.traces.get(55)==side and g.saga.field.choice.get(55)==side and g.saga.answers[55]==-1 and g.town.data.silver==before+g.saga.silver(55),"independent guide and payment"):return
	await press("saga_next")
	await press("saga_close")
	await copy55()
	if not ok(g.saga.current()==56 and g.saga.goal()==["siege",19,"defend"],"from menagerie to siege"):return
	var cash:int=g.town.data.silver
	await revisit(BARS)
	if not ok(l.sites[BARS].title==g.saga.field.result(55)[0] and g.notice==g.saga.field.result(55)[1] and g.town.data.silver==cash,"record of escape"):return
	memory56.append(g.saga.echo(56))
	bodies55.append(hash(l.root.get_node(BARS).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await still55("empty",side)
	await inside_walk("exit")
	if not ok(w.active and g.saga.current()==56,"back outside"):return
	await road(w.center(19)+l.DEPTH,"old pit","depth19")
	if not ok(l.done("secret") and l.done("chest"),"old flags"):return
	await revisit(BARS)
	ok(g.saga.paid==56 and g.town.data.silver==cash and g.saga.promise(59)==1-side and l.sites.has("fit34_mark"),"one reward after returning")

func route55(side:int):
	await start55(side)
	await facet55(side)
	await ground55(side)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("HEART34_SHOTS")
	long55=OS.get_environment("HEART34_LONG")=="1"
	for side in 2:
		await route55(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		print("HEART34 grilles ",bodies55," ",memory56)
		ok(sheets55==12 and copies55==8 and bodies55[0]!=bodies55[1] and memory56[0]!=memory56[1],"two exits and two escorts")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==12,"twelve images")
	print("HEART34 ",count," checks ",copies55," transfers ",length_m," m ",taps," taps ",snapshots," shots ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
