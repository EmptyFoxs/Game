extends "sap34.gd"
# The short start prepares only prior history. Travel, root crevices, payment, combat,
# trapped guard, final reasoning and return visits go through touch input.
const M66=preload("res://saga/agate34.gd")
var sheets66:=0
var transfers66:=0
var cups66:=[]
var signs66:=[]
var echoes67:=[]

func photo65(_label:String,_side:int):pass
func photo66(label:String,side:int):
	if not failed.is_empty():return
	sheets66+=1
	await take("memory-lun-agate-"+label+"-"+str(side))

func transfer66():
	if not failed.is_empty():return
	var k:String=l.kind
	var p:Vector2=l._pos()
	var before:=ConfigFile.new()
	g.saga.field.agate.write(before)
	var field66:Array=[g.saga.field.choice.duplicate(),g.saga.traces.duplicate(),g.saga.decision,g.saga.paid,g.saga.count,g.saga.state,g.town.data.silver]
	var ledger:Dictionary=g.saga.fittings.work.duplicate(true)
	var entries:Dictionary=g.saga.fittings.archive.duplicate(true)
	if g.page=="saga":await press("saga_close")
	await press("pause")
	await press("title")
	var disk:=ConfigFile.new()
	if not ok(disk.load(save)==OK,"disk 66"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(disk)
	var copy=codec.decode(code)
	if not ok(code.begins_with("DR34") and copy!=null and copy.save(save)==OK,"portable imprint"):return
	await retire()
	await launch()
	await press("continue")
	var after:=ConfigFile.new()
	g.saga.field.agate.write(after)
	if not ok(l.active and l.region==29 and l.kind==k and p.distance_to(l._pos())<.5 and g.muted,"same district and hero"):return
	if not ok(before.get_value("saga","agate66")==after.get_value("saga","agate66") and ledger==g.saga.fittings.work and entries==g.saga.fittings.archive,"counterweight and lower passage preserved"):return
	if not ok(field66==[g.saga.field.choice,g.saga.traces,g.saga.decision,g.saga.paid,g.saga.count,g.saga.state,g.town.data.silver],"transfer preserved chapter progress"):return
	transfers66+=1

func before66(side:int):
	if OS.get_environment("AGATE34_LONG")=="1":
		await route65(side)
		if not failed.is_empty():return
		if not ok(g.saga.current()==66 and g.saga.field.choice.get(65)==side and g.saga.traces.get(65)==1-side and g.page=="" and l.active and l.kind=="city" and l.region==29,"from Oksana at the workshop"):return
		var at:Vector2=l._pos()
		await menu_action("guide_saga")
		await hit("begin")
		ok(l._pos()==at,"no jump from workshop")
		return
	save="user://agate66_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
	for n in 66:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
	g.saga.paid=66
	for j in [64,65]:
		if g.saga.field.PLACES.has(j):g.saga.field.choice[j]=side
	g.saga.traces[65]=1-side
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
	if not ok(g.saga.field.playing(g.saga) and w.pos()==before and l.saga_site()=="door","no jump"):return
	await road(Vector2(-88,45),"west4")
	await road(w.center(4)+Vector2(1,13),"forest4")
	await road(Vector2(-365,-20),"channel")
	await road(Vector2(-572,-95),"west")
	await road(Vector2(-698,-110),"footpath")
	await road(w.center(29)+Vector2(16,11),"first trees")
	await road(w.center(29)+l.DOOR,"gate","door29")

func begin66(side:int):
	if not failed.is_empty():return
	if not ok(g.saga.current()==66 and g.muted and l.region==29 and l.kind=="city" and l.saga_site()==M66.BENCH and l.root.has_node(M66.ACTOR),"Zena on the square"):return
	await venue(M66.BENCH)
	await photo66("zena",side)
	if side==0:
		await hit("battle")
		if not ok(g.saga.plaza.live(g.saga) and not g.saga.ready() and not l.root.has_node(M66.ACTOR) and l.sites.landmark.title==g.saga.plaza.CASES[66][1],"uncover classic investigation"):return
		await menu_action("guide_saga")
		await hit("begin")
		await venue(M66.BENCH)
	await hit("air" if side else "balance")
	await menu_action("guide_saga")
	await hit("return")
	if not ok(l.saga_site()==M66.BENCH and not l.sites.has(M66.WHEELS[0]) and not l.sites.has(M66.SCALES),"abandoned path"):return
	await venue("landmark")
	await hit("balance" if side else "air")

func shaft66(side:int):
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	if side==0:
		if not ok(not l.root.has_node(M66.ACTOR) and not l.sites.has(M66.BENCH),"temporary trace unclutters square"):return
	else:
		if not ok(g.saga.field.choice.get(66)==side and g.saga.state==2,"two cuts before taking side path"):return
	await venue("dungeon")
	if not ok(l.level==0 and l.sites.has("fit34_work"),"shaft on first level"):return
	if side:
		await inside_walk("fit34_pass")
		await press("saga_fit_left")
		await press("saga_fit_wedge")
	else:await crossing_inside("secret")
	if not ok(not g.saga.ready() and l.saga_site()=="fit34_work" and l.done("secret")==not side,"still need reply"):return
	await inside_walk("fit34_work")
	await press("saga_fit_0")
	await press("saga_fit_1")
	if not ok(g.saga.fittings.notice!="" and not g.saga.ready(),"coin lost"):return
	await press("saga_fit_0")
	await photo66("shaft",side)
	await transfer66()
	await inside_walk("fit34_work")
	await press("saga_fit_0" if side else "saga_fit_2")
	if not ok(g.saga.ready() and g.saga.tracing and g.saga.fittings.archive.get(133)==side,"reply from below"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_close")
	await inside_walk("exit")
	if not ok(l.kind=="city" and l.region==29 and g.saga.decision==side and l.root.has_node(M66.ACTOR),"return to Zena"):return
	if side==0:ok(g.saga.field.agate.way==0 and not g.saga.ready(),"resume air investigation")
	else:ok(g.saga.field.choice.get(66)==side and g.saga.state==2 and g.saga.ready(),"preserve two cuts through secret and export")

func slide66(from:int,to:int,cancel:=false):
	if not failed.is_empty():return
	await process_frame
	var center:Vector2=g.saga.field.agate.face
	var thumb:=InputEventScreenTouch.new()
	thumb.index=9
	thumb.position=center+Vector2(44*from,0.)
	thumb.pressed=true
	g.hud._input(thumb)
	if not ok(g.saga.plaza.pointer==9 and not g.saga.plaza.rubbing,"scales own this gesture"):return
	var motion:=InputEventScreenDrag.new()
	motion.index=9
	motion.position=center+Vector2(44*to,0.)
	g.hud._input(motion)
	await process_frame
	if not ok(g.saga.field.agate.hook==from and g.saga.field.agate.preview_slot(g.saga.plaza.arrow)==to,"preview cannot commit"):return
	thumb.position=motion.position
	thumb.canceled=cancel
	thumb.pressed=false
	g.hud._input(thumb)
	await process_frame
	ok(g.saga.plaza.pointer==-20,"release weight")

func balance66(side:int):
	if not failed.is_empty():return
	await venue(M66.SCALES)
	await hit("weigh")
	if not ok(g.saga.field.note!="" and g.saga.field.agate.stage==0 and not g.saga.ready(),"unbalanced"):return
	var target:int=g.saga.field.agate.mass(g.saga)
	await slide66(0,target,true)
	if not ok(g.saga.field.agate.hook==0,"cancelled slide"):return
	await slide66(0,target)
	if not ok(l.root.get_node(M66.SCALES+"/Arm").rotation.z==0.,"level beam"):return
	await photo66("scale",side)
	await hit("weigh")
	if not ok(g.saga.field.agate.stage==1 and absf(l.root.get_node(M66.SCALES+"/Arm").rotation.z)>.09,"one missing coin"):return
	await transfer66()
	await venue(M66.SCALES)
	await photo66("purse",side)
	await hit("less")
	await hit("weigh")

func test_air66(side:int):
	if not failed.is_empty():return
	var draft:int=g.saga.field.agate.draft(g.saga)
	var a:=(draft+1)%3
	var b:=(draft+2)%3
	for k in M66.WHEELS:
		if not ok(l.valid(l.sites[k].pos,.36) and l.root.has_node(k+"/Wheel"),"paper rotor "+k):return
	await venue(M66.WHEELS[a])
	await hit("open")
	if not ok(g.saga.field.note!="" and g.saga.field.agate.seen==(1<<a),"insufficient readings"):return
	await transfer66()
	await venue(M66.WHEELS[b])
	await hit("resume")
	await pace46(M66.CRACKS[draft])
	if not ok(g.saga.field.agate.seen==7,"third reading by joystick"):return
	await photo66("air",side)
	await venue(M66.WHEELS[a])
	await hit("open")
	if not ok(g.saga.field.note!="" and g.saga.field.agate.stage==0,"outgoing air"):return
	await hit("resume")
	await venue(M66.WHEELS[draft])
	await photo66("vent",side)
	await hit("open")

func read66(side:int):
	if not failed.is_empty():return
	if not ok(g.page=="" and l.saga_site()==M66.BENCH and g.saga.field.agate.stage==2 and not g.saga.ready(),"report required"):return
	await transfer66()
	await venue(M66.BENCH)
	await photo66("cut",side)
	await hit("read")
	if not ok(g.saga.ready() and g.saga.paid==66 and not g.saga.receipt and g.saga.field.choice.get(66)==side,"still read runes"):return
	await press("saga_pick0")
	if not ok(g.saga.paid==66 and g.saga.message!="","wrong rune"):return
	await press("saga_pick2")
	await press("saga_pick0")
	await transfer66()
	if side==1:await shaft66(side)
	await menu_action("guide_saga")
	var cost:int=g.town.data.silver
	await press("saga_pick3")
	await press("saga_pick1")
	if not ok(g.saga.receipt and g.saga.paid==67 and g.saga.traces.get(66)==side and g.saga.answers[66]==-1 and g.town.data.silver==cost+g.saga.silver(66),"pay once"):return
	await press("saga_next")
	await press("saga_close")

func end66(side:int):
	if not failed.is_empty():return
	await venue("dungeon")
	await transfer66()
	await revisit("fit34_mark")
	if not ok(g.notice==M66.BELOW[side] and g.saga.paid==67,"remember tunnel"):return
	signs66.append(hash(l.sites.fit34_mark.node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await photo66("tunnel",side)
	await inside_walk("exit")
	await revisit(M66.BENCH)
	if not ok(g.notice==M66.LORE[side] and g.saga.current()==67 and g.saga.goal()==["meet",7] and l.sites.landmark.say==g.notice,"plaza, Zena and Oksana"):return
	cups66.append(hash(l.root.get_node("Plaza34").mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	echoes67.append(g.saga.echo(67))
	await photo66("cups",side)

func route66(side:int):
	await before66(side)
	await begin66(side)
	if side:await balance66(side)
	else:
		await shaft66(side)
		await test_air66(side)
	await read66(side)
	await end66(side)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("AGATE34_SHOTS")
	for side in 2:
		await route66(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		print("AGATE34 cups ",cups66," shafts ",signs66," ",echoes67)
		ok(sheets66==14 and transfers66==10 and cups66[0]!=cups66[1] and signs66[0]!=signs66[1] and echoes67[0]!=echoes67[1],"different monuments, discoveries and testimonies")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==14,"fourteen frames")
	print("AGATE34 ",count," checks ",transfers66," transfers ",local_steps," steps ",taps," taps ",snapshots," shots ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
