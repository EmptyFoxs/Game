extends "bridle34.gd"
# Two standard routes visit the real forest and market, the optional pair
# checks the nursery and a lone hero. SAP34_LONG earns 064 in both runs.
const S65=preload("res://saga/sap34.gd")
var shots65:=0
var restores65:=0
var rigs65:=[]
var notes66:=[]
var teeth65:=[]
var gathers65:=0
var extra65:=false
func photo64(_label:String,_side:int):pass

func photo65(label:String,side:int):
	if extra65 or not failed.is_empty():return
	shots65+=1
	await take("memory-lun-sap-"+label+str(side))

func inspect_gate(id:int):
	if w.objs.has(w.focus) and w.objs[w.focus].has("slot") and w.region(w.pos())==29:
		ok(w.region(w.objs[w.focus].pos)==29 and w.chunks.has(w.cell(w.objs[w.focus].pos)),"actual local resource")
		return
	super.inspect_gate(id)

func state65()->Array:
	var s=g.saga
	return [s.paid,s.answers.size(),s.oath,s.oath_count,s.main_count,s.field.step,s.field.bits,s.field.order,s.field.choice.duplicate(),s.tracing,s.decision,s.traces.duplicate(),s.witness.progress.duplicate(),s.used_paths.duplicate(),g.town.data.silver]

