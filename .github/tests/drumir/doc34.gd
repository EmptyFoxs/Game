extends "wing34.gd"

# The short fixture supplies only earlier history. DOC34_LONG=1 starts
# with both real battles for the flying mother. DOC34_BARE=1 exercises
# unmarked scrap, the alternate trough and a castle without the tower.
const GOLEM:="doc57_foundling"
const SCRAPS:="doc57_stock"
var bare57:=OS.get_environment("DOC34_BARE")=="1"
var linked57:=OS.get_environment("DOC34_LONG")=="1"
var frames57:=0
var ports57:=0
var rigs57:=[]
var lifts57:=[]
var lines58:=[]
var slides57:=0

func frame56(_label:String,_side:int):pass
func frame57(label:String,side:int):
	if not failed.is_empty():return
	frames57+=1
	await take("memory-lun-doc-"+label+"-"+str(side))

func stock57():
	# Isolate the ledger check from any real hero's inventory or marks.
	var sample:={"answers":[],"witness":{"history":{208:[17,"forge",1]}}}
	var doc=preload("res://saga/doc34.gd").new()
	if not ok(not doc.rolled(sample),"no future ledger credit"):return
	sample.answers.resize(53)
	if not ok(doc.rolled(sample),"Durin rollers"):return
	for wrong in [[17,"forge",0],[19,"forge",1],[17,"temple",1],[],null]:
		sample.witness.history[208]=wrong
		if not ok(not doc.rolled(sample),"no substitute ledger for the forge"):return

func start57(side:int):
	if linked57:
		await route56(side)
		if not failed.is_empty():return
		await menu_action("guide_saga")
		await hit("begin")
		await venue("exit")
		await road(w.center(19)+Vector2(-16,10),"ridge")
		await road(Vector2(683,-287),"return")
		await road(Vector2(570,-250),"pines")
		await road(w.center(17)+Vector2(-12,11),"basin")
	else:
		save="user://doc57_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class"+str(side*2),"next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for i in 57:g.saga.answers.append(side if g.saga.scene(i)[0]=="vow" else -1)
		g.saga.paid=57
		if not bare57:
			g.saga.witness.history[208]=[17,"forge",1-side]
			g.saga.field.choice[56]=side
			g.saga.traces[56]=side
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		if not g.muted:await press("sound")
		await menu_action("guide_saga")
		var pos:Vector2=w.pos()
		await press("saga_play")
		await hit("begin")
		if not ok(w.pos()==pos and g.saga.field.playing(g.saga) and l.saga_site()=="door","begin in place"):return
		await road(Vector2(79,-58),"turn")
		await road(Vector2(256,-147),"east")
		await road(w.center(17)+Vector2(-12,11),"basin")
	if not failed.is_empty():return
	await menu_action("guide_saga")
	if not ok(not g.hud.zones.has("saga_field_guard"),"no remote feeding"):return
	await press("saga_close")
	await road(w.center(17)+l.DOOR,"tower","door17")
	if not ok(g.saga.current()==57 and l.kind=="city" and l.region==17 and l.saga_site()=="castle" and g.muted,"arrive at Fear Valley"):return
	await venue("castle")
	if not ok(l.sites.has(GOLEM) and not l.sites.has(SCRAPS) and l.root.has_node("Doc57") and l.saga_site()==GOLEM and not g.saga.ready(),"independent living golem"):return
	await frame57("castle",side)
	await venue(GOLEM)
	await hit("carry" if side else "guard")
	if not ok(g.saga.field.doc.job==side and l.saga_site()==SCRAPS and not l.near(SCRAPS),"separate rack away from the golem"):return

func save57():
	if not failed.is_empty():return
	var p:Vector2=l._pos()
	var k:String=l.kind
	var s=g.saga
	var before:=ConfigFile.new()
	s.field.doc.write(before)
	var log57:=[s.field.choice.duplicate(),s.traces.duplicate(),s.witness.history.duplicate(true),s.witness.progress.duplicate(),s.paid,s.decision,s.tracing,s.receipt,g.town.data.silver]
	if g.page=="saga":await press("saga_close")
	await press("pause")
	await press("title")
	var disk:=ConfigFile.new()
	if not ok(disk.load(save)==OK,"manual save in castle district"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(disk)
	var copy=codec.decode(code)
	if not ok(code.begins_with("DR34") and copy!=null and copy.save(save)==OK,"DR34 copy"):return
	await retire()
	await launch()
	await press("continue")
	if not failed.is_empty():return
	s=g.saga
	var after:=ConfigFile.new()
	s.field.doc.write(after)
	if not ok(l.active and l.kind==k and l.region==17 and l._pos().distance_to(p)<.51 and g.muted,"same district, room and hero"):return
	if not ok(before.get_value("saga","doc57")==after.get_value("saga","doc57") and log57==[s.field.choice,s.traces,s.witness.history,s.witness.progress,s.paid,s.decision,s.tracing,s.receipt,g.town.data.silver],"scraps, hinge, ledger, money preserved"):return
	ports57+=1

func rack57(side:int):
	if not failed.is_empty():return
	await venue(SCRAPS)
	var good:=0 if (linked57 and not long55) or bare57 else 1-side
	var bad:=1-good
	await hit("tap"+str(good))
	await hit("feed"+str(good))
	if not ok(g.saga.field.note!="" and not g.saga.field.doc.fed and g.saga.field.doc.tested==1<<good,"need both observations"):return
	await save57()
	if not failed.is_empty():return
	await venue(SCRAPS)
	await hit("tap"+str(bad))
	await hit("feed"+str(bad))
	if not ok(g.saga.field.note!="" and g.saga.field.doc.tested==3 and not g.saga.field.doc.fed,"reject iron"):return
	await frame57("metal",side)
	await hit("feed"+str(good))
	if not ok(g.saga.field.doc.fed and l.saga_site()==GOLEM and not l.sites.has(SCRAPS) and g.saga.paid==57 and not l.near(GOLEM),"one spent casting"):return

func crane57(side:int):
	if not failed.is_empty() or bare57:return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	if not ok(not l.sites.has(GOLEM) and not l.root.has_node("Doc57") and g.saga.tracing and l.saga_site()=="exit","trail hides Doc"):return
	await venue("exit")
	await venue("forge")
	if not ok(l.sites[ITEM].case_id==229 and not g.saga.ready(),"machine inside forge"):return
	await venue(ITEM)
	await press("saga_sign_axle")
	if not ok(g.saga.witness.notice!="" and not g.saga.ready(),"loaded axle unsafe"):return
	var low:="right" if side else "left"
	var high:="left" if side else "right"
	await press("saga_sign_"+low)
	if not ok(g.saga.witness.progress[229]==0 and g.saga.witness.notice!="","chock rolling end first"):return
	await press("saga_sign_"+high)
	await press("saga_sign_brace")
	if not ok(g.saga.witness.progress[229]==2 and not g.saga.ready(),"cannot brace against wheel"):return
	await save57()
	if not failed.is_empty():return
	await venue(ITEM)
	await press("saga_sign_"+high)
	if not ok(g.saga.witness.progress[229]==2,"wrong side of lever"):return
	await press("saga_sign_"+low)
	await press("saga_sign_axle")
	if not ok(g.saga.witness.progress[229]==6 and g.saga.witness.notice!="","wheels off ground, axle still under pressure"):return
	await frame57("jack",side)
	await press("saga_sign_brace")
	await press("saga_sign_axle")
	if not ok(g.saga.ready() and g.saga.tracing and g.saga.main_count==0 and g.saga.witness.history.has(229),"tower cleared"):return
	await press("saga_care" if side else "saga_watch")
	await press("saga_close")
	await venue("exit")
	await venue("castle")
	if not ok(g.saga.field.doc.job==side and g.saga.decision==1-side and g.saga.field.doc.fed==bool(side),"choice independent of trial armour"):return

func slide57(v:Vector2,cut:=false):
	if not failed.is_empty():return
	await process_frame
	var mid:Vector2=g.saga.field.doc.pad.get_center()
	var touch:=InputEventScreenTouch.new()
	touch.index=5
	touch.pressed=true
	touch.position=mid
	g.hud._input(touch)
	if not ok(g.saga.plaza.working==57 and g.saga.plaza.pointer==5,"touch fitting"):return
	for n in 5:
		var d:=InputEventScreenDrag.new()
		d.index=5
		d.position=mid+v*(n+1)*15.
		g.hud._input(d)
	touch.position=mid+v*75.
	touch.pressed=false
	touch.canceled=cut
	g.hud._input(touch)
	taps+=1
	slides57+=1
	await process_frame
	ok(g.saga.plaza.pointer==-20,"release trough")

func fit57(side:int):
	if not failed.is_empty():return
	await venue(GOLEM)
	await hit("change")
	await hit("change")
	if not ok(g.saga.field.doc.job==side and g.saga.field.doc.fed and not g.hud.zones.has("saga_field_sign"),"rethink without losing mithril"):return
	if side:
		await slide57(Vector2.DOWN,true)
		await hit("north")
		if not ok(g.saga.field.doc.plate==0 and g.saga.field.note!="","top wall and cancelled touch"):return
		await slide57(Vector2.DOWN)
		await hit("east")
		if not ok(g.saga.field.doc.plate==(17 if bare57 else 6),"trough stops at real obstruction"):return
	else:
		await hit("0")
		await hit("reset")
		if not ok(g.saga.field.doc.plate==(9 if (linked57 and not long55) or bare57 else 6),"restored original dies"):return
		await hit("1")
	await frame57("joint",side)
	await save57()
	if not failed.is_empty():return
	await venue(GOLEM)
	if side:
		for v in ([Vector2.UP,Vector2.RIGHT,Vector2.DOWN] if bare57 else [Vector2.DOWN,Vector2.RIGHT,Vector2.DOWN,Vector2.RIGHT]):await slide57(v)
	else:
		if (linked57 and not long55) or bare57:
			await hit("0")
			await hit("3")
		await hit("2")
	if not ok(g.saga.field.doc.ready() and not g.saga.receipt and g.saga.paid==57 and g.hud.zones.has("saga_field_sign"),"fit is not a payment"):return
	var money:int=g.town.data.silver
	await hit("sign")
	if not ok(g.saga.receipt and g.saga.field.choice[57]==side and g.saga.paid==58 and g.saga.answers[57]==-1 and g.town.data.silver==money+g.saga.silver(57),"one fitting payment"):return
	if not ok((not g.saga.traces.has(57)) if bare57 else g.saga.traces.get(57)==1-side and g.saga.witness.history.get(229)==[17,"forge",1-side],"trail recorded separately"):return
	await press("saga_next")
	await press("saga_close")
	await venue("exit")
	await save57()
	if not failed.is_empty():return
	if not bare57:
		await venue("forge")
		await revisit(ITEM)
		if not ok(g.notice==g.saga.field.Doc.RETURN[1-side] and l.sites[ITEM].title==g.saga.field.Doc.AFTER[1-side],"visible smithy result"):return
		lifts57.append(hash(l.sites[ITEM].node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
		await frame57("forge",side)
		await venue("exit")
	await venue("castle")
	await revisit(GOLEM)
	if not ok(l.sites[GOLEM].title==g.saga.field.result(57)[0] and g.notice==g.saga.field.result(57)[1] and g.town.data.silver==money+g.saga.silver(57),"cannot collect twice"):return
	var rig=l.root.get_node(GOLEM)
	if not ok(rig.mesh.get_surface_count()==1 and not rig.cast_shadow,"one mesh and mobile shadows"):return
	rigs57.append(hash(rig.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	print("DOC57 body ",side," tris ",rig.mesh.surface_get_array_index_len(0)/3)
	lines58.append(g.saga.echo(58))
	await frame57("vigil",side)
	await venue("exit")
	ok(g.saga.current()==58 and g.saga.paid==58 and g.page=="" and l.kind=="city" and l.region==17,"city ready for Ruata")

func route57(side:int):
	await start57(side)
	if not side:await crane57(side)
	await rack57(side)
	if side:await crane57(side)
	await fit57(side)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("DOC34_SHOTS")
	stock57()
	for side in 2:
		await route57(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(rigs57.size()==2 and rigs57[0]!=rigs57[1] and lines58[0]!=lines58[1],"two golems and consequences")
		ok(bare57 or (lifts57.size()==2 and lifts57[0]!=lifts57[1]),"different recipients of steel")
		ok(frames57==(8 if bare57 else 12) and ports57==(6 if bare57 else 8),"all stops")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==frames57,"all local views")
	print("DOC34 ",count," checks ",ports57," DR34 ",length_m," m ",taps," taps ",slides57," slides ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