func copy65():
	if not failed.is_empty():return
	var outside:bool=w.active
	var where:String=l.kind
	var p:Vector2=w.pos() if outside else l._pos()
	var before:=state65()
	if g.page=="saga":await press("saga_close")
	await press("pause")
	await press("title")
	var disk:=ConfigFile.new()
	if not ok(disk.load(save)==OK,"disk"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(disk)
	var copy=codec.decode(code)
	if not ok(code.begins_with("DR34") and copy!=null and copy.save(save)==OK,"DR34 transfer"):return
	await retire()
	await launch()
	await press("continue")
	if not ok(w.active==outside and (outside or (l.active and l.kind==where and l.region==29)) and g.muted and p.distance_to(w.pos() if outside else l._pos())<.51,"same position"):return
	if not ok(before==state65(),"same wood and choices "+str([before,state65()])):return
	restores65+=1

func begin65(side:int):
	if not extra65 and OS.get_environment("SAP34_LONG")=="1":
		await start64(side)
		await mint64(side)
		await lead64(side)
		if not failed.is_empty():return
		await menu_action("guide_saga")
	else:
		save="user://sap65_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 65:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=65
		g.saga.field.choice[64]=side
		g.saga.traces[64]=side if extra65 else 1-side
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
	if side!=int(extra65):await press("saga_oath")
	await hit("begin")
	if not ok(g.page=="" and g.saga.field.step==1 and g.saga.oath==(side!=int(extra65)) and before==w.pos(),"start without a jump"):return
	if w.region(w.pos())!=4:
		await road(Vector2(-88,45),"west4")
		await road(w.center(4)+Vector2(1,13),"forest4")
	await road(Vector2(-365,-20),"channel")
	await road(Vector2(-572,-95),"west")
	await road(Vector2(-698,-110),"footpath")
	await road(w.center(29)+Vector2(16,11),"first trees")
	if not ok(sea>0 and w.region(w.pos())==29 and g.saga.active and g.saga.current()==65,"crossed the sea"):return
	if not g.saga.oath:
		var n:int=g.saga.needed()
		if not ok(n==(2 if extra65 else 1),"no extra gathering for a helped hero"):return
		for j in n:
			if not failed.is_empty():return
			var origin:Vector2=l.saga_world_point()
			var vein:Dictionary=g.saga.field.sap.sample(g.saga)
			if not ok(not vein.is_empty() and vein.pos==origin and vein.slot in [0,1],"guide points to a source"):return
			await road(origin,"cut",vein.key)
			if not failed.is_empty():return
			var work=w.harvest
			if not ok(work.active() and work.key==vein.key and work.live(),"actual harvest"):return
			if not j:await photo65("source",side)
			var stock:int=g.gear.materials[work.item]
			for step in 600:
				if not work.active():break
				if not work.final and work.recovery<=0. and absf(work.cursor()-work.center)<.037:await press("harvest_hit")
				advance()
			if not ok(stock<g.gear.materials[vein.slot] and not g.saga.ready() and (g.saga.field.step==2 if j==n-1 else g.saga.field.bits==j+1),"peel from a finished collection"):return
			gathers65+=1
			if j==0:await copy65()
	if not failed.is_empty():return
	await road(w.center(29)+l.DOOR,"gate","door29")
	if not g.saga.oath:return
	await venue("market" if side else "house")
	if not ok(l.saga_site()==S65.SOURCE and not g.saga.ready() and not l.sites.has("witness34"),"promise leads into the right building"):return
	await venue(S65.SOURCE)
	if side:
		var first:int=g.saga.field.sap.beat(g.saga,0)
		await hit("tap"+str(1-first))
		if not ok(g.saga.field.bits==0 and g.saga.field.note!="","false rhythm"):return
		await hit("tap"+str(first))
	else:
		await hit("a")
		if not ok(g.saga.field.note!="" and g.saga.field.step==1,"dry moss"):return
		await hit("wet")
	await photo65("source",side)
	await copy65()
	await venue(S65.SOURCE)
	if side:
		for n in range(1,4):await hit("tap"+str(g.saga.field.sap.beat(g.saga,n)))
	else:
		var mark65:int=g.saga.field.sap.root_index(g.saga)
		await hit("a" if mark65 else "b")
		if not ok(g.saga.field.step==1,"wrong branch"):return
		await hit("b" if mark65 else "a")
	if not ok(g.page=="" and g.saga.field.step==2 and not g.saga.ready(),"both samples but no delivery"):return
	await venue("exit")

func file65(side:int):
	if not failed.is_empty():return
	if not ok(l.saga_site()==S65.BENCH and l.root.has_node(S65.MAKER),"Oksana awaits"):return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("forge")
	if not ok(l.saga_site()=="witness34" and not g.saga.ready(),"work at the forge"):return
	await venue("witness34")
	await press("saga_sign_file")
	if not ok(not g.saga.ready() and g.saga.witness.notice!="","teeth must match"):return
	await press("saga_sign_a")
	await photo65("saw",side)
	await copy65()
	await venue("witness34")
	await press("saga_sign_c" if g.saga.field.sap.belt(g.saga) else "saga_sign_d")
	await press("saga_sign_file")
	if not ok(g.saga.ready() and g.saga.tracing,"finish saw"):return
	await press("saga_care" if side else "saga_watch")
	await press("saga_close")
	await venue("exit")
	if not ok(g.saga.decision==1-side and g.saga.field.step==2 and not g.saga.ready(),"promised supplies still present"):return

func share65(side:int):
	if not failed.is_empty():return
	await venue(S65.BENCH)
	await photo65("oksana",side)
	if side:
		await hit("cut")
		await hit("again")
		if not ok(g.saga.field.step==2 and not g.saga.ready(),"can rethink the job"):return
		await hit("cut")
		var begin:int=g.saga.field.sap.tuning(g.saga,0)
		await hit("sound"+str((begin+1)%3))
		if not ok(g.saga.field.bits==0 and g.saga.field.note!="","false note"):return
		await hit("sound"+str(begin))
		await photo65("tuning",side)
		await copy65()
		await venue(S65.BENCH)
		for j in [1,2]:await hit("sound"+str(g.saga.field.sap.tuning(g.saga,j)))
	else:
		await hit("plant")
		if not ok(g.page=="" and l.saga_site()==S65.WELL,"fetch water on foot"):return
		await venue(S65.WELL)
		await hit("pour")
		if not ok(g.saga.field.bits==0 and not l.root.has_node(S65.PORTER),"cannot carry an empty jug"):return
		await hit("fill")
		await photo65("jugs",side)
		await copy65()
		await venue(S65.WELL)
		await hit("pour")
		if g.saga.field.sap.amount(g.saga)==4:
			if not ok(g.saga.field.bits==20 and g.page=="saga","far jug full"):return
			for k in ["drain","pour","fill","pour"]:await hit(k)
		if not ok(g.page=="" and l.root.has_node(S65.PORTER) and l.saga_site()==S65.BENCH,"porter and waterborne order"):return
		var old65:Vector3=l.root.get_node(S65.PORTER).position
		await photo65("porter",side)
		await copy65()
		await venue(S65.BENCH)
		if not ok(l.root.get_node(S65.PORTER).position.distance_to(old65)>4.,"real carry"):return
	if side:await photo65("bundle",side)
	if not ok(g.saga.paid==65 and not g.saga.ready(),"no award before handover"):return
	var silver:int=g.town.data.silver
	var by_oath:bool=g.saga.oath
	await hit("pack")
	if not ok(g.saga.paid==66 and g.saga.receipt and g.saga.field.choice.get(65)==side and g.saga.traces.get(65)==1-side and g.saga.used_paths.get(65,-1)==(side if by_oath else -1),"promise, lead and method"):return
	if not ok(g.saga.answers[65]==-1 and g.town.data.silver==silver+g.saga.silver(65),"exactly one payment"):return
	await photo65("consignment",side)
	await press("saga_next")
	await press("saga_close")
	await copy65()
	if not ok(g.saga.current()==66 and g.saga.active and not l.root.has_node(S65.MAKER) and not l.root.has_node(S65.PORTER),"066 active"):return
	notes66.append(g.saga.echo(66))
	var total:int=g.town.data.silver
	await venue("exit")
	await road(w.center(29)+l.DOOR,"return29","door29")
	await venue("forge")
	if not ok(l.sites.has("witness34") and l.sites.witness34.title==S65.TOOLS[1-side],"teeth recovered"):return
	await revisit("witness34")
	await photo65("tool",side)
	teeth65.append(hash(l.sites.witness34.node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await venue("exit")
	if not ok(l.sites.has(S65.BENCH) and l.sites[S65.BENCH].title==S65.TITLES[side],"post remains"):return
	await revisit(S65.BENCH)
	await photo65("growth",side)
	rigs65.append(hash(l.root.get_node(S65.BENCH).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	ok(l.active and l.region==29 and l.kind=="city" and g.page=="" and g.saga.current()==66 and g.saga.paid==66 and g.town.data.silver==total,"revisit without a second payment")

func route65(side:int):
	await begin65(side)
	await file65(side)
	await share65(side)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("SAP34_SHOTS")
	for mode in (4 if OS.get_environment("SAP34_EXTRA")=="1" else 2):
		extra65=mode>=2
		await route65(mode%2)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(shots65==16 and notes66[0]!=notes66[1] and rigs65[0]!=rigs65[1] and teeth65[0]!=teeth65[1],"two different sites and memories")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==16,"sixteen frames")
	print("SAP34 ",count," checks ",restores65," restores ",length_m," m ",taps," taps ",gathers65," harvests ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
